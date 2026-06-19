# Tailscale exit-node security group.
# NO ingress rules are defined — Tailscale/WireGuard establishes all sessions
# via outbound connections and UDP NAT traversal (STUN/DERP), so zero inbound
# ports are required or opened.
resource "aws_security_group" "tailscale" {
  name        = "${var.name_prefix}-exit-node"
  description = "Tailscale exit node: zero inbound, least-privilege egress only."
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-exit-node"
  }
}

# ── Egress rules ────────────────────────────────────────────────────────────

# Tailscale WireGuard direct connections
resource "aws_vpc_security_group_egress_rule" "wireguard_udp" {
  security_group_id = aws_security_group.tailscale.id
  description       = "Tailscale WireGuard direct connections"
  ip_protocol       = "udp"
  from_port         = 41641
  to_port           = 41641
  cidr_ipv4         = "0.0.0.0/0"
}

# STUN / DERP NAT traversal
resource "aws_vpc_security_group_egress_rule" "stun_derp_udp" {
  security_group_id = aws_security_group.tailscale.id
  description       = "STUN / DERP NAT traversal"
  ip_protocol       = "udp"
  from_port         = 3478
  to_port           = 3478
  cidr_ipv4         = "0.0.0.0/0"
}

# HTTPS: Tailscale control plane, DERP relay fallback, Secrets Manager/SSM/package endpoints
resource "aws_vpc_security_group_egress_rule" "https_tcp" {
  security_group_id = aws_security_group.tailscale.id
  description       = "HTTPS: Tailscale control plane, DERP relay fallback, Secrets Manager/SSM/package endpoints"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

# DNS resolution within VPC — TCP
resource "aws_vpc_security_group_egress_rule" "dns_tcp" {
  security_group_id = aws_security_group.tailscale.id
  description       = "DNS resolution within VPC"
  ip_protocol       = "tcp"
  from_port         = 53
  to_port           = 53
  cidr_ipv4         = var.vpc_dns_cidr
}

# DNS resolution within VPC — UDP
resource "aws_vpc_security_group_egress_rule" "dns_udp" {
  security_group_id = aws_security_group.tailscale.id
  description       = "DNS resolution within VPC"
  ip_protocol       = "udp"
  from_port         = 53
  to_port           = 53
  cidr_ipv4         = var.vpc_dns_cidr
}
