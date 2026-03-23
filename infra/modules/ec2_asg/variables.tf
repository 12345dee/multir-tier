# modules/ec2_asg/variables.tf
variable "project_name"       { type = string }
variable "ami_id"             { type = string }
variable "instance_type"      { type = string }
variable "key_name"           { type = string }
variable "ec2_sg_id"          { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "target_group_arn"   { type = string }
variable "db_host"            { type = string }
variable "db_name"            { type = string }
variable "db_username"        { type = string }
variable "db_password"        { type = string; sensitive = true }
variable "min_size"           { type = number }
variable "max_size"           { type = number }
variable "desired_capacity"   { type = number }
variable "github_repo"        { type = string }
