variable "region" { type = string default = "ap-southeast-3" }
variable "project_name" { type = string default = "kpk" }
variable "environment" { type = string default = "prd" }
variable "vpc_cidr" { type = string default = "172.17.0.0/22" }
variable "public_subnet_cidrs" { type = list(string) default = ["172.17.0.0/24", "172.17.1.0/24"] }
variable "private_subnet_cidrs" { type = list(string) default = ["172.17.3.0/24", "172.17.2.0/24"] }
variable "ec2_key_name" { type = string }
variable "ec2_instance_type" { type = string default = "t3.micro" }
variable "ec2_ami_id" { type = string }
variable "allowed_ssh_cidr" { type = string default = "0.0.0.0/0" }
variable "rds_engine" { type = string default = "postgres" }
variable "rds_engine_version" { type = string default = "15.5" }
variable "rds_instance_class" { type = string default = "db.t3.micro" }
variable "rds_allocated_storage" { type = number default = 20 }
variable "rds_username" { type = string default = "admin" }
variable "rds_password" { type = string sensitive = true }
variable "db_allowed_sg_ids" { type = list(string) default = [] }