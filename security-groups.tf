# Security Group for External ALB
resource "aws_security_group" "external_alb" {
  name_prefix = "${var.project_name}-external-alb-"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-external-alb-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Security Group for Web Tier (React Frontend)
resource "aws_security_group" "web_tier" {
  name_prefix = "${var.project_name}-web-tier-"
  vpc_id      = aws_vpc.main.id

  # HTTP from External ALB
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.external_alb.id]
  }

  # HTTPS from External ALB
  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.external_alb.id]
  }

  # React development server (if needed)
  ingress {
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.external_alb.id]
  }

  # SSH access (conditional)
  dynamic "ingress" {
    for_each = var.key_pair_name != "" ? [1] : []
    content {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"] # Restrict this in production
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-web-tier-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Security Group for Internal ALB
resource "aws_security_group" "internal_alb" {
  name_prefix = "${var.project_name}-internal-alb-"
  vpc_id      = aws_vpc.main.id

  # HTTP from Web Tier
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.web_tier.id]
  }

  # Node.js API server
  ingress {
    from_port       = 5000
    to_port         = 5000
    protocol        = "tcp"
    security_groups = [aws_security_group.web_tier.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-internal-alb-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Security Group for App Tier (Node.js/Express API)
resource "aws_security_group" "app_tier" {
  name_prefix = "${var.project_name}-app-tier-"
  vpc_id      = aws_vpc.main.id

  # HTTP from Internal ALB
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.internal_alb.id]
  }

  # Node.js API server from Internal ALB
  ingress {
    from_port       = 5000
    to_port         = 5000
    protocol        = "tcp"
    security_groups = [aws_security_group.internal_alb.id]
  }

  # SSH access (conditional)
  dynamic "ingress" {
    for_each = var.key_pair_name != "" ? [1] : []
    content {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [var.vpc_cidr]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-app-tier-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Security Group for Database (Aurora MySQL)
resource "aws_security_group" "database" {
  name_prefix = "${var.project_name}-database-"
  vpc_id      = aws_vpc.main.id

  # MySQL/Aurora from App Tier
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app_tier.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-database-sg"
  }

  lifecycle {
    create_before_destroy = true
  }
}