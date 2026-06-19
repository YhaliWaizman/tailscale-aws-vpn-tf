# Tailscale Exit Node on AWS (Hardened, Terraform)

A production-ready Terraform configuration that deploys a hardened Tailscale exit node on AWS. This enables secure connectivity and lawful egress of internet traffic through an AWS-hosted endpoint within your private Tailnet. The exit node provides a stable, fixed public IP address (Elastic IP) and is managed via AWS Systems Manager Session Manager with zero inbound network access. **This configuration is intended for lawful personal use only — not for circumventing subscriptions, regional content restrictions, or applicable laws.**

## Architecture

The deployment consists of:

- **VPC with isolated subnets**: A public subnet (10.0.1.0/24) hosts the exit node; a private subnet is available for future internal workloads.
- **Amazon Linux 2023 EC2 instance** running the Tailscale daemon, configured to advertise itself as an exit node to your Tailnet.
- **Elastic IP**: A static public IP address bound to the exit node for stable, predictable egress.
- **Zero-inbound security group**: The instance has no inbound rules; all management is via SSM Session Manager (no SSH keys, no port 22).
- **Least-privilege IAM role**: The instance reads only the Tailscale auth key from AWS Secrets Manager; no other permissions.
- **Secrets Manager integration**: The Tailscale auth key is stored securely in Secrets Manager and never written to Terraform state or instance logs.
- **IMDSv2 enforcement**: Metadata Service v2 is required for all metadata requests, hardening against SSRF vulnerabilities.
- **Encrypted EBS**: All volumes are encrypted at rest by default.

## Repository Layout

| File/Directory | Purpose |
| --- | --- |
| `main.tf` | Root module orchestration; calls VPC, IAM, security, and compute submodules. |
| `variables.tf` | Input variables (region, instance type, Tailscale secret name, hostname). |
| `outputs.tf` | Output values (public IP, instance ID, hostname, SSM command). |
| `terraform.tfvars.example` | Example `.tfvars` file; copy and customize. |
| `backend.tf` | Local backend by default; commented S3 example for remote state. |
| `providers.tf` | AWS provider configuration. |
| `versions.tf` | Required Terraform version (>= 1.5) and provider versions. |
| `scripts/tf.sh` | Wrapper that exports AWS CLI credentials and runs Terraform in the project directory. |
| `modules/vpc` | VPC, subnets, Internet Gateway, and route tables. |
| `modules/iam` | IAM role and instance profile; read-only Secrets Manager access. |
| `modules/security` | Security groups (zero-inbound exit node SG). |
| `modules/compute` | EC2 instance, Elastic IP, user data bootstrap script. |

## Prerequisites

1. **Terraform >= 1.5** and AWS CLI v2 installed locally.
2. **AWS credentials** configured with permissions to create VPC, IAM, EC2, EIP, security groups, and read Secrets Manager.
3. **A Tailscale account** (free or paid). Visit https://tailscale.com to sign up.
4. **Tailscale auth key** created and stored in AWS Secrets Manager:
   
   **Steps:**
   - Log in to the Tailscale admin console: https://login.tailscale.com/admin/settings/keys
   - Click **Create auth key**.
   - Configure the key:
     - **Reusable**: Off (recommended; creates single-use key)
     - **Ephemeral**: Optional (recommended; auto-removes node if offline for 7 days)
     - **Pre-approved**: On (optional; bypasses interactive approval)
     - **Tags**: Consider adding a tag like `tag:exit-node` for ACL-based restrictions
   - Copy the generated key (format: `tskey-auth-XXXX...`).
   - Store it in AWS Secrets Manager as plaintext:
     ```bash
     aws secretsmanager create-secret \
       --name tailscale/auth-key \
       --secret-string 'tskey-auth-XXXX...'
     ```
   - The secret name must match the `tailscale_secret_name` variable in your `.tfvars`.

## Usage

