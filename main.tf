# Look up the existing Secrets Manager secret by name so that only its ARN
# is referenced in state — the auth key value is never read by Terraform.
data "aws_secretsmanager_secret" "tailscale" {
  name = var.tailscale_secret_name
}

module "vpc" {
  source = "./modules/vpc"

  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  availability_zone  = var.availability_zone
  name_prefix        = var.name_prefix
}

module "iam" {
  source = "./modules/iam"

  name_prefix = var.name_prefix
  secret_arn  = data.aws_secretsmanager_secret.tailscale.arn
}

module "security" {
  source = "./modules/security"

  vpc_id       = module.vpc.vpc_id
  name_prefix  = var.name_prefix
  vpc_dns_cidr = var.vpc_cidr
}

module "compute" {
  source = "./modules/compute"

  public_subnet_id      = module.vpc.public_subnet_id
  tailscale_sg_id       = module.security.tailscale_sg_id
  instance_profile_name = module.iam.instance_profile_name
  instance_type         = var.instance_type
  ami_id                = var.ami_id
  secret_name           = var.tailscale_secret_name
  hostname              = var.hostname
  enable_exit_node      = var.enable_exit_node
  name_prefix           = var.name_prefix
}
