# ─────────────────────────────────────────────────────────
# EMS — variables.tf
# ─────────────────────────────────────────────────────────

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name — used as prefix for all resources"
  type        = string
  default     = "ems"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

# ── VPC ───────────────────────────────────────────────────
variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs — one per AZ"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs — one per AZ"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "availability_zones" {
  description = "Availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

# ── EC2 ───────────────────────────────────────────────────
variable "ami_id" {
  description = "Amazon Linux 2 AMI ID"
  type        = string
  default     = "ami-0c02fb55956c7d316"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "EC2 Key Pair name"
  type        = string
}

variable "my_ip" {
  description = "Your IP for SSH (format: x.x.x.x/32)"
  type        = string
}

variable "github_repo" {
  description = "GitHub repo URL for the app"
  type        = string
  default     = "https://github.com/YOUR_USERNAME/ems-aws.git"
}

# ── AUTO SCALING ─────────────────────────────────────────
variable "asg_min_size" {
  type    = number
  default = 2
}

variable "asg_max_size" {
  type    = number
  default = 4
}

variable "asg_desired_capacity" {
  type    = number
  default = 2
}

# ── RDS ───────────────────────────────────────────────────
variable "db_instance_class" {
  type    = string
  default = "db.t2.micro"
}

variable "db_name" {
  type    = string
  default = "intel"
}

variable "db_username" {
  type    = string
  default = "intel"
}

variable "db_password" {
  type      = string
  sensitive = true
  default   = "intel123"
}
