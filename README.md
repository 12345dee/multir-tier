# EMS — Employee Management System on AWS

![Python](https://img.shields.io/badge/Python-Flask-blue?style=flat-square)
![Terraform](https://img.shields.io/badge/IaC-Terraform-purple?style=flat-square)
![Jenkins](https://img.shields.io/badge/CI/CD-Jenkins-red?style=flat-square)
![AWS](https://img.shields.io/badge/AWS-EC2%20%7C%20RDS%20%7C%20VPC%20%7C%20ALB%20%7C%20ASG-orange?style=flat-square)

> Intellipaat AWS Solutions Architect — Project 2: Multi-Tier Application

Full-stack Employee Management System deployed on a custom AWS VPC using
Terraform for infrastructure and Jenkins for CI/CD.

---

## Architecture

```
Internet
    |
Internet Gateway
    |
VPC 10.0.0.0/16
    |
  Public Subnets (10.0.1.0/24 | 10.0.2.0/24)
  |-- App Load Balancer (internet-facing)
  |-- NAT Gateway
  |-- Jenkins EC2
    |
  Private Subnets (10.0.3.0/24 | 10.0.4.0/24)
  |-- Auto Scaling Group (min 2 EC2s running Flask)
  |-- RDS MySQL 8.0
```

---

## Repo Structure

```
ems-aws/
├── app/                        # Flask application
│   ├── app.py
│   ├── requirements.txt
│   └── templates/
├── infra/                      # Terraform infrastructure
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   └── modules/
│       ├── vpc/
│       ├── security_groups/
│       ├── rds/
│       ├── alb/
│       ├── ec2_asg/
│       └── jenkins/
├── jenkins/
│   └── Jenkinsfile
├── scripts/
│   └── setup_db.sql
├── .gitignore
└── README.md
```

---

## Deploy in 4 Steps

### Step 1 — Terraform

```bash
cd infra
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars with your values
terraform init
terraform plan
terraform apply
```

Outputs after apply:
- `alb_dns_name` — open in browser to see the app
- `jenkins_public_ip` — open :8080 for Jenkins UI
- `rds_endpoint` — use in DB setup

### Step 2 — Setup DB

```bash
mysql -h <rds_endpoint> -u intel -pintel123 < scripts/setup_db.sql
```

### Step 3 — Setup Jenkins

1. Open `http://<jenkins_ip>:8080`
2. Get password: `ssh ec2-user@<jenkins_ip> "sudo cat /var/lib/jenkins/secrets/initialAdminPassword"`
3. Add credentials: `EC2_HOST`, `EC2_SSH_KEY`, `DB_HOST`, `DB_PASSWORD`
4. Create Pipeline job pointing to this repo
5. Add GitHub webhook → `http://<jenkins_ip>:8080/github-webhook/`

### Step 4 — Test Pipeline

```bash
echo "# test" >> app/app.py
git add . && git commit -m "test pipeline" && git push
```

Jenkins auto-runs: Checkout → Test → Build → Deploy → Health Check

---

## Useful Commands

```bash
terraform plan      # preview changes
terraform apply     # create infra
terraform destroy   # delete all (saves cost)
```

## Security Groups

| Resource | Port | Source       |
|----------|------|--------------|
| ALB      | 80   | Internet     |
| Jenkins  | 8080 | Your IP      |
| EC2      | 5000 | ALB SG only  |
| RDS      | 3306 | EC2 SG only  |

---

*Intellipaat AWS Solutions Architect Training*
