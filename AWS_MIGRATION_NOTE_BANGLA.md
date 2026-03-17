# AWS Migration নোট (বাংলায়)

## তোমার বিদ্যমান EC2 Instance ব্যবহার করা

তুমি ইতিমধ্যে একটি EC2 instance তৈরি করেছো, তাই নতুন কিছু তৈরি করার দরকার নেই এবং **কোনো অতিরিক্ত খরচও হবে না**!

### তোমার Instance এর তথ্য

| বিষয়         | মান                                         |
| ------------- | ------------------------------------------- |
| Instance ID   | `i-006017cf9bdc7a507`                       |
| Public IP     | `44.208.3.170`                              |
| Region        | `us-east-1` (US East - N. Virginia)         |
| OS            | Ubuntu 24.04 LTS                            |
| Instance Type | `t2.medium`                                 |
| Key Pair      | `devops` (তোমার কাছে `devops.pem` ফাইল আছে) |

---

## কী পরিবর্তন হয়েছে (আগের তুলনায়)

### Terraform — এখন শুধু "দেখে", নতুন কিছু তৈরি করে না

আগে Terraform দিয়ে নতুন EC2 তৈরি হতো। এখন `data "aws_instance"` ব্যবহার করা হচ্ছে — এটা শুধু তোমার বিদ্যমান instance-এর তথ্য পড়ে, কোনো resource তৈরি বা নষ্ট করে না।

```
আগে:  resource "aws_instance" "prod" { ... }  ← নতুন EC2 তৈরি করতো
এখন:  data "aws_instance" "prod" { ... }      ← বিদ্যমান EC2 দেখে শুধু
```

### Ansible — IP এবং SSH key আপডেট হয়েছে

```ini
# আগে (Hostinger)
statusboard ansible_host=82.29.167.27
ansible_user=root
ansible_ssh_private_key_file=/root/.ssh/id_ed25519

# এখন (AWS)
statusboard ansible_host=44.208.3.170
ansible_user=ubuntu
ansible_ssh_private_key_file=~/.ssh/devops.pem
```

> **কেন `ubuntu`?** AWS-এর Ubuntu AMI তে default user হলো `ubuntu`, root নয়।
> **কেন `devops.pem`?** তুমি instance তৈরির সময় "devops" নামের key pair ব্যবহার করেছো।

---

## এখন যা করতে হবে (Step by Step)

### ধাপ ১: SSH Key তোমার মেশিনে ঠিকমতো রাখো

তুমি AWS থেকে `devops.pem` ফাইল download করেছিলে। সেটা `~/.ssh/` ফোল্ডারে রাখো এবং permission ঠিক করো:

**Linux/Mac এ:**

```bash
cp ~/Downloads/devops.pem ~/.ssh/devops.pem
chmod 400 ~/.ssh/devops.pem
```

**Windows এ (Git Bash বা WSL ব্যবহার করলে):**

```bash
cp /c/Users/YourName/Downloads/devops.pem ~/.ssh/devops.pem
chmod 400 ~/.ssh/devops.pem
```

### ধাপ ২: SSH দিয়ে instance-এ connect হওয়া যাচ্ছে কিনা টেস্ট করো

```bash
ssh -i ~/.ssh/devops.pem ubuntu@44.208.3.170
```

কাজ করলে তুমি EC2-র terminal দেখতে পাবে। `exit` দিয়ে বেরিয়ে আসো।

### ধাপ ৩: AWS Security Group চেক করো (পোর্ট খোলা আছে কিনা)

তোমার EC2-র Security Group-এ নিচের ports **Inbound** এ খোলা থাকতে হবে:

| Port | কারণ                           |
| ---- | ------------------------------ |
| 22   | SSH (Ansible connect করতে)     |
| 80   | HTTP (Caddy web server)        |
| 443  | HTTPS (Caddy SSL)              |
| 3000 | Grafana (monitoring dashboard) |
| 3001 | Uptime Kuma (status page)      |
| 9090 | Prometheus                     |
| 9100 | Node Exporter                  |

AWS Console → EC2 → তোমার instance → Security tab → Security groups link → Edit inbound rules

### ধাপ ৪: AWS CLI Configure করো (Terraform এর জন্য)

```bash
aws configure
# AWS Access Key ID: [তোমার access key]
# AWS Secret Access Key: [তোমার secret key]
# Default region: us-east-1
# Default output format: json
```

> Access key পেতে: AWS Console → IAM → Users → তোমার user → Security credentials → Create access key

### ধাপ ৫: Terraform দিয়ে instance এর তথ্য দেখো

```bash
cd ops/terraform/prod

# Provider download করো
terraform init

# Instance এর তথ্য দেখো (কিছুই তৈরি হবে না!)
terraform plan

# Output দেখো
terraform apply
# "yes" দিলে output এ IP, DNS দেখাবে
```

### ধাপ ৬: Ansible দিয়ে সব Deploy করো

```bash
cd ops/ansible

# প্রথমে Docker install করো server এ
ansible-playbook bootstrap.yml

# App deploy করো
ansible-playbook deploy.yml

# Monitoring stack deploy করো
ansible-playbook observability.yml
```

### ধাপ ৭: DuckDNS DNS আপডেট করো

তোমার DuckDNS অ্যাকাউন্টে গিয়ে domain গুলোর IP `44.208.3.170` করে দাও:

- `advanceddevopscourse.duckdns.org`
- `statusadvanceddevopscourse.duckdns.org`

তারপর browser এ গিয়ে দেখো কাজ করছে কিনা!

---

## সমস্যা হলে

**"Permission denied (publickey)"**

```bash
chmod 400 ~/.ssh/devops.pem
# অথবা পথ ঠিক আছে কিনা দেখো
ls -la ~/.ssh/devops.pem
```

**Ansible "UNREACHABLE"**

- Security Group-এ port 22 খোলা আছে কিনা চেক করো
- `ssh -i ~/.ssh/devops.pem ubuntu@44.208.3.170` manually চেষ্টা করো

**Terraform "NoCredentialProviders"**

- `aws configure` আবার চালাও এবং সঠিক keys দাও

---

## পরিবর্তিত ফাইলের তালিকা

| ফাইল                                  | কী হলো                                                    |
| ------------------------------------- | --------------------------------------------------------- |
| `ops/terraform/prod/main.tf`          | `resource` → `data source` (নতুন EC2 তৈরি হবে না)         |
| `ops/terraform/prod/variables.tf`     | শুধু `aws_region` আর `instance_id` লাগবে                  |
| `ops/terraform/prod/output.tf`        | data source থেকে IP/DNS output                            |
| `ops/terraform/prod/terraform.tfvars` | তোমার instance ID আর region সেট করা                       |
| `ops/ansible/inventory.ini`           | Real IP (`44.208.3.170`), user `ubuntu`, key `devops.pem` |
