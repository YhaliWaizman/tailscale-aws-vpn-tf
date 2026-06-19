output "instance_profile_name" {
  description = "Name of the IAM instance profile for the Tailscale instance."
  value       = aws_iam_instance_profile.this.name
}

output "role_arn" {
  description = "ARN of the IAM role for the Tailscale instance."
  value       = aws_iam_role.this.arn
}
