variable "name_prefix" {
  description = "Prefix used when naming IAM resources."
  type        = string
  default     = "tailscale"
}

variable "secret_arn" {
  description = "ARN of the AWS Secrets Manager secret holding the Tailscale auth key."
  type        = string
}
