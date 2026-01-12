# Create the output for the VPC ID
output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}
# Create the output for the Subnet IDs
output "subnet_ids" {
  description = "The IDs of the Subnets"
  value       = [aws_subnet.public_1.id]
}
# Create the output for the Security Group ID
output "security_group_id" {
  description = "The ID of the Security Group"
  value       = aws_security_group.main.id
}
# Create the output for the EC2 Instance IP Address
output "instance_ip" {
  description = "The public IP address of the EC2 Instances"
  value       = [for i in aws_instance.public : i.public_ip]


}