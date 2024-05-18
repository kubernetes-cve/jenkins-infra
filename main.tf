terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.51.0"
    }
  }

  required_version = ">= 1.2.0"
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "aws_profile" {
  type = string
}

variable "jenkins_subdomain" {
  type = string
}

variable "jenkins_infra_key_pair_name" {
  type = string
}

variable "jenkins_instance_eip_name" {
  type = string
}

variable "certbot-user-email" {
  type = string
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}

# Creating the VPC
resource "aws_vpc" "jenkins_infra_vpc" {
  cidr_block = "10.10.0.0/16"

  tags = {
    Name = "jenkins_infra_vpc"
  }
}

# Creating the public and private subnets
resource "aws_subnet" "public_subnet_A" {
  vpc_id                  = aws_vpc.jenkins_infra_vpc.id
  cidr_block              = "10.10.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "public_subnet_A"
  }
}

resource "aws_subnet" "private_subnet_A" {
  vpc_id     = aws_vpc.jenkins_infra_vpc.id
  cidr_block = "10.10.2.0/24"

  tags = {
    Name = "private_subnet_A"
  }
}

# Creating the internet gateway and route table
resource "aws_internet_gateway" "jenkins_infra_igw" {
  vpc_id = aws_vpc.jenkins_infra_vpc.id

  tags = {
    Name = "jenkins_infra_igw"
  }
}

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.jenkins_infra_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.jenkins_infra_igw.id
  }

  tags = {
    Name = "public_route_table"
  }
}

# Associating the route table with the public subnet
resource "aws_route_table_association" "public_subnet_A_association" {
  subnet_id      = aws_subnet.public_subnet_A.id
  route_table_id = aws_route_table.public_route_table.id
}

# Creating the security group
resource "aws_security_group" "jenkins_infra_sg" {
  vpc_id = aws_vpc.jenkins_infra_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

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

}


# Querying the elastic IP
data "aws_eip" "jenkins_infra_eip" {
  filter {
    name   = "tag:Name"
    values = [var.jenkins_instance_eip_name]
  }
}

# Querying the latest AMI for building the Jenkins instance
data "aws_ami" "jenkins_infra_ami" {
  most_recent = true
  owners      = ["self"]
}

# Creating the Jenkins instance
resource "aws_instance" "jenkins_infra_instance" {
  ami                    = data.aws_ami.jenkins_infra_ami.id
  instance_type          = "t2.small"
  key_name               = var.jenkins_infra_key_pair_name
  subnet_id              = aws_subnet.public_subnet_A.id
  vpc_security_group_ids = [aws_security_group.jenkins_infra_sg.id]

  root_block_device {
    volume_size = 30
  }

  # User data script containing commands to generate SSL certificate using certbot
  user_data = <<-EOF
              #!/bin/bash
              sudo certbot --nginx -d ${var.jenkins_subdomain} --non-interactive --agree-tos --email ${var.certbot-user-email}
              EOF

  tags = {
    Name = "jenkins_infra_instance"
  }
}

# Associating the elastic IP with the Jenkins instance
resource "aws_eip_association" "jenkins_infra_eip_association" {
  instance_id   = aws_instance.jenkins_infra_instance.id
  allocation_id = data.aws_eip.jenkins_infra_eip.id
}










