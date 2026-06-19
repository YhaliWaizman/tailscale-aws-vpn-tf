variable "public_subnet_id" {
  description = "ID of the public subnet to place the instance in."
  type        = string
}

variable "tailscale_sg_id" {
  description = "ID of the Tailscale security group to attach to the instance."
  type        = string
}

variable "instance_profile_name" {
  description = "Name of the IAM instance profile to attach to the instance."
  type        = string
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

variable "secret_name" {
  description = "Name of the AWS Secrets Manager secret holding the Tailscale auth key."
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
