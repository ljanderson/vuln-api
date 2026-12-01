# PLANTED FINDINGS (IaC / Checkov). This configuration is never applied.
# It exists so the iac-scan stage has realistic misconfigurations to block.

resource "aws_s3_bucket" "uploads" {
  bucket = "${var.project}-uploads"
}

# PLANTED: public access block fully disabled.
resource "aws_s3_bucket_public_access_block" "uploads" {
  bucket = aws_s3_bucket.uploads.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# PLANTED: bucket readable by anyone on the internet.
resource "aws_s3_bucket_acl" "uploads" {
  bucket = aws_s3_bucket.uploads.id
  acl    = "public-read"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

# PLANTED: SSH and Postgres open to the world.
resource "aws_security_group" "app" {
  name        = "${var.project}-app"
  description = "App server security group"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Postgres"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