### 1. Prepare Variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` to set your desired values:

| Variable | Type | Default | Description |
| --- | --- | --- | --- |
| `region` | string | `us-east-1` | AWS region for deployment. |
| `availability_zone` | string | `us-east-1a` | Availability Zone for the public subnet. |
| `vpc_cidr` | string | `10.0.0.0/16` | CIDR block for the VPC. |
| `public_subnet_cidr` | string | `10.0.1.0/24` | CIDR block for the public subnet. |
| `instance_type` | string | `t3.micro` | EC2 instance type (t3.micro is free-tier eligible). |
| `ami_id` | string | `""` | Optional explicit AMI ID for Amazon Linux 2023; if empty, auto-lookup is used. |
| `tailscale_secret_name` | string | — | **Required**. Name of the Secrets Manager secret holding the Tailscale auth key (e.g., `tailscale/auth-key`). |
| `hostname` | string | `aws-exit-node` | Device name in Tailscale admin console. |
| `enable_exit_node` | bool | `true` | If true, configure this instance as an exit node. |
| `name_prefix` | string | `tailscale` | Prefix for AWS resource names and tags. |

**Example .tfvars:**
```hcl
region            = "us-east-1"
availability_zone = "us-east-1a"
instance_type     = "t3.micro"
tailscale_secret_name = "tailscale/auth-key"
hostname          = "aws-exit-node"
enable_exit_node  = true
name_prefix       = "tailscale"
```

### 2. Initialize and Deploy

```bash
./scripts/tf.sh init
./scripts/tf.sh plan
./scripts/tf.sh apply
```

This wrapper ensures Terraform runs with the correct context each time:
- Exports AWS credentials from the AWS CLI credential chain (`aws configure export-credentials`).
- Disables EC2 IMDS fallback (`AWS_EC2_METADATA_DISABLED=true`) to avoid local credential errors/timeouts.
- Forces Terraform to run from this repository root (`-chdir`).

For plan/apply parity, use a saved plan file:

```bash
./scripts/tf.sh plan -out=tfplan
./scripts/tf.sh apply tfplan
```

After `apply` completes, note the outputs:
- `exit_node_public_ip`: Elastic IP address of the exit node.
- `instance_id`: EC2 instance ID for reference.
- `tailscale_hostname`: Device name in Tailnet.
- `ssm_start_session_command`: CLI command for admin access.

## Post-Deployment: Approve the Exit Node

Once the instance boots and Tailscale connects, the node appears in your Tailnet but is **not yet active as an exit node**. You must approve it:

1. Visit https://login.tailscale.com/admin/machines
2. Find the node with the hostname you configured (e.g., `aws-exit-node`).
3. Click the node to open its details.
4. Go to **Route settings** and enable **Use as exit node**.
5. Tailscale may prompt for approval depending on your tailnet lock and ACL settings.

Once approved, the exit node is available for selection on your client devices.

## Using the Exit Node

On any Tailscale client device (macOS, Linux, Windows, iOS, Android):

1. Open the Tailscale client menu.
2. Go to **Exit node** or **Use exit node**.
3. Select the exit node hostname (e.g., `aws-exit-node`).
4. All traffic from that device now exits through your AWS instance (Elastic IP).

To verify:
```bash
curl https://ipinfo.io/ip
# Output should show your Elastic IP address
```

## Administration & Maintenance

**No SSH key is required or configured.** All administrative access is through AWS Systems Manager Session Manager:

```bash
aws ssm start-session --target <instance-id> --region <region>
```

This opens an interactive session directly to the instance as the `ec2-user` user. From there, you can:

- View Tailscale status: `sudo tailscale status`
- View logs: `sudo journalctl -u tailscaled -f`
- Manage Tailscale: `sudo tailscale <command>`

Example: View exit node routes advertised to the Tailnet:
```bash
sudo tailscale status --peers
```
### in case you want to scale down, the steps are

