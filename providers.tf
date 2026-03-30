terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }

  # Opsiyonel: Remote state backend için S3 kullanmak istersen aşağıyı aç
  # backend "s3" {
  #   bucket         = "senin-terraform-state-bucket-adin"
  #   key            = "eks/terraform.tfstate"
  #   region         = "eu-central-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-state-lock"
  # }
}

# -------------------------------------------------------
# AWS Provider
# -------------------------------------------------------
provider "aws" {
  region = var.aws_region

  # Kimlik doğrulama - öncelik sırası:
  # 1. terraform.tfvars içinde aws_access_key / aws_secret_key doluysa onlar kullanılır
  # 2. Boş bırakılırsa ~/.aws/credentials (default profile) kullanılır

  # Seçenek A: access_key / secret_key ile (terraform.tfvars doldurulmuşsa)
  access_key = length(var.aws_access_key) > 0 ? var.aws_access_key : null
  secret_key = length(var.aws_secret_key) > 0 ? var.aws_secret_key : null

  # Seçenek B: AWS CLI credentials dosyasını direkt göster (daha güvenilir)
  shared_credentials_files = ["~/.aws/credentials"]
  profile                  = "default"

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# -------------------------------------------------------
# Kubernetes Provider (EKS oluştuktan sonra aktif olur)
# -------------------------------------------------------
provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = [
      "eks",
      "get-token",
      "--cluster-name",
      module.eks.cluster_name,
      "--region",
      var.aws_region,
    ]
  }
}
