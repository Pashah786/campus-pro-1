provider "aws" {
  region = var.aws_region
}
resource "aws_vpc" "vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags = {
    name = "campus-pro"
  }
}
resource "aws_internet_gateway" "name" {
  vpc_id = aws_vpc.vpc.id
  tags = {
    Name = "campus-getway"
  }
}
resource "aws_subnet" "public_1" {
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  vpc_id                  = aws_vpc.vpc.id
  tags = {
    Name = "public-subnet-1"
  }
}
resource "aws_subnet" "public_2" {
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true
  vpc_id                  = aws_vpc.vpc.id
  tags = {
    Name = "public-subnet-2"
  }
}
resource "aws_route_table" "route_t" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.name.id
  }
  tags = {
    Name = "public-rut-tab"
  }
}
resource "aws_route_table_association" "sub1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.route_t.id
}
resource "aws_route_table_association" "sub2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.route_t.id
}
resource "aws_security_group" "sg" {
  vpc_id = aws_vpc.vpc.id
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
# data "aws_ami" "ami" {
#     most_recent = true
#     owners = [ "ami-0b6d9d3d33ba97d99" ]
#     filter {
#       name = "name"
#       values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-20260604-*"]
#     }
# }
resource "aws_instance" "insta" {
  ami                  = "ami-0b6d9d3d33ba97d99"
  instance_type        = "t3.micro"
  iam_instance_profile = aws_iam_instance_profile.campus_profile.name
  tags = {
    Name = "campus"
  }
  subnet_id                   = aws_subnet.public_1.id
  vpc_security_group_ids      = [aws_security_group.sg.id]
  associate_public_ip_address = true
  user_data                   = <<-EOF
#!bin/bash
apt-get update -y
apt-get install -y nginx
systemctl start nginx
sysmtemctlenable nginx
cat<<'EOF_PAGE'> /var/www/html/index.html
${file("${path.module}/camp-index.html")}
EOF_PAGE
systemctl restart nginx
EOF
}
resource "aws_s3_bucket" "buck" {
  bucket = "campus-edv-143"
}
resource "aws_s3_bucket_public_access_block" "block" {
  bucket                  = aws_s3_bucket.buck.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}