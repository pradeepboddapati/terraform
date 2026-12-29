# Terraform AWS End-to-End Learning Project

This project teaches the Terraform workflow by deploying a small AWS web
application:

- A custom VPC with public subnet and internet gateway
- A security group that permits HTTP traffic
- An Ubuntu EC2 instance running Nginx
- A versioned, encrypted S3 bucket
- Reusable Terraform modules
- Variables, outputs, state, formatting, validation, and remote-backend examples

## Prerequisites

1. Install Terraform 1.6 or newer.
2. Install and configure the AWS CLI.
3. Create AWS credentials with permission to manage EC2, VPC, S3, and IAM data.
4. Use an AWS account and region where you are allowed to create resources.
5. Choose an AWS region and region-specific EC2 instance type.

Example AWS credential setup:

```bash
aws configure
aws sts get-caller-identity
```

## Project Structure

```text
.
├── main.tf                 # Connects all modules
├── variables.tf            # Input variables
├── outputs.tf              # Public connection details
├── providers.tf            # Terraform and AWS provider configuration
├── terraform.tfvars        # Example development values
└── modules/
    ├── network/            # VPC, subnet, gateway, and routing
    ├── compute/            # Security group and EC2 instance
    └── storage/            # S3 bucket
```

## Standard Terraform Workflow

### 1. Review configuration

```bash
terraform fmt -check -recursive
terraform init
terraform validate
```

### 2. Preview changes

```bash
terraform plan -out=tfplan
```

Review the plan carefully. No AWS resources are changed during `terraform plan`.

### 3. Apply changes

```bash
terraform apply tfplan
```

Wait for the EC2 instance to finish booting. Open the URL printed by the
`website_url` output. Nginx can take a minute or two to start.

### 4. Inspect state

```bash
terraform output
terraform state list
terraform state show module.compute.aws_instance.web
```

### 5. Make a change

Try changing `instance_type` or `environment` in `terraform.tfvars`, then run:

```bash
terraform plan
terraform apply
```

### 6. Destroy changes

```bash
terraform destroy
```

Always destroy resources you no longer need to avoid AWS charges.

## Variables

| Variable | Purpose | Default |
|---|---|---|
| `aws_region` | AWS region | `us-east-1` |
| `project_name` | Name prefix for resources | `terraform-learning` |
| `environment` | Environment label | `dev` |
| `vpc_cidr` | VPC IPv4 CIDR | `10.0.0.0/16` |
| `public_subnet_cidr` | Public subnet CIDR | `10.0.1.0/24` |
| `instance_type` | EC2 instance type | `t3.micro` |

Override values on the command line:

```bash
terraform apply -var='aws_region=us-west-2' -var='instance_type=t3.micro'
```

## Remote State (Optional)

Local state is suitable for this learning project. For a team, use a remote
S3 backend:

1. Create an S3 bucket and DynamoDB table using infrastructure that is
   initialized locally or via AWS Console/CLI.
2. Copy `backend.hcl.example` to `backend.hcl`.
3. Add a `backend "s3" {}` block to `providers.tf` or a separate `backend.tf`.
4. Run `terraform init -reconfigure -backend-config=backend.hcl`.
5. Confirm the migration prompt and verify state is no longer stored only locally.

The backend example is only a template. Backend values must not contain
secrets, and state should be encrypted and access-controlled.

For S3 state lock support, use a backend configuration such as:

```hcl
bucket       = "your-unique-state-bucket"
key          = "terraform-learning/dev/terraform.tfstate"
region       = "us-east-1"
encrypt      = true
use_lockfile = true
```

Terraform 1.10 and later can use S3-native state locking with `use_lockfile`.

## Learning Exercises

1. Add a private subnet and NAT gateway.
2. Add an Application Load Balancer across two public subnets.
3. Replace the EC2 user-data script with an AMI built by Packer.
4. Add an RDS database and store only non-sensitive configuration in variables.
5. Add AWS Secrets Manager or SSM Parameter Store for secrets.
6. Add CI validation for `fmt`, `validate`, and `plan`.
7. Split development and production into separate directories and workspaces.
8. Add policy checks and a cost-estimation step.

## Cost and Safety

The default configuration uses a small EC2 instance and an S3 bucket. AWS
usage is billable. Stop or destroy it when finished. Never commit AWS
credentials or Terraform state containing secrets.
