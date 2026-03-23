# ─────────────────────────────────────────────────────────
# modules/jenkins/main.tf
# Creates: Jenkins EC2 in public subnet with Jenkins auto-installed
# ─────────────────────────────────────────────────────────

locals {
  jenkins_user_data = <<-EOF
    #!/bin/bash
    set -e

    # Update system
    yum update -y

    # Install Java (Jenkins requires Java 11+)
    amazon-linux-extras install java-openjdk11 -y

    # Install Jenkins
    wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
    rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
    yum install -y jenkins

    # Install Git and other tools
    yum install -y git python3 python3-pip

    # Install Terraform
    yum install -y yum-utils
    yum-config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
    yum install -y terraform

    # Start Jenkins
    systemctl enable jenkins
    systemctl start jenkins

    # Wait for Jenkins to start and get initial password
    sleep 30
    echo "Jenkins initial admin password:"
    cat /var/lib/jenkins/secrets/initialAdminPassword

    echo "Jenkins setup complete! Open http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):8080"
  EOF
}

# Jenkins EC2 instance (in public subnet so you can access UI)
resource "aws_instance" "jenkins" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.jenkins_sg_id]
  associate_public_ip_address = true
  user_data                   = base64encode(local.jenkins_user_data)

  root_block_device {
    volume_size = 20
    volume_type = "gp2"
  }

  tags = { Name = "${var.project_name}-jenkins" }
}
