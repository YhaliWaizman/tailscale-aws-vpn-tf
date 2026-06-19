variable "vpc_id" {
  description = "ID of the VPC the security groups belong to."
  type        = string
}

variable "name_prefix" {
  description = "Prefix used when naming and tagging resources."
  type        = string
  default     = "tailscale"
}

variable "vpc_dns_cidr" {
  description = "CIDR block of the VPC used to optionally scope DNS egress."
  type        = string
  default     = "10.0.0.0/16"
}
