# Hostinger → AWS Migration নোট (বাংলায়)

## কী কী বদলানো হলো?

### 1. Terraform (Infrastructure as Code)

আগে **Hostinger VPS** provider ব্যবহার হচ্ছিল। এখন **AWS** provider দিয়ে কাজ হবে।

| আগে (Hostinger)                     | এখন (AWS)                              |
| ------------------------------------ | --------------------------------------- |
| `hostinger_vps` resource             | `aws_instance` (EC2) resource           |
| Hostinger API Token লাগতো           | AWS Access Key + Secret Key লাগবে       |
| `data_center_id` দিয়ে location সেট  | `aws_region` দিয়ে region সেট (যেমন ap-south-1 = Mumbai) |
| `template_id` দিয়ে OS সিলেক্ট      | `ami_id` দিয়ে OS সিলেক্ট (AMI = Amazon Machine Image) |
| `plan` দিয়ে VPS size সেট           | `instance_type` দিয়ে size সেট (যেমন t3.micro) |
| password দিয়ে login                 | SSH key pair দিয়ে login                 |

**নতুন যা যোগ হলো:**
- **Security Group** — এটা AWS-এর firewall। কোন port খোলা থাকবে সেটা এখানে বলে দেওয়া হয়। আমরা SSH (22), HTTP (80), HTTPS (443), Grafana (3000), Prometheus (9090), Node Exporter (9100), Uptime Kuma (3001) খুলে দিয়েছি।
- **Key Pair** — SSH public key AWS-এ আপলোড হবে, আর private key তোমার মেশিনে থাকবে।
- **EBS Volume** — 30 GB gp3 disk (Hostinger-এ এটা automatically plan এর সাথে আসতো)।

### 2. Ansible (Server Configuration)

| আগে (Hostinger)                     | এখন (AWS)                              |
| ------------------------------------ | --------------------------------------- |
| `ansible_user=root`                  | `ansible_user=ubuntu` (AWS Ubuntu AMI তে default user হলো `ubuntu`) |
| `ansible_host=82.29.167.27`          | `ansible_host=YOUR_EC2_PUBLIC_IP` (terraform apply এর পর IP পাবে) |

**bootstrap.yml, deploy.yml, observability.yml** — এগুলো আগের মতোই কাজ করবে! কারণ এগুলো Ubuntu server-এ Docker install করে, code deploy করে — সেটা Hostinger হোক আর AWS হোক, Ubuntu তো Ubuntu-ই!

### 3. যা বদলায়নি (App, Docker, Monitoring)

এগুলো **আগের মতোই** আছে, কোনো পরিবর্তন লাগেনি:
- `app/` ফোল্ডারের সব কোড (React frontend, Node.js backend, MongoDB)
- `compose.yaml` (Docker services)
- `Caddyfile` (reverse proxy)
- `ops/observability/` (Prometheus, Grafana, Node Exporter, cAdvisor, Blackbox)
- `ops/tests/k6/` (Load testing)

কারণ এগুলো Docker container-এ চলে — provider যেই হোক, container তো same!

---

## AWS তে Deploy করার ধাপ (Step by Step)

### ধাপ ১: AWS CLI সেটআপ

```bash
# AWS CLI install করো (যদি না থাকে)
# https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html

# AWS credentials configure করো
aws configure
# তোমার Access Key ID, Secret Access Key, Region (ap-south-1), Output format (json) দাও
```

### ধাপ ২: SSH Key তৈরি করো (যদি না থাকে)

```bash
ssh-keygen -t ed25519 -C "tomar-email@example.com"
# Enter চাপতে থাকো (default location আর no passphrase)

# Public key দেখো
cat ~/.ssh/id_ed25519.pub
```

### ধাপ ৩: Terraform tfvars আপডেট করো

`ops/terraform/prod/terraform.tfvars` ফাইলে তোমার SSH public key পেস্ট করো:
```hcl
ssh_public_key = "ssh-ed25519 AAAA... tomar-email@example.com"
```

### ধাপ ৪: Terraform দিয়ে EC2 তৈরি করো

```bash
cd ops/terraform/prod

# Provider download করো
terraform init

# কী কী তৈরি হবে দেখো (dry run)
terraform plan

# সত্যি সত্যি তৈরি করো
terraform apply
# "yes" টাইপ করো

# Output-এ public IP পাবে — সেটা কপি করো!
```

### ধাপ ৫: Ansible Inventory আপডেট করো

`ops/ansible/inventory.ini` ফাইলে EC2-র IP বসাও:
```ini
[prod]
statusboard ansible_host=<TERRAFORM_OUTPUT_থেকে_পাওয়া_IP>
```

### ধাপ ৬: Ansible দিয়ে সব Deploy করো

```bash
cd ops/ansible

# প্রথমে Docker install করো server-এ
ansible-playbook bootstrap.yml

# App deploy করো
ansible-playbook deploy.yml

# Monitoring stack deploy করো
ansible-playbook observability.yml
```

### ধাপ ৭: DNS আপডেট করো

DuckDNS-এ গিয়ে তোমার নতুন EC2 IP সেট করো:
- `advanceddevopscourse.duckdns.org` → নতুন EC2 IP
- `statusadvanceddevopscourse.duckdns.org` → নতুন EC2 IP

---

## খরচের তুলনা (Cost Comparison)

| Resource        | AWS Free Tier                    | Free Tier শেষ হলে (ap-south-1)  |
| --------------- | -------------------------------- | ------------------------------- |
| t3.micro EC2    | ১২ মাস ফ্রি (750 hrs/month)     | ~$7.6/month                     |
| 30 GB gp3 EBS   | ১২ মাস ফ্রি (30 GB পর্যন্ত)    | ~$2.4/month                     |
| Data Transfer   | 100 GB/month ফ্রি               | $0.09/GB পরে                    |

> **টিপ:** যদি নতুন AWS অ্যাকাউন্ট হয়, তাহলে প্রথম ১ বছর t3.micro ফ্রি!

---

## সমস্যা হলে (Troubleshooting)

**"Permission denied" SSH-এ?**
```bash
chmod 400 ~/.ssh/id_ed25519
ssh -i ~/.ssh/id_ed25519 ubuntu@<EC2_IP>
```

**EC2 তে connect হচ্ছে না?**
- Security Group-এ port 22 খোলা আছে কিনা চেক করো
- EC2 instance running state-এ আছে কিনা দেখো
- Public IP আছে কিনা দেখো

**Terraform apply fail করছে?**
- `aws configure` ঠিকমতো হয়েছে কিনা চেক করো
- AMI ID তোমার region-এ available কিনা দেখো

---

## ফাইল পরিবর্তনের সারসংক্ষেপ

| ফাইল | কী হলো |
| --- | --- |
| `ops/terraform/prod/main.tf` | Hostinger provider → AWS provider, EC2 + Security Group + Key Pair |
| `ops/terraform/prod/variables.tf` | Hostinger variables → AWS variables |
| `ops/terraform/prod/output.tf` | Hostinger outputs → AWS outputs (instance_id, public_ip, public_dns) |
| `ops/terraform/prod/terraform.tfvars` | Hostinger config → AWS config |
| `ops/terraform/prod/terraform.tfvars.example` | Updated example for AWS |
| `ops/ansible/inventory.ini` | user: root → ubuntu, IP placeholder |
| Old state files | মুছে ফেলা হয়েছে (.terraform/, .terraform.lock.hcl, terraform.tfstate) |
