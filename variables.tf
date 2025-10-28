# General Configuration
variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "mern-todo-app"
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

# Network Configuration
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets (app tier)"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "database_subnet_cidrs" {
  description = "CIDR blocks for database subnets"
  type        = list(string)
  default     = ["10.0.5.0/24", "10.0.6.0/24"]
}

# EC2 Configuration
variable "web_instance_type" {
  description = "Instance type for web tier"
  type        = string
  default     = "t3.micro"
}

variable "app_instance_type" {
  description = "Instance type for app tier"
  type        = string
  default     = "t3.small"
}

variable "web_min_size" {
  description = "Minimum number of instances in web tier ASG"
  type        = number
  default     = 2
}

variable "web_max_size" {
  description = "Maximum number of instances in web tier ASG"
  type        = number
  default     = 6
}

variable "web_desired_capacity" {
  description = "Desired number of instances in web tier ASG"
  type        = number
  default     = 2
}

variable "app_min_size" {
  description = "Minimum number of instances in app tier ASG"
  type        = number
  default     = 2
}

variable "app_max_size" {
  description = "Maximum number of instances in app tier ASG"
  type        = number
  default     = 6
}

variable "app_desired_capacity" {
  description = "Desired number of instances in app tier ASG"
  type        = number
  default     = 2
}

# Database Configuration
variable "db_engine_version" {
  description = "Aurora MySQL engine version"
  type        = string
  default     = "8.0.mysql_aurora.3.04.0"
}

variable "db_instance_class" {
  description = "Database instance class"
  type        = string
  default     = "db.r6g.large"
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "todoapp"
}

variable "db_username" {
  description = "Database master username"
  type        = string
  default     = "admin"
}

# Domain Configuration
variable "domain_name" {
  description = "Domain name for the application (optional)"
  type        = string
  default     = ""
}

variable "create_route53_zone" {
  description = "Whether to create a new Route 53 hosted zone"
  type        = bool
  default     = false
}

# Key Pair
variable "key_pair_name" {
  description = "EC2 Key Pair name for SSH access"
  type        = string
  default     = ""
}