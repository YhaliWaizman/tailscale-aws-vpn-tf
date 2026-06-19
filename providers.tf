provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "secure-tailscale-exit-node"
      ManagedBy = "terraform"
    }
  }
}
