data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_region" "current" {}

locals {
  ami_id = var.ami_id != "" ? var.ami_id : data.aws_ami.al2023.id
}

resource "aws_instance" "tailscale" {
  ami                    = local.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [var.tailscale_sg_id]
  iam_instance_profile   = var.instance_profile_name
  source_dest_check      = false

  metadata_options {
    http_tokens                 = "required"
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    secret_name      = var.secret_name
    hostname         = var.hostname
    enable_exit_node = var.enable_exit_node
    region           = data.aws_region.current.name
  })

  tags = {
    Name = "${var.name_prefix}-exit-node"
  }
}

resource "aws_eip" "tailscale" {
  domain = "vpc"

  tags = {
    Name = "${var.name_prefix}-exit-node-eip"
  }
}

resource "aws_eip_association" "tailscale" {
  allocation_id       = aws_eip.tailscale.id
  instance_id         = aws_instance.tailscale.id
  allow_reassociation = true
}
