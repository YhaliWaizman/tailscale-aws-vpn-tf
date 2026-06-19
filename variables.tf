variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "availability_zone" {
  description = "Availability Zone for the public subnet."
  type        = string
  default     = "us-east-1a"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance type for the Tailscale exit node."
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Optional explicit AMI ID for AL2023. If empty, a recent AL2023 AMI is used."
  type        = string
  default     = ""
}

variable "tailscale_secret_name" {
  description = "Name of an existing AWS Secrets Manager secret holding the Tailscale auth key."
  type        = string
}

variable "hostname" {
  description = "Tailscale device hostname for the exit node."
  type        = string
  default     = "aws-exit-node"
}

variable "enable_exit_node" {
  description = "If true, configure this Tailscale instance as an exit node."
  type        = bool
  default     = true
}

variable "name_prefix" {
  description = "Prefix used when naming and tagging resources."
  type        = string
  default     = "tailscale"
}
