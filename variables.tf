# Create the variable for the AWS region
variable "aws_region" {
  type        = string
  default     = "af-south-1"
  description = "The AWS region to deploy resources in"
}
# Create the variable for the VPC CIDR block
variable "vpc_cidr" {
  type        = string
  default     = "[10.0.0.0/16]"
    description = "The CIDR block for the VPC" 
}
# Create the variable for the public subnet CIDR blocks
variable "public_subnet_cidrs" {
  type        = string
  default     = "[10.0.1/24]"
  description = "A list of CIDR blocks for the public subnets"
}
# Create the variable for the security group description
variable "security_group_description" {
  type        = string
  default     = "Security group for the VPC"
    description = "The description for the security group"
}
# Create the variable for the tags
variable "tags" {
  type        = map(string)
  default     = {}
  description = "A map of tags to assign to resources"
}
# Create the variable for the instance type
variable "instance_type" {
  type        = string
  default     = "t3.micro"
  description = "The instance type for EC2 instances"
}
# Data source to find the latest Ubuntu AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical
  
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}