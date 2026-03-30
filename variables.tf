# ================================================
# AWS KİMLİK BİLGİLERİ
# Bu değerleri terraform.tfvars dosyasına gir
# ================================================

variable "aws_access_key" {
  description = "AWS Access Key ID"
  type        = string
  sensitive   = true
  default     = ""
}

variable "aws_secret_key" {
  description = "AWS Secret Access Key"
  type        = string
  sensitive   = true
  default     = ""
}

# Opsiyonel: AWS Profile kullanmak istersen
variable "aws_profile" {
  description = "AWS CLI Profile adı (access_key/secret_key yerine kullanılabilir)"
  type        = string
  default     = ""
}

# ================================================
# GENEL AYARLAR
# ================================================

variable "aws_region" {
  description = "AWS Region (ör: eu-central-1, us-east-1)"
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Proje adı (tüm kaynaklara tag olarak eklenir)"
  type        = string
  default     = "my-eks-project"
}

variable "environment" {
  description = "Ortam adı (dev, staging, prod)"
  type        = string
  default     = "dev"
}

# ================================================
# VPC AYARLARI
# ================================================

variable "vpc_cidr" {
  description = "VPC için CIDR bloğu"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Kullanılacak Availability Zone listesi"
  type        = list(string)
  default     = ["eu-central-1a", "eu-central-1b", "eu-central-1c"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDR blokları (EKS node'ları burada çalışır)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blokları (Load Balancer ve NAT Gateway için)"
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
}

variable "enable_nat_gateway" {
  description = "NAT Gateway'i aktif et (private subnet'lerin internet erişimi için)"
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Maliyet azaltmak için tek NAT Gateway kullan (prod'da false önerilir)"
  type        = bool
  default     = true
}

# ================================================
# EKS CLUSTER AYARLARI
# ================================================

variable "cluster_name" {
  description = "EKS Cluster adı"
  type        = string
  default     = "my-eks-cluster"
}

variable "cluster_version" {
  description = "Kubernetes versiyonu"
  type        = string
  default     = "1.29"
}

variable "cluster_endpoint_public_access" {
  description = "EKS API server'ı public erişime açık olsun mu"
  type        = bool
  default     = true
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "EKS API server'a erişime izin verilen IP/CIDR listesi (0.0.0.0/0 = herkese açık)"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "cluster_endpoint_private_access" {
  description = "EKS API server'ı VPC içinden erişilebilir olsun mu"
  type        = bool
  default     = true
}

variable "enable_cluster_log_types" {
  description = "Aktif edilecek EKS log tipleri"
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

# ================================================
# NODE GROUP AYARLARI
# ================================================

variable "node_groups" {
  description = "EKS Managed Node Group konfigürasyonları"
  type = map(object({
    instance_types = list(string)
    capacity_type  = string   # ON_DEMAND veya SPOT
    min_size       = number
    max_size       = number
    desired_size   = number
    disk_size      = number   # GB cinsinden
    labels         = map(string)
  }))
  default = {
    general = {
      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND"
      min_size       = 2
      max_size       = 4
      desired_size   = 3
      disk_size      = 20
      labels = {
        role = "general"
      }
    }
  }
}

# ================================================
# EKS ADD-ON AYARLARI
# ================================================

variable "enable_coredns" {
  description = "CoreDNS add-on aktif et"
  type        = bool
  default     = true
}

variable "enable_kube_proxy" {
  description = "kube-proxy add-on aktif et"
  type        = bool
  default     = true
}

variable "enable_vpc_cni" {
  description = "VPC CNI add-on aktif et"
  type        = bool
  default     = true
}

variable "enable_ebs_csi_driver" {
  description = "EBS CSI Driver add-on aktif et (PersistentVolume için)"
  type        = bool
  default     = true
}
