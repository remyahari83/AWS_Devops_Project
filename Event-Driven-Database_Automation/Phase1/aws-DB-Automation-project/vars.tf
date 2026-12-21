variable "AWS_REGION" {
  type    = string
  default = "us-east-1"
}

variable "MYIP" {
  description = "223.181.119.131/32"
  type        = string
}

variable "VPC_NAME" {
  type    = string
  default = "database-automation-vpc"
}

variable "Zone1" {
  type    = string
  default = "us-east-1a"
}

variable "VpcCIDR" {
  type    = string
  default = "172.21.0.0/16"
}

variable "PubSub1CIDR" {
  type    = string
  default = "172.21.1.0/24"
}

variable "PrivSub1CIDR" {
  type    = string
  default = "172.21.4.0/24"
}

variable "AMI_ID" {
  description = "Ubuntu AMI for the selected AWS region"
  type        = string
}

variable "UBUNTU_AMI_ID" {
  description = "Ubuntu AMI for Bastion and Automation EC2"
  type        = string
}

variable "ORACLE_AMI_ID" {
  description = "Oracle Linux 9 x86_64 AMI for Database EC2"
  type        = string
}

variable "DB_INSTANCE_TYPE" {
  description = "Database EC2 instance type"
  type        = string
  default     = "t3.micro"
}