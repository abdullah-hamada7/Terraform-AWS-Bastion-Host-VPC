variable "aws_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
  default     = "10.16.0.0/16"
}

variable "public_subnet_1_cidr" {
  description = "The CIDR block for the first public subnet (for bastion host)."
  type        = string
  default     = "10.16.1.0/24"
}

variable "public_subnet_2_cidr" {
  description = "The CIDR block for the second public subnet (for NAT GW and ALB)."
  type        = string
  default     = "10.16.2.0/24"
}

variable "private_subnet_1_cidr" {
  description = "The CIDR block for the first private subnet (for Web Servers)."
  type        = string
  default     = "10.16.11.0/24"
}

variable "private_subnet_2_cidr" {
  description = "The CIDR block for the second private subnet (for Web Servers)."
  type        = string
  default     = "10.16.12.0/24"
}

variable "instance_type" {
  description = "The EC2 instance type."
  type        = string
  default     = "t2.micro"
}

variable "s3_bucket_name" {
  description = "The name for the S3 bucket. Must be globally unique."
  type        = string
  default     = "my-s3-bucket-2092025"
}

variable "my_ip" {
  description = "Your local IP address to allow SSH access to the bastion host."
  type        = string
  default     = "102.186.188.144/32" # Replace with your IP.
}