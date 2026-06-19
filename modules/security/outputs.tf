output "tailscale_sg_id" {
  description = "ID of the Tailscale security group."
  value       = aws_security_group.tailscale.id
}
