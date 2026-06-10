variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix used for resource naming and tagging."
  type        = string
  default     = "minecraft-part2"
}

variable "instance_type" {
  description = "EC2 instance type for the Minecraft server."
  type        = string
  default     = "t3.small"
}

variable "minecraft_version" {
  description = "Minecraft Java server version to install."
  type        = string
  default     = "26.1.2"
}

variable "vpc_cidr" {
  description = "CIDR block for the dedicated VPC."
  type        = string
  default     = "10.42.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
  default     = "10.42.1.0/24"
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to open SSH on TCP 22. Use your IP for the deployment controller."
  type        = string
  default     = "0.0.0.0/0"
}

variable "allowed_minecraft_cidr" {
  description = "CIDR allowed to connect to Minecraft on TCP 25565. Use your IP for testing, or 0.0.0.0/0 for a demo."
  type        = string
  default     = "0.0.0.0/0"
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key uploaded to AWS for the EC2 instance."
  type        = string
  default     = "../.ssh/minecraft-part2.pub"
}

variable "root_volume_size_gb" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 20
}
