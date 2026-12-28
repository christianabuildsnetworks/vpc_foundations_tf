# vpc_foundations_tf

This Terraform repository provisions the foundational AWS networking for a project in an Amazon Virtual Private Cloud (VPC). It creates a VPC with DNS support, public and private subnets spread across two availability zones, an internet gateway, route tables, a NAT gateway, and a security group for AWS CloudShell connectivity.

The configuration uses the `10.0.0.0/16` CIDR range by default. Public subnets route internet traffic through the internet gateway, while private subnets route outbound traffic through a NAT gateway. AWS availability zones and subnet CIDRs are selected automatically from the configured region and VPC CIDR.

## Resources created

- One VPC
- Two public subnets
- Two private subnets
- One internet gateway
- One NAT gateway and Elastic IP
- Public and private route tables with their subnet associations
- A CloudShell security group

## Requirements

- Terraform `>= 1.9.0`
- AWS provider `~> 6.23.0`
- AWS credentials with permission to create the resources above

## Usage

```bash
terraform init
terraform plan
terraform apply
```

## Customization

The following variables can be changed in `variables.tf` or passed with `-var`:

| Variable | Description | Default |
|---|---|---|
| `aws_region` | AWS region for deployment | `eu-west-2` |
| `project_name` | Prefix used in resource names and tags | `christiana-builds-networks` |
| `vpc_cidr` | CIDR range for the VPC | `10.0.0.0/16` |

After deployment, Terraform exposes the VPC resource ID through the `vpc_arn` output.