#### Option 1 - scale down EC2:
```bash
# Get instance ID from Terraform output
terraform output instance_id

# Stop it
aws ec2 stop-instances --instance-ids <instance-id> --region us-east-1
```
- Elastic IP stays associated (no charge while associated to a stopped instance)
- Tailscale config and EBS data persist
- Start it again in ~30 seconds when needed
#### option 2 - permanent delete:
```bash
terraform destroy
```
This removes everything. You'd need to re-provision (and create a new Tailscale auth key) when you want it back.
## Security Notes

### Network Isolation
- **Zero-inbound security group**: The exit node's security group has no inbound rules, preventing any unsolicited external traffic.
- **Egress-only by design**: The instance communicates outbound to Tailscale coordination servers and to Secrets Manager to fetch the auth key; no inbound access is permitted.

### Identity & Authentication
- **IAM role with least privilege**: The instance has read-only access to a single Secrets Manager secret (the auth key). No EC2, S3, DynamoDB, or other service access.
- **Auth key protection**: The Tailscale auth key is retrieved at boot time directly from Secrets Manager and immediately unset from the shell environment. It is never logged, written to disk, or stored in Terraform state.

### Encryption & Hardening
- **IMDSv2 enforced**: Instance metadata requests require the secure IMDSv2 protocol, mitigating SSRF attacks.
- **Encrypted EBS volumes**: All volumes are encrypted at rest with AWS-managed keys by default.
- **Tailscale SSH disabled**: The Tailscale SSH feature is explicitly disabled (`--ssh=false`) for simplicity; manage the node via Systems Manager instead.

### Tailnet Security Best Practices
- **Tailnet lock**: Enable Tailnet lock in the Tailscale admin console to prevent unauthorized node enrollments.
- **Tailnet ACLs**: Define granular access policies in your `tailnet.acl` to restrict which devices can route through the exit node.
- **Ephemeral keys**: If using ephemeral auth keys, the node is automatically removed from the Tailnet if offline for 7 days, reducing stale machine clutter.

## Remote State Management

By default, Terraform state is stored locally (`terraform.tfstate`). For team environments and CI/CD, migrate to remote state:

**Option 1: S3 backend (commented in `backend.tf`)**
```hcl
terraform {
  backend "s3" {
    bucket         = "my-terraform-state"
    key            = "vpn/tailscale.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform_locks"
  }
}
```

Then run `terraform init` to migrate.

## Troubleshooting

| Issue | Solution |
| --- | --- |
| Instance not connecting to Tailscale | Verify the auth key is valid and stored in Secrets Manager. Check instance user data logs: `sudo cat /var/log/cloud-init-output.log`. |
| Cannot SSH via Systems Manager | Ensure the IAM role has `ssm:StartSession` permission (included by default). Verify the instance is in a public subnet or has internet access. |
| Exit node not appearing in Tailnet | Check instance cloud-init logs and the Tailscale daemon status: `sudo systemctl status tailscaled`. |
| Exit node appears but cannot route traffic | Confirm you have approved the exit node in the Tailscale admin console (**Route settings** > **Use as exit node**). |
| Tailscale commands fail with permission denied | Use `sudo` when invoking `tailscale` commands (e.g., `sudo tailscale up`, `sudo tailscale status`). |

## Cost Estimate

For the free tier (12 months):
- **t3.micro EC2**: Free (750 hours/month).
- **Elastic IP**: Free if in use; $0.005/hour if not associated.
- **Data transfer**: Free for egress to the internet; minimal ingress from Tailscale.

After free tier, expect ~$10–$20/month for a t3.micro instance + Elastic IP in most regions.

## License

This configuration is provided as-is for lawful personal use. Ensure compliance with your Tailscale license and AWS terms of service.

---

For more information:
- [Tailscale Documentation](https://tailscale.com/docs/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Systems Manager Session Manager](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager.html)
