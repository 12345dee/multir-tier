#!/bin/bash
# ── Jenkins EC2 Bootstrap Script ─────────────────────────
# Paste this in EC2 User Data when launching Jenkins server
# Instance type: t2.medium (Jenkins needs more RAM than t2.micro)
# AMI: Amazon Linux 2

set -e

echo "=== Installing Java (Jenkins needs Java) ==="
yum update -y
yum install -y java-11-amazon-corretto git curl wget unzip

echo "=== Installing Jenkins ==="
wget -O /etc/yum.repos.d/jenkins.repo \
    https://pkg.jenkins.io/redhat-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
yum install -y jenkins
systemctl start jenkins
systemctl enable jenkins

echo "=== Installing Python3 ==="
yum install -y python3 python3-pip
pip3 install pytest flask pymysql

echo "=== Installing Terraform ==="
yum install -y yum-utils
yum-config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
yum install -y terraform

echo "=== Installing AWS CLI ==="
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install

echo "=== Jenkins is running on port 8080 ==="
echo "=== Get initial admin password: ==="
cat /var/lib/jenkins/secrets/initialAdminPassword
