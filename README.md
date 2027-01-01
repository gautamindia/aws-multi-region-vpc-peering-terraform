# AWS Multi-Region VPC Peering with Terraform

Provision AWS networking infrastructure in two AWS Regions and connect the VPCs through an inter-Region VPC peering connection using reusable Terraform modules.

## Overview

This project provisions two VPCs in separate AWS Regions:

- **Private VPC:** `us-east-1` with CIDR `10.1.0.0/16`
- **Public VPC:** `ap-south-1` with CIDR `10.0.0.0/16`

Each VPC contains a subnet and an EC2 instance. The public VPC has an Internet Gateway and a default route to the internet. The private VPC does not have an Internet Gateway or NAT Gateway. An inter-Region VPC peering connection provides private routing between the two VPC CIDR ranges.

The configuration uses separate aliased AWS providers and passes them into reusable Terraform modules.

## Architecture

```text
                         AWS
       ┌──────────────────────────────────────────┐
       │                                          │
       │  Region: us-east-1                       │
       │  Private VPC: 10.1.0.0/16                │
       │  ┌────────────────────────────────────┐  │
       │  │ Private subnet: 10.1.1.0/24       │  │
       │  │                                    │  │
       │  │ EC2 instance (no public IP)        │  │
       │  └─────────────────┬──────────────────┘  │
       │                    │                     │
       │                    │ VPC peering         │
       │                    │                     │
       │  Region: ap-south-1 │                     │
       │  Public VPC: 10.0.0.0/16                 │
       │  ┌─────────────────┴──────────────────┐  │
       │  │ Public subnet: 10.0.1.0/24         │  │
       │  │                                    │  │
       │  │ EC2 instance (public IP enabled)   │  │
       │  │                │                   │  │
       │  │         Internet Gateway           │  │
       │  └────────────────────────────────────┘  │
       │                                          │
       └──────────────────────────────────────────┘
```

The peering connection has routes configured in both VPC route tables:
- The private VPC routes `10.0.0.0/16` through the peering connection.
- The public VPC routes `10.1.0.0/16` through the peering connection.

The diagram is a logical overview; it is not a substitute for checking the deployed resource IDs and route tables.

## Technology Stack

- **Amazon Web Services (AWS):** Cloud infrastructure
- **Terraform:** Infrastructure as Code
- **HCL:** Terraform configuration language
- **AWS Provider:** AWS resource provisioning (version constraint `~> 6.0`)
- **Amazon VPC:** Isolated virtual networks
- **VPC Peering:** Private connectivity between VPCs in different Regions
- **Amazon EC2:** Compute instances
- **Internet Gateway:** Internet connectivity for the public VPC
- **Route Tables:** Routing between subnets, the internet gateway, and the peering connection
- **Security Groups:** Instance-level traffic controls
- **Git and GitHub:** Version control and project hosting

## Repository Structure

```text
.
├── modules/
│   ├── ec2/
│   ├── internet-gateway/
│   ├── route-table/
│   ├── security-group/
│   ├── subnet/
│   ├── vpc/
│   └── vpc-peering/
├── root.tf
├── providers.tf
├── variables.tf
├── terraform.tfvars
├── outputs.tf
└── README.md
```

Each module encapsulates a specific infrastructure component. The root configuration composes the modules and supplies the appropriate aliased AWS provider to resources in each Region.

## Configuration

The current example values in `terraform.tfvars` are:

| Setting | Private side | Public side |
|---|---|---|
| AWS Region | `us-east-1` | `ap-south-1` |
| VPC CIDR | `10.1.0.0/16` | `10.0.0.0/16` |
| Subnet CIDR | `10.1.1.0/24` | `10.0.1.0/24` |
| Availability Zone | `us-east-1a` | `ap-south-1a` |
| EC2 public IP | Disabled | Enabled |

The example also specifies AMI IDs, an EC2 instance type, EC2 key-pair names, and ingress CIDRs. AMI IDs are Region-specific; replace them with valid, current AMI IDs for your selected Regions before deployment. Ensure the named EC2 key pairs exist in their respective Regions.

## Prerequisites

1. An AWS account with permissions to create and manage the required VPC, EC2, peering, route table, subnet, internet gateway, and security group resources.
2. Terraform installed.
3. AWS CLI installed and configured, or another supported AWS credential source.
4. Valid EC2 key pairs in both Regions if you intend to connect to the instances using SSH.
5. Valid AMI IDs for each Region.

Verify your AWS identity:

```bash
aws sts get-caller-identity
```

Verify Terraform:

```bash
terraform version
```

Do not commit access keys, private keys, or other credentials to the repository.

## Deploy

Run these commands from the repository root.

### 1. Clone the repository

```bash
git clone https://github.com/gautamindia/vpc-peering-in-different-region.git
cd vpc-peering-in-different-region
```

### 2. Review the variables

Review `terraform.tfvars`. In particular, verify the AMI IDs, key-pair names, Regions, Availability Zones, and ingress CIDRs. Adjust values for your AWS account and requirements.

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Format and validate

```bash
terraform fmt -recursive
terraform validate
```

### 5. Review the execution plan

```bash
terraform plan
```

### 6. Apply the configuration

```bash
terraform apply
```

Review the proposed changes and confirm when prompted.

## Verify Connectivity

After deployment:

1. Retrieve the instance private IPs and the peering connection ID from Terraform outputs.
2. Confirm that the peering connection is active.
3. Confirm that both route tables contain the route to the other VPC CIDR through the peering connection.
4. Confirm that the Security Groups permit the traffic you intend to test.
5. Connect to the instances using an approved access path and test private-IP connectivity.

For example, from one instance, test the other instance's private IP:

```bash
ping <DESTINATION_INSTANCE_PRIVATE_IP>
```

ICMP must be allowed by the destination Security Group for ping to succeed. A failed ping alone does not prove that VPC peering is broken; also check routes, security rules, network ACLs, and host firewall settings.

## Security Considerations

The current example uses `0.0.0.0/0` for the SSH ingress CIDR and HTTP ingress CIDR. This is permissive and should not be used as-is for production.

Before deployment, restrict SSH ingress to a trusted public IP or approved management network. Restrict HTTP ingress to the sources that need it, and only expose services that are actually running. Consider using AWS Systems Manager Session Manager for instance administration where appropriate.

The private EC2 instance is configured without a public IP. The private VPC has no Internet Gateway or NAT Gateway in this configuration, so it does not have general outbound internet access.

VPC peering is non-transitive. It does not automatically provide connectivity to other VPCs or networks reachable from either peer.

## Clean Up

When the infrastructure is no longer needed, remove the resources created by this Terraform configuration:

```bash
terraform destroy
```

Review the destruction plan and confirm before proceeding. Check the AWS console afterwards to ensure that no billable resources remain.

## What This Project Demonstrates

- Provisioning AWS infrastructure across multiple Regions.
- Configuring aliased AWS provider instances in Terraform.
- Building reusable Terraform modules.
- Creating public and private subnet layouts.
- Establishing and accepting an inter-Region VPC peering connection.
- Configuring bidirectional routes between VPC CIDR ranges.
- Applying Security Group rules and validating private connectivity.
- Managing infrastructure through Terraform's plan, apply, and destroy lifecycle.

## Author

**Gautam Saini**

AWS Cloud & Junior DevOps Engineer

- GitHub: https://github.com/gautamindia
- LinkedIn: https://linkedin.com/in/gautam-saini-b01a00279
