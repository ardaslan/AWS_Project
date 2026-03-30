# AWS EKS Cluster - Terraform

Bu proje Terraform ile AWS üzerinde production-ready bir EKS (Elastic Kubernetes Service) cluster oluşturur.

## Mimari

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

## Ön Gereksinimler

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- [AWS CLI](https://aws.amazon.com/cli/) v2
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- AWS hesabı ve erişim anahtarları

---

## Kurulum Adımları

### 1. AWS Kimlik Bilgilerini Gir

`terraform.tfvars` dosyasını aç ve aşağıdaki alanları doldur:

```hcl
aws_access_key = "AKIAIOSFODNN7EXAMPLE"
aws_secret_key = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
```

> ⚠️ `terraform.tfvars` dosyası `.gitignore`'a eklenmiştir. Asla Git'e commit etme!

### 2. Değişkenleri Yapılandır

`terraform.tfvars` dosyasında gerekli ayarları yap:

```hcl
aws_region   = "eu-central-1"   # Kullanmak istediğin region
cluster_name = "my-eks-cluster"  # Cluster adı
environment  = "dev"             # Ortam (dev/staging/prod)
```

### 3. Terraform'u Başlat

```bash
terraform init
```

### 4. Planı İncele

```bash
terraform plan
```

### 5. Cluster'ı Oluştur

```bash
terraform apply
```

> ⏱️ EKS cluster oluşturma yaklaşık **15-20 dakika** sürer.

### 6. kubectl'i Yapılandır

```bash
aws eks update-kubeconfig --region eu-central-1 --name my-eks-cluster
```

Veya Terraform output'undan al:

```bash
terraform output kubeconfig_command
```

### 7. Cluster'ı Test Et

```bash
kubectl get nodes
kubectl get pods --all-namespaces
```

---

## Dosya Yapısı

```
AWS_Project/
├── providers.tf        # AWS ve Kubernetes provider konfigürasyonu
├── variables.tf        # Tüm değişken tanımları
├── terraform.tfvars    # Değişken değerleri (GİZLİ - Git'e commit etme!)
├── vpc.tf              # VPC, subnet, NAT Gateway, Route Table, Security Group
├── eks.tf              # EKS Cluster, IAM rolleri, OIDC, Add-onlar
├── node_groups.tf      # EKS Worker Node grupları
├── outputs.tf          # Çıktı değerleri
├── .gitignore          # Hassas dosyaları Git'ten korur
└── README.md           # Bu dosya
```

---

## Özellikler

| Özellik | Açıklama |
|---------|----------|
| **VPC** | 3 AZ'de public + private subnet |
| **NAT Gateway** | Private subnet internet erişimi |
| **EKS Cluster** | Kubernetes 1.29 |
| **Managed Node Groups** | Auto Scaling, On-Demand veya Spot |
| **OIDC Provider** | IAM Roles for Service Accounts (IRSA) |
| **Add-ons** | CoreDNS, kube-proxy, VPC CNI, EBS CSI Driver |
| **CloudWatch Logs** | Control plane logları |
| **Security Groups** | Node ve cluster arası trafiği kontrol |

---

## Maliyet Tahmini (eu-central-1, Dev)

| Kaynak | Tahmini Aylık Maliyet |
|--------|----------------------|
| EKS Control Plane | ~$75 |
| 2x t3.medium Node | ~$60 |
| NAT Gateway | ~$35 |
| EBS (20GB x 2) | ~$4 |
| **Toplam** | **~$174/ay** |

> 💡 Maliyet azaltmak için: `single_nat_gateway = true` ve `capacity_type = "SPOT"` kullan.

---

## Cluster'ı Sil

```bash
terraform destroy
```

> ⚠️ Bu komut tüm kaynakları (VPC, EKS, node'lar) siler!

---

## Güvenlik Önerileri

1. `cluster_endpoint_public_access_cidrs` değerini kendi IP'nle sınırla
2. `terraform.tfvars` dosyasını asla Git'e commit etme
3. Remote state için S3 backend kullan (`providers.tf` içinde yorumda)
4. Prod ortamı için `single_nat_gateway = false` kullan
