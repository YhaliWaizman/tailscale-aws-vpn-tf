output "exit_node_public_ip" {
  description = "Elastic IP address of the Tailscale exit node."
  value       = module.compute.public_ip
}

output "instance_id" {
  description = "EC2 instance ID of the Tailscale exit node."
  value       = module.compute.instance_id
}

output "tailscale_hostname" {
  description = "Tailscale device hostname registered for the exit node."
  value       = module.compute.tailscale_hostname
}

output "ssm_start_session_command" {
  description = "AWS CLI command to open an SSM session to the exit node (no SSH key required)."
  value       = "aws ssm start-session --target ${module.compute.instance_id} --region ${var.region}"
}
