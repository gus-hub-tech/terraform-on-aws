# Terraform AWS Infrastructure

A Terraform project that provisions AWS infrastructure including VPC, EC2 instances, and security groups in the Africa (Cape Town) region.

## Architecture

This project creates:
- **VPC** with DNS support and hostnames enabled
- **Public subnet** in availability zone `af-south-1a`
- **Internet Gateway** for public internet access
- **Security Group** allowing HTTP (80) and SSH (22) traffic
- **EC2 Instance** running Ubuntu 22.04 with Nginx

```
┌─────────────────────────────────────────────────────────────┐
│                    AWS Region: af-south-1                  │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐  │
│  │                VPC (10.0.0.0/16)                     │  │
│  │                                                       │  │
│  │  ┌─────────────────────────────────────────────────┐  │  │
│  │  │        Public Subnet (10.0.1.0/24)             │  │  │
│  │  │              af-south-1a                        │  │  │
│  │  │                                                 │  │  │
│  │  │  ┌─────────────────────────────────────────┐    │  │  │
│  │  │  │           EC2 Instance                  │    │  │  │
│  │  │  │         Ubuntu 22.04 LTS                │    │  │  │
│  │  │  │           + Nginx                       │    │  │  │
│  │  │  │        (Public IP)                      │    │  │  │
│  │  │  └─────────────────────────────────────────┘    │  │  │
│  │  │                     │                           │  │  │
│  │  └─────────────────────┼───────────────────────────┘  │  │
│  │                        │                              │  │
│  │  ┌─────────────────────┼───────────────────────────┐  │  │
│  │  │            Security Group                       │  │  │
│  │  │          ┌──────────┼──────────┐                │  │  │
│  │  │          │ Inbound Rules       │                │  │  │
│  │  │          │ • SSH (22)          │                │  │  │
│  │  │          │ • HTTP (80)         │                │  │  │
│  │  │          │ • Source: 0.0.0.0/0 │                │  │  │
│  │  │          └─────────────────────┘                │  │  │
│  │  └─────────────────────────────────────────────────┘  │  │
│  │                        │                              │  │
│  └────────────────────────┼──────────────────────────────┘  │
│                           │                                 │
│  ┌────────────────────────┼──────────────────────────────┐  │
│  │            Internet Gateway                           │  │
│  └────────────────────────┼──────────────────────────────┘  │
└───────────────────────────┼─────────────────────────────────┘
                            │
                    ┌───────┴───────┐
                    │   Internet    │
                    │  (0.0.0.0/0)  │
                    └───────────────┘
```

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [AWS CLI](https://aws.amazon.com/cli/) >= 2.0
- AWS Account with programmatic access
- SSH key pair for EC2 access

## Setup Instructions

### 1. Install Required Tools

**Check if Terraform is installed:**
```bash
terraform version
```

**Install Terraform:**
```bash
# Ubuntu/Debian
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform
```

**Check if AWS CLI is installed:**
```bash
aws --version
```

**Install AWS CLI:**
```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
```

### 2. Configure AWS Credentials

**Create IAM User:**
1. Log into AWS Console
2. Go to IAM → Users → Create User
3. Attach policies: `AmazonEC2FullAccess`, `AmazonVPCFullAccess`
4. Create access keys

**Configure AWS CLI:**
```bash
aws configure
# Enter:
# AWS Access Key ID: [your-access-key]
# AWS Secret Access Key: [your-secret-key]
# Default region name: af-south-1
# Default output format: json
```

**Verify configuration:**
```bash
aws sts get-caller-identity
```

### 3. Create SSH Key Pair

**Generate SSH key:**
```bash
ssh-keygen -t rsa -b 2048 -f ~/.ssh/my-key-pair
```

**Import to AWS:**
```bash
aws ec2 import-key-pair --key-name "my-key-pair" --public-key-material fileb://~/.ssh/my-key-pair.pub --region af-south-1
```

**Set permissions:**
```bash
chmod 400 ~/.ssh/my-key-pair
cp ~/.ssh/my-key-pair.pub ~/.ssh/yes.pub
cp ~/.ssh/my-key-pair ~/.ssh/my-key-pair.pem
```

## Deployment

1. **Navigate to project directory:**
   ```bash
   cd /home/gus/Projects/terraformonaws
   ```

2. **Initialize Terraform:**
   ```bash
   terraform init
   ```

3. **Validate configuration:**
   ```bash
   terraform validate
   ```

4. **Plan deployment:**
   ```bash
   terraform plan
   ```

5. **Apply configuration:**
   ```bash
   terraform apply
   ```

6. **Get instance IP:**
   ```bash
   terraform output instance_ip
   ```

7. **Connect to instance:**
   ```bash
   ssh -i ~/.ssh/my-key-pair.pem ubuntu@<instance_public_ip>
   ```

8. **Test web server:**
   ```bash
   curl http://<instance_public_ip>
   ```

## Configuration

### Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `aws_region` | `af-south-1` | AWS region for deployment |
| `vpc_cidr` | `[10.0.0.0/16]` | CIDR block for VPC |
| `public_subnet_cidrs` | `[10.0.1/24]` | CIDR blocks for public subnets |
| `instance_type` | `t3.micro` | EC2 instance type |
| `tags` | `{}` | Additional tags for resources |

### Outputs

- `vpc_id` - The VPC ID
- `subnet_ids` - List of subnet IDs
- `security_group_id` - Security group ID
- `instance_ip` - Public IP addresses of EC2 instances

## File Structure

```
├── main.tf           # EC2 instance configuration
├── provider.tf       # AWS provider configuration
├── variables.tf      # Variable definitions and AMI data source
├── network.tf        # VPC, subnets, and routing
├── security.tf       # Security group rules
└── output.tf         # Output values
```

## Security Notes

- SSH access is currently open to `0.0.0.0/0` - consider restricting to specific IP ranges
- Ensure your private key file has proper permissions: `chmod 400 ~/.ssh/my-key-pair.pem`

## Cleanup

To destroy the infrastructure:
```bash
terraform destroy
```

https://github.com/user-attachments/assets/72499644-3c5a-4fa0-b749-896060ee439c

https://github.com/user-attachments/assets/656766a9-a104-4bb2-aaef-704ddaa89b33

https://github.com/user-attachments/assets/a2af024a-ab39-4f8c-88af-69bafa05747c

https://github.com/user-attachments/assets/60d8e90a-69ed-4ed8-a903-10313d7159ee






