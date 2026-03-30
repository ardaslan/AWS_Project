# AWS EKS Cluster - Terraform

This project provisions a production-ready EKS (Elastic Kubernetes Service) cluster on AWS using Terraform.

## Architecture

```
AWS Cloud (eu-central-1)
│
└── VPC (10.0.0.0/16)
    ├── Public Subnet AZ-a (10.0.101.0/24) ──┐
    ├── Public Subnet AZ-b (10.0.102.0/24)   ├── Internet Gateway
    ├── Public Subnet AZ-c (10.0.103.0/24) ──┘    NAT Gateway
    │
    ├── Private Subnet AZ-a (10.0.1.0/24) ──┐
    ├── Private Subnet AZ-b (10.0.2.0/24)   ├── EKS Worker Nodes
    └── Private Subnet AZ-c (10.0.3.0/24) ──┘

EKS Cluster
├── Control Plane (AWS Managed)
├── Managed Node Groups (EC2 Worker Nodes)
└── Add-ons: CoreDNS, kube-proxy, VPC CNI, EBS CSI Driver
```

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- [AWS CLI](https://aws.amazon.com/cli/) v2
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- AWS account with access keys

---

## Setup

### 1. Configure AWS Credentials

Open `terraform.tfvars` and fill in your credentials:

```hcl
aws_access_key = "AKIAIOSFODNN7EXAMPLE"
aws_secret_key = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
```

> ⚠️ `terraform.tfvars` is listed in `.gitignore`. Never commit it to Git!

> 💡 You can leave `aws_access_key` and `aws_secret_key` empty. If blank, Terraform will automatically use credentials from the AWS CLI profile (`~/.aws/credentials`) or environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`).

### 2. Configure Variables

Set the required values in `terraform.tfvars`:

```hcl
aws_region   = "eu-central-1"   # Target AWS region
cluster_name = "my-eks-cluster"  # Cluster name
environment  = "dev"             # Environment (dev/staging/prod)
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review the Plan

```bash
terraform plan
```

### 5. Create the Cluster

```bash
terraform apply
```

> ⏱️ EKS cluster creation takes approximately **15-20 minutes**.

### 6. Configure kubectl

```bash
aws eks update-kubeconfig --region eu-central-1 --name my-eks-cluster
```

Or get the command from Terraform output:

```bash
terraform output kubeconfig_command
```

### 7. Verify the Cluster

```bash
kubectl get nodes
kubectl get pods --all-namespaces
```

---

## File Structure

```
AWS_Project/
├── providers.tf        # AWS and Kubernetes provider configuration
├── variables.tf        # All variable definitions
├── terraform.tfvars    # Variable values (SECRET - do not commit to Git!)
├── vpc.tf              # VPC, subnets, NAT Gateway, Route Tables, Security Groups
├── eks.tf              # EKS Cluster, IAM roles, OIDC, Add-ons
├── node_groups.tf      # EKS Worker Node groups
├── outputs.tf          # Output values
├── .gitignore          # Protects sensitive files from Git
└── README.md           # This file
```

---

## Features

| Feature | Description |
|---------|-------------|
| **VPC** | Public + private subnets across 3 AZs |
| **NAT Gateway** | Internet access for private subnets |
| **EKS Cluster** | Kubernetes 1.29 |
| **Managed Node Groups** | Auto Scaling, On-Demand or Spot |
| **OIDC Provider** | IAM Roles for Service Accounts (IRSA) |
| **Add-ons** | CoreDNS, kube-proxy, VPC CNI, EBS CSI Driver |
| **CloudWatch Logs** | Control plane logging |
| **Security Groups** | Traffic control between nodes and cluster |

---

## Estimated Cost (eu-central-1, Dev)

| Resource | Estimated Monthly Cost |
|----------|----------------------|
| EKS Control Plane | ~$75 |
| 2x t3.medium Nodes | ~$60 |
| NAT Gateway | ~$35 |
| EBS (20GB x 2) | ~$4 |
| **Total** | **~$174/month** |

> 💡 To reduce costs: use `single_nat_gateway = true` and `capacity_type = "SPOT"`.

---

## Destroy the Cluster

```bash
terraform destroy
```

> ⚠️ This command deletes all resources (VPC, EKS, nodes)!

---

## Security Recommendations

1. Restrict `cluster_endpoint_public_access_cidrs` to your own IP
2. Never commit `terraform.tfvars` to Git
3. Use an S3 backend for remote state (see comments in `providers.tf`)
4. Use `single_nat_gateway = false` for production environments
