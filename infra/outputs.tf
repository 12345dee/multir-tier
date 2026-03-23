# ─────────────────────────────────────────────────────────
# EMS — outputs.tf
# ─────────────────────────────────────────────────────────

output "alb_dns_name" {
  description = "Open this URL in browser to access the app"
  value       = "http://${module.alb.alb_dns_name}"
}

output "jenkins_public_ip" {
  description = "Jenkins server — open http://IP:8080"
  value       = "http://${module.jenkins.jenkins_public_ip}:8080"
}

output "rds_endpoint" {
  description = "RDS endpoint for DB connection"
  value       = module.rds.rds_endpoint
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}
