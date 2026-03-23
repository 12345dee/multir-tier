# ─────────────────────────────────────────────────────────
# modules/ec2_asg/main.tf
# Creates: Launch Template + Auto Scaling Group + CloudWatch alarms
# ─────────────────────────────────────────────────────────

locals {
  user_data = <<-EOF
    #!/bin/bash
    set -e

    # Update and install dependencies
    yum update -y
    yum install -y python3 python3-pip git

    # Install Python packages
    pip3 install flask pymysql gunicorn

    # Clone app from GitHub
    git clone ${var.github_repo} /home/ec2-user/ems
    cd /home/ec2-user/ems

    # Create systemd service so app restarts on reboot
    cat > /etc/systemd/system/ems.service <<EOL
    [Unit]
    Description=EMS Flask App
    After=network.target

    [Service]
    User=ec2-user
    WorkingDirectory=/home/ec2-user/ems/app
    Environment="DB_HOST=${var.db_host}"
    Environment="DB_USER=${var.db_username}"
    Environment="DB_PASSWORD=${var.db_password}"
    Environment="DB_NAME=${var.db_name}"
    ExecStart=/usr/local/bin/gunicorn --bind 0.0.0.0:5000 --workers 3 app:app
    Restart=always

    [Install]
    WantedBy=multi-user.target
    EOL

    # Enable and start the service
    systemctl daemon-reload
    systemctl enable ems
    systemctl start ems

    echo "EMS app started successfully!"
  EOF
}

# ── LAUNCH TEMPLATE ───────────────────────────────────────
resource "aws_launch_template" "main" {
  name_prefix   = "${var.project_name}-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [var.ec2_sg_id]
  }

  user_data = base64encode(local.user_data)

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name    = "${var.project_name}-ec2"
      Project = var.project_name
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ── AUTO SCALING GROUP ────────────────────────────────────
resource "aws_autoscaling_group" "main" {
  name                      = "${var.project_name}-asg"
  min_size                  = var.min_size
  max_size                  = var.max_size
  desired_capacity          = var.desired_capacity
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [var.target_group_arn]
  health_check_type         = "ELB"
  health_check_grace_period = 300
  wait_for_capacity_timeout = "10m"

  launch_template {
    id      = aws_launch_template.main.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-ec2"
    propagate_at_launch = true
  }
}

# ── SCALE UP POLICY (CPU > 70%) ───────────────────────────
resource "aws_autoscaling_policy" "scale_up" {
  name                   = "${var.project_name}-scale-up"
  autoscaling_group_name = aws_autoscaling_group.main.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = 1
  cooldown               = 300
}

resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.project_name}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 70
  alarm_actions       = [aws_autoscaling_policy.scale_up.arn]
  dimensions          = { AutoScalingGroupName = aws_autoscaling_group.main.name }
}

# ── SCALE DOWN POLICY (CPU < 30%) ────────────────────────
resource "aws_autoscaling_policy" "scale_down" {
  name                   = "${var.project_name}-scale-down"
  autoscaling_group_name = aws_autoscaling_group.main.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = -1
  cooldown               = 300
}

resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "${var.project_name}-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 30
  alarm_actions       = [aws_autoscaling_policy.scale_down.arn]
  dimensions          = { AutoScalingGroupName = aws_autoscaling_group.main.name }
}
