# AWS EKS with Private Application Deployment

![EKS Application Title](images/title.jpeg)

## Architecture Overview

### AWS Resources Created via Terraform

#### Networking Layer:
- **VPC**:
  - CIDR Block: 10.0.0.0/16
  - Region: us-west-2
  - DNS hostnames enabled
  - DNS support enabled

- **Subnets**:
  - 3 Public Subnets (10.0.101.0/24, 10.0.102.0/24, 10.0.103.0/24)
  - 3 Private Subnets (10.0.1.0/24, 10.0.2.0/24, 10.0.3.0/24)
  - Spread across us-west-2a, us-west-2b, us-west-2c

- **Gateways**:
  - Internet Gateway for public subnets
  - NAT Gateway in public subnet for private subnet connectivity
  - Elastic IP for NAT Gateway

- **Routing**:
  - Public Route Tables (routes through Internet Gateway)
  - Private Route Tables (routes through NAT Gateway)

#### EKS Resources:
- **EKS Cluster**:
  - Version: 1.29
  - Private API endpoint enabled
  - KMS encryption enabled

- **Node Groups**:
  - Instance Type: t3.medium
  - Auto-scaling group: 1-4 nodes
  - IAM roles and instance profiles
  - Security groups for node communication

#### Security Components:
- **IAM Roles**:
  - EKS Cluster Role
  - Node Group Role
  - Service Account Roles

- **Security Groups**:
  - Cluster Security Group
  - Node Security Group
  - Pod Security Group

#### Load Balancer:
- **Network Load Balancer**:
  - Internal-only access
  - Cross-zone load balancing enabled
  - Health checks configured

### 1. Terraform Infrastructure
- **Infrastructure as Code**:
  - Terraform version: >= 1.0.0
  - AWS Provider: ~> 5.0
  - State management: Local state
- **Resource Management**:
  - VPC and networking components
  - EKS cluster and node groups
  - IAM roles and policies
  - Security groups

### 2. VPC Setup
- **Region**: us-west-2
- **Network Configuration**:
  - Public subnets (for NAT Gateway)
  - Private subnets (for EKS nodes)
  - NAT Gateway for outbound internet access
  - Internet Gateway for public subnet access

### 2. EKS Cluster
- **Version**: 1.29
- **Worker Nodes**:
  - Instance Type: t3.medium
  - Count: 2 nodes
  - Location: Private subnets
  - Availability Zones: us-west-2a, us-west-2c
  - Auto-scaling enabled

### 3. Application Stack
- **Backend**:
  - Node.js with Express
  - Simple greeting web application
  - Containerized using Docker
  - Image repository: Private ECR (460644413995.dkr.ecr.us-west-2.amazonaws.com)

### 4. Kubernetes Deployment
- **High Availability**:
  - 2 replicas running
  - Pod anti-affinity (one pod per node)
- **Resource Management**:
  - CPU Limits: 250m-500m
  - Memory Limits: 64Mi-128Mi
- **Access**:
  - Internal Network Load Balancer (NLB)
  - Private access only (within VPC)
  - Port: 80 (external) -> 3000 (container)

## Security Features
- Private subnet deployment
- Internal-only load balancer
- IAM roles for service accounts
- Network isolation through VPC

## High Availability Features
- Multi-AZ deployment
- Pod distribution across nodes
- Load balancer health checks
- Auto-scaling capabilities

## Deployment
The application is deployed in a highly available configuration across two availability zones, ensuring redundancy and fault tolerance. All components run in private subnets with controlled access through an internal load balancer.

## Access
The application is accessible within the VPC through the internal load balancer at:
```
http://[internal-lb-dns]:80
```

## Resource Management
- Each pod is configured with resource requests and limits to ensure optimal performance and fair resource allocation
- Node capacity is monitored through Kubernetes metrics
- Auto-scaling based on demand

## Commands for Management

### Check Application Status
```bash
kubectl get pods -o wide        # Check pod status and distribution
kubectl get svc hello-krishna   # Get service details
kubectl get nodes -o wide       # Check node status
```

### Port Forwarding for Local Testing
```bash
kubectl port-forward service/hello-krishna 8080:80
```
Then access: http://localhost:8080

## Terraform Commands

### Initial Setup
```bash
# Initialize Terraform
terraform init

# Plan the infrastructure
terraform plan

# Apply the configuration
terraform apply
```

### Infrastructure Management
```bash
# Update infrastructure
terraform plan -out=tfplan    # Create execution plan
terraform apply tfplan        # Apply changes

# Destroy infrastructure (if needed)
terraform destroy
```

### Variables
Key variables in `variables.tf`:
- `aws_region`: Region for deployment (default: us-west-2)
- `vpc_cidr`: VPC CIDR range (default: 10.0.0.0/16)
- `cluster_name`: EKS cluster name
- `node_instance_types`: Worker node instance types
- `desired_nodes`: Desired number of worker nodes

## Project Structure
```
.
├── app/                    # Application directory
│   ├── Dockerfile         # Container configuration
│   ├── package.json       # Node.js dependencies
│   └── server.js          # Application code
├── k8s/                   # Kubernetes configurations
│   ├── deployment.yaml    # Pod deployment config
│   └── service.yaml       # Service configuration
└── terraform/             # Infrastructure as Code
    ├── main.tf           # Main Terraform configuration
    ├── variables.tf      # Variable definitions
    ├── outputs.tf        # Output definitions
    ├── versions.tf       # Provider and version constraints
    └── modules/          # Terraform modules
        ├── vpc/         # VPC module configuration
        └── eks/         # EKS module configuration
```
