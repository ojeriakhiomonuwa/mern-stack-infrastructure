# IAM Role for App Tier instances
resource "aws_iam_role" "app_tier" {
  name = "${var.project_name}-app-tier-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for App Tier to access Secrets Manager and CloudWatch
resource "aws_iam_role_policy" "app_tier" {
  name = "${var.project_name}-app-tier-policy"
  role = aws_iam_role.app_tier.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = [
          aws_secretsmanager_secret.db_password.arn
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:*:*"
      }
    ]
  })
}

# IAM Instance Profile for App Tier
resource "aws_iam_instance_profile" "app_tier" {
  name = "${var.project_name}-app-tier-profile"
  role = aws_iam_role.app_tier.name
}