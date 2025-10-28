# MERN Stack Todo App Infrastructure

This Terraform configuration deploys a highly available, scalable MERN (MongoDB/MySQL, Express, React, Node.js) stack todo application on AWS, following the architecture shown in the provided diagram.

## Architecture Overview

The infrastructure includes:

- **Multi-AZ VPC** with public, private, and database subnets across 2 availability zones
- **External Application Load Balancer** for internet-facing traffic
- **Web Tier** with Auto Scaling Group running React frontend on EC2 instances
- **Internal Application Load Balancer** for internal communication
- **App Tier** with Auto Scaling Group running Node.js/Express API on EC2 instances
- **Database Tier** with Aurora MySQL cluster and read replica
- **Route 53** and **ACM** for domain and SSL certificate management
- **Security Groups** with proper tier-based access controls
- **NAT Gateways** for secure outbound internet access from private subnets

## Prerequisites

1. **AWS CLI** configured with appropriate credentials
2. **Terraform** installed (version >= 1.0)
3. **Domain name** (optional, for SSL/HTTPS setup)
4. **EC2 Key Pair** (optional, for SSH access to instances)

## Quick Start

1. **Clone and navigate to the project**:
   ```bash
   # Your Terraform files are ready in the current directory
   ```

2. **Configure variables**:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your specific values
   ```

3. **Initialize Terraform**:
   ```bash
   terraform init
   ```

4. **Plan the deployment**:
   ```bash
   terraform plan
   ```

5. **Deploy the infrastructure**:
   ```bash
   terraform apply
   ```

6. **Access your application**:
   - After deployment, check the outputs for the application URL
   - If using a domain: `https://yourdomain.com`
   - If no domain: `http://[load-balancer-dns-name]`

## Configuration Options

### Domain and SSL Setup

To enable HTTPS with a custom domain:

1. **Option A: Create new Route 53 hosted zone**:
   ```hcl
   domain_name         = "yourdomain.com"
   create_route53_zone = true
   ```

2. **Option B: Use existing hosted zone**:
   ```hcl
   domain_name         = "yourdomain.com"
   create_route53_zone = false
   ```

### SSH Access

To enable SSH access to instances:

1. **Create an EC2 key pair**:
   ```bash
   aws ec2 create-key-pair --key-name mern-todo-key --query 'KeyMaterial' --output text > mern-todo-key.pem
   chmod 400 mern-todo-key.pem
   ```

2. **Set the key pair name**:
   ```hcl
   key_pair_name = "mern-todo-key"
   ```

### Environment-Specific Configurations

- **Development**: Use smaller instance types (`t3.micro`, `db.t3.medium`)
- **Production**: Use larger instances and enable additional security features

## File Structure

```
├── versions.tf              # Terraform and provider version constraints
├── variables.tf             # Input variables
├── vpc.tf                   # VPC, subnets, gateways, and routing
├── security-groups.tf       # Security groups for all tiers
├── load-balancers.tf        # Application load balancers and target groups
├── auto-scaling.tf          # Auto scaling groups and CloudWatch alarms
├── iam.tf                   # IAM roles and policies
├── database.tf              # Aurora MySQL cluster and related resources
├── route53-acm.tf           # Route 53 and ACM certificate configuration
├── outputs.tf               # Output values
├── terraform.tfvars.example # Example variable values
├── user-data/               # Instance initialization scripts
│   ├── web-tier.sh          # React frontend setup
│   └── app-tier.sh          # Node.js API setup
└── README.md                # This file
```

## Security Features

- **VPC with private subnets** for app and database tiers
- **Security groups** with minimal required access
- **Database encryption** at rest using KMS
- **Secrets Manager** for database credentials
- **SSL/TLS certificates** via ACM
- **IAM roles** with least privilege access

## Monitoring and Scaling

- **Auto Scaling** based on CPU utilization
- **CloudWatch alarms** for scaling triggers
- **Application Load Balancer health checks**
- **RDS Enhanced Monitoring** enabled
- **Performance Insights** for database monitoring

## Customization

### Scaling Configuration

Adjust auto scaling parameters in `terraform.tfvars`:

```hcl
web_min_size         = 2
web_max_size         = 10
web_desired_capacity = 3

app_min_size         = 2
app_max_size         = 10
app_desired_capacity = 3
```

### Instance Types

Choose appropriate instance types for your workload:

```hcl
web_instance_type = "t3.medium"  # For higher traffic
app_instance_type = "c5.large"   # For CPU-intensive workloads
db_instance_class = "db.r6g.xlarge"  # For larger databases
```

## Application Deployment

The user data scripts provide a foundation for:

1. **Web Tier**: Nginx serving a React application placeholder
2. **App Tier**: Node.js/Express API with database connectivity

To deploy your actual MERN application:

1. **Modify the user data scripts** to clone and build your application
2. **Update the API endpoints** in the web tier configuration
3. **Configure environment variables** for your application

## Outputs

After deployment, Terraform provides important information:

- `application_url`: Main application URL
- `external_alb_dns_name`: Load balancer DNS name
- `database_endpoint`: Aurora cluster endpoint (sensitive)
- `database_secret_arn`: Database credentials secret ARN

## Cleanup

To destroy the infrastructure:

```bash
terraform destroy
```

**Note**: Ensure you backup any important data before destroying the infrastructure.

## Cost Optimization

- Use `db.t3.medium` for development environments
- Consider Reserved Instances for production workloads
- Monitor CloudWatch costs and set up billing alerts
- Use smaller instance types during low-traffic periods

## Troubleshooting

### Common Issues

1. **Domain validation timeout**: Ensure your domain's nameservers point to Route 53
2. **Health check failures**: Check security group rules and application logs
3. **Database connection issues**: Verify security groups and credentials

### Accessing Logs

- **Application logs**: SSH to instances or use CloudWatch Logs
- **Load balancer logs**: Enable ALB access logging
- **Database logs**: Check RDS logs in AWS console

## Contributing

When modifying this infrastructure:

1. Test changes in a development environment first
2. Follow Terraform best practices
3. Update documentation for any new features
4. Use proper resource tagging

## Support

For issues related to:
- **Infrastructure**: Check AWS CloudTrail and CloudWatch
- **Application**: Review application logs and health check endpoints
- **Database**: Use RDS Performance Insights and CloudWatch metrics