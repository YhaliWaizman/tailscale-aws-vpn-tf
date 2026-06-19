output "instance_id" {
  description = "ID of the Tailscale EC2 instance."
  value       = aws_instance.tailscale.id
}

output "public_ip" {
  description = "Elastic IP address associated with the Tailscale instance."
  value       = aws_eip.tailscale.public_ip
}

output "tailscale_hostname" {
  description = "Tailscale device hostname for the exit node."
  value       = var.hostname
}
