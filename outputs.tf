# ================================================
# VPC ÇIKTILARI
# ================================================

output "vpc_id" {
  description = "Oluşturulan VPC'nin ID'si"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "VPC CIDR bloğu"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet ID'leri"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet ID'leri"
  value       = aws_subnet.private[*].id
}

output "nat_gateway_ids" {
  description = "NAT Gateway ID'leri"
  value       = aws_nat_gateway.main[*].id
}

# ================================================
# EKS CLUSTER ÇIKTILARI
# ================================================

output "cluster_name" {
  description = "EKS Cluster adı"
  value       = aws_eks_cluster.main.name
}

output "cluster_arn" {
  description = "EKS Cluster ARN'i"
  value       = aws_eks_cluster.main.arn
}

output "cluster_version" {
  description = "EKS Cluster Kubernetes versiyonu"
  value       = aws_eks_cluster.main.version
}

output "cluster_endpoint" {
  description = "EKS Cluster API server endpoint'i"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_certificate_authority_data" {
  description = "EKS Cluster CA sertifikası (base64)"
  value       = aws_eks_cluster.main.certificate_authority[0].data
  sensitive   = true
}

output "cluster_security_group_id" {
  description = "EKS Cluster security group ID'si"
  value       = aws_security_group.eks_cluster.id
}

output "node_security_group_id" {
  description = "EKS Node security group ID'si"
  value       = aws_security_group.eks_nodes.id
}

output "cluster_oidc_issuer_url" {
  description = "EKS OIDC Provider URL (IRSA için)"
  value       = aws_eks_cluster.main.identity[0].oidc[0].issuer
}

output "cluster_oidc_provider_arn" {
  description = "EKS OIDC Provider ARN (IRSA için)"
  value       = aws_iam_openid_connect_provider.eks.arn
}

# ================================================
# NODE GROUP ÇIKTILARI
# ================================================

output "node_group_arns" {
  description = "EKS Node Group ARN'leri"
  value       = { for k, v in aws_eks_node_group.main : k => v.arn }
}

output "node_group_statuses" {
  description = "EKS Node Group durumları"
  value       = { for k, v in aws_eks_node_group.main : k => v.status }
}

# ================================================
# KUBECONFİG KOMUTU
# ================================================

output "kubeconfig_command" {
  description = "kubectl'i yapılandırmak için çalıştırılacak komut"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.main.name}"
}
