#!/bin/bash
# ── EC2 Bootstrap Script ──
# Paste this in EC2 → Advanced Details → User Data when launching

yum update -y
yum install -y python3 python3-pip git

# Install app dependencies
pip3 install flask pymysql gunicorn

# Create app directory
mkdir -p /home/ec2-user/ems
cd /home/ec2-user/ems

# ── Paste your app files here OR clone from GitHub ──
# git clone https://github.com/YOUR_USERNAME/ems-app.git .

# Set environment variables (replace with your RDS endpoint)
echo "export DB_HOST=your-rds-endpoint.rds.amazonaws.com" >> /etc/environment
echo "export DB_USER=intel"         >> /etc/environment
echo "export DB_PASSWORD=intel123"  >> /etc/environment
echo "export DB_NAME=intel"         >> /etc/environment
source /etc/environment

# Run with gunicorn (production server, not flask dev server)
cd /home/ec2-user/ems
gunicorn --bind 0.0.0.0:80 --workers 3 app:app --daemon

echo "EMS App is running on port 80"
