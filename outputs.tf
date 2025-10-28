# VPC Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

# Subnet Outputs
output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

output "database_subnet_ids" {
  description = "IDs of the database subnets"
  value       = aws_subnet.database[*].id
}

# Load Balancer Outputs
output "external_alb_dns_name" {
  description = "DNS name of the external load balancer"
  value       = aws_lb.external.dns_name
}

output "external_alb_zone_id" {
  description = "Zone ID of the external load balancer"
  value       = aws_lb.external.zone_id
}

output "internal_alb_dns_name" {
  description = "DNS name of the internal load balancer"
  value       = aws_lb.internal.dns_name
}

output "application_url" {
  description = "URL to access the application"
  value = var.domain_name != "" ? "https://${var.domain_name}" : "http://${aws_lb.external.dns_name}"
}

# Database Outputs
output "database_endpoint" {
  description = "Aurora cluster endpoint"
  value       = aws_rds_cluster.main.endpoint
  sensitive   = true
}

output "database_reader_endpoint" {
  description = "Aurora cluster reader endpoint"
  value       = aws_rds_cluster.main.reader_endpoint
  sensitive   = true
}

output "database_port" {
  description = "Database port"
  value       = aws_rds_cluster.main.port
}

output "database_name" {
  description = "Database name"
  value       = aws_rds_cluster.main.database_name
}

# Security Group Outputs
output "web_tier_security_group_id" {
  description = "ID of the web tier security group"
  value       = aws_security_group.web_tier.id
}

output "app_tier_security_group_id" {
  description = "ID of the app tier security group"
  value       = aws_security_group.app_tier.id
}

output "database_security_group_id" {
  description = "ID of the database security group"
  value       = aws_security_group.database.id
}

# Auto Scaling Group Outputs
output "web_tier_asg_name" {
  description = "Name of the web tier auto scaling group"
  value       = aws_autoscaling_group.web_tier.name
}

output "app_tier_asg_name" {
  description = "Name of the app tier auto scaling group"
  value       = aws_autoscaling_group.app_tier.name
}

# Route 53 and Certificate Outputs
output "hosted_zone_id" {
  description = "Route 53 hosted zone ID"
  value       = var.domain_name != "" ? local.hosted_zone_id : null
}

output "certificate_arn" {
  description = "ACM certificate ARN"
  value       = var.domain_name != "" ? aws_acm_certificate.main[0].arn : null
}

output "domain_name" {
  description = "Domain name for the application"
  value       = var.domain_name != "" ? var.domain_name : null
}

# Secrets Manager Output
output "database_secret_arn" {
  description = "ARN of the database password secret"
  value       = aws_secretsmanager_secret.db_password.arn
  sensitive   = true
}

# Availability Zones Output
output "availability_zones" {
  description = "Availability zones used"
  value       = var.availability_zones
}

# NAT Gateway IPs
output "nat_gateway_ips" {
  description = "Elastic IP addresses of the NAT gateways"
  value       = aws_eip.nat[*].public_ip
}