output "instance_id" {
  description = "The EC2 instance ID."
  value       = aws_instance.minecraft.id
}

output "instance_public_ip" {
  description = "Public IP address that the Minecraft client should use."
  value       = aws_eip.minecraft.public_ip
}

output "instance_public_dns" {
  description = "Public DNS name for the EC2 instance."
  value       = aws_instance.minecraft.public_dns
}

output "ssh_user" {
  description = "Username used by Ansible and SSH on Amazon Linux 2023."
  value       = "ec2-user"
}

output "ssh_private_key_path" {
  description = "Local path to the private key used for SSH automation."
  value       = "../.ssh/minecraft-part2"
}

output "security_group_id" {
  description = "Security group that allows TCP 25565."
  value       = aws_security_group.minecraft.id
}

output "vpc_id" {
  description = "Dedicated VPC ID."
  value       = aws_vpc.this.id
}
