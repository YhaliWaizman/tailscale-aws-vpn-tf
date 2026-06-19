terraform {
  # Local backend is used by default. State is written to ./terraform.tfstate.
  backend "local" {}
}

# ---------------------------------------------------------------------------
# Remote backend example (S3 + DynamoDB state locking).
# To use a remote backend, comment out the local backend block above and
# uncomment the block below after creating the bucket and lock table.
# ---------------------------------------------------------------------------
# terraform {
#   backend "s3" {
#     bucket         = "my-terraform-state-bucket"
#     key            = "tailscale/terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "my-terraform-locks"
#     encrypt        = true
#   }
# }
