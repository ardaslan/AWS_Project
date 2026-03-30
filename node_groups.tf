# ================================================
# IAM ROL - EKS Node Group (Worker Nodes)
# ================================================

resource "aws_iam_role" "eks_nodes" {
  name = "${var.project_name}-${var.environment}-eks-nodes-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-${var.environment}-eks-nodes-role"
  }
}

# Worker node'ların EKS cluster'a katılması için
resource "aws_iam_role_policy_attachment" "eks_worker_node_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.eks_nodes.name
}

# Worker node'ların ECR'dan image çekebilmesi için
resource "aws_iam_role_policy_attachment" "eks_ecr_read_only" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.eks_nodes.name
}

# VPC CNI plugin için
resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.eks_nodes.name
}

# SSM üzerinden node'lara erişim için (opsiyonel ama önerilir)
resource "aws_iam_role_policy_attachment" "eks_ssm_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = aws_iam_role.eks_nodes.name
}

# ================================================
# EKS MANAGED NODE GROUP'LARI
# ================================================

resource "aws_eks_node_group" "main" {
  for_each = var.node_groups

  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.cluster_name}-${each.key}"
  node_role_arn   = aws_iam_role.eks_nodes.arn

  # Node'lar private subnet'lerde çalışır
  subnet_ids = aws_subnet.private[*].id

  # Instance konfigürasyonu
  instance_types = each.value.instance_types
  capacity_type  = each.value.capacity_type
  disk_size      = each.value.disk_size

  # Ölçeklendirme konfigürasyonu
  scaling_config {
    min_size     = each.value.min_size
    max_size     = each.value.max_size
    desired_size = each.value.desired_size
  }

  # Rolling update konfigürasyonu
  update_config {
    max_unavailable = 1
  }

  # Kubernetes label'ları
  labels = each.value.labels

  # Node group'un IAM rolüne bağımlılıklar
  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_ecr_read_only,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.eks_ssm_policy,
  ]

  tags = {
    Name = "${var.cluster_name}-${each.key}-node-group"
  }

  # Lifecycle ayarı: desired_size dışarıdan değiştirilirse Terraform override etmesin
  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }
}

# ================================================
# (OPSİYONEL) NODE GROUP İÇİN LAUNCH TEMPLATE
# Özel AMI, user data veya instance konfigürasyonu için
# Şu an devre dışı - ihtiyaç halinde aktif et
# ================================================

# data "aws_ssm_parameter" "eks_ami" {
#   name = "/aws/service/eks/optimized-ami/${var.cluster_version}/amazon-linux-2/recommended/image_id"
# }
#
# resource "aws_launch_template" "eks_nodes" {
#   name_prefix   = "${var.cluster_name}-node-"
#   image_id      = data.aws_ssm_parameter.eks_ami.value
#
#   metadata_options {
#     http_endpoint               = "enabled"
#     http_tokens                 = "required"   # IMDSv2 zorunlu (güvenlik)
#     http_put_response_hop_limit = 2
#   }
#
#   user_data = base64encode(<<-EOF
#     #!/bin/bash
#     /etc/eks/bootstrap.sh ${var.cluster_name}
#   EOF
#   )
#
#   tag_specifications {
#     resource_type = "instance"
#     tags = {
#       Name = "${var.cluster_name}-node"
#     }
#   }
# }
