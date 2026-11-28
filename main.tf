
provider "aws" {
  region = var.aws_region
}

# Latest Ubuntu 22.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# VPC
resource "aws_vpc" "devops_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "DevOps-VPC"
  }
}

# Public subnet
resource "aws_subnet" "devops_subnet" {
  vpc_id                  = aws_vpc.devops_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "eu-north-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "DevOps-Public-Subnet"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "devops_igw" {
  vpc_id = aws_vpc.devops_vpc.id

  tags = {
    Name = "DevOps-Internet-Gateway"
  }
}

# Route table
resource "aws_route_table" "devops_route_table" {
  vpc_id = aws_vpc.devops_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.devops_igw.id
  }

  tags = {
    Name = "DevOps-Public-Route-Table"
  }
}

# Route table association
resource "aws_route_table_association" "devops_route_association" {
  subnet_id      = aws_subnet.devops_subnet.id
  route_table_id = aws_route_table.devops_route_table.id
}

# Management security group - NO INLINE INGRESS RULES
resource "aws_security_group" "manager_sg" {
  name        = "devops-manager-sg"
  description = "Security group for Puppet Server and Nagios"
  vpc_id      = aws_vpc.devops_vpc.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "DevOps-Manager-SG"
  }
}

# Web security group - NO INLINE INGRESS RULES
resource "aws_security_group" "web_sg" {
  name        = "devops-web-sg"
  description = "Security group for Puppet Agent and Apache"
  vpc_id      = aws_vpc.devops_vpc.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "DevOps-Web-SG"
  }
}

# Management server: SSH from administrator
resource "aws_vpc_security_group_ingress_rule" "manager_ssh" {
  security_group_id = aws_security_group.manager_sg.id
  description       = "SSH from administrator"
  cidr_ipv4         = var.admin_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

# Management server: Nagios dashboard
resource "aws_vpc_security_group_ingress_rule" "manager_http" {
  security_group_id = aws_security_group.manager_sg.id
  description       = "Nagios dashboard from administrator"
  cidr_ipv4         = var.admin_cidr
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

# Management server: Puppet traffic from web server
resource "aws_vpc_security_group_ingress_rule" "manager_puppet" {
  security_group_id            = aws_security_group.manager_sg.id
  description                  = "Puppet Agent communication"
  referenced_security_group_id = aws_security_group.web_sg.id
  from_port                    = 8140
  to_port                      = 8140
  ip_protocol                  = "tcp"
}

# Web server: SSH from administrator
resource "aws_vpc_security_group_ingress_rule" "web_ssh" {
  security_group_id = aws_security_group.web_sg.id
  description       = "SSH from administrator"
  cidr_ipv4         = var.admin_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

# Web server: HTTP from management server
resource "aws_vpc_security_group_ingress_rule" "web_http_manager" {
  security_group_id            = aws_security_group.web_sg.id
  description                  = "HTTP from management server"
  referenced_security_group_id = aws_security_group.manager_sg.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

# Web server: HTTP testing from administrator
resource "aws_vpc_security_group_ingress_rule" "web_http_admin" {
  security_group_id = aws_security_group.web_sg.id
  description       = "HTTP testing from administrator"
  cidr_ipv4         = var.admin_cidr
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

# Management EC2 instance
resource "aws_instance" "manager" {
  ami                         = "ami-0848826c0bc5f2e6c"
  instance_type               = var.manager_instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.devops_subnet.id
  vpc_security_group_ids      = [aws_security_group.manager_sg.id]
  associate_public_ip_address = true

  root_block_device {
    volume_size = 12
    volume_type = "gp3"
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "DevOps-Management-Server"
    Role = "Puppet-Server-Nagios"
  }
}

# Web EC2 instance
resource "aws_instance" "web" {
  ami                         = "ami-0848826c0bc5f2e6c"
  instance_type               = var.web_instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.devops_subnet.id
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  associate_public_ip_address = true

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "DevOps-Web-Server"
    Role = "Puppet-Agent-Apache"
  }
}

