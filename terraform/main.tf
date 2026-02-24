terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Network
resource "aws_vpc" "hashicorp_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "hashicorp-stack-vpc"
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_subnet" "hashicorp_subnet" {
  count                   = 3
  vpc_id                  = aws_vpc.hashicorp_vpc.id
  cidr_block              = cidrsubnet(aws_vpc.hashicorp_vpc.cidr_block, 8, count.index)
  map_public_ip_on_launch = true
  availability_zone       = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "hashicorp-stack-subnet-${count.index + 1}"
  }
}

resource "aws_internet_gateway" "hashicorp_igw" {
  vpc_id = aws_vpc.hashicorp_vpc.id

  tags = {
    Name = "hashicorp-stack-igw"
  }
}

resource "aws_route_table" "hashicorp_rt" {
  vpc_id = aws_vpc.hashicorp_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.hashicorp_igw.id
  }

  tags = {
    Name = "hashicorp-stack-rt"
  }
}

resource "aws_route_table_association" "hashicorp_rta" {
  count          = 3
  subnet_id      = aws_subnet.hashicorp_subnet[count.index].id
  route_table_id = aws_route_table.hashicorp_rt.id
}

resource "aws_security_group" "hashicorp_sg" {
  name        = "hashicorp-stack-sg"
  description = "Allow inbound traffic for Consul, Nomad, Vault, and SSH"
  vpc_id      = aws_vpc.hashicorp_vpc.id

  # SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Consul UI
  ingress {
    from_port   = 8500
    to_port     = 8500
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Nomad UI
  ingress {
    from_port   = 4646
    to_port     = 4646
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Vault UI
  ingress {
    from_port   = 8200
    to_port     = 8200
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all internal communication between nodes
  ingress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    self      = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "hashicorp-stack-sg"
  }
}

# AMI (Ubuntu 22.04 LTS)
data "aws_ami" "ubuntu" {
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  owners = ["099720109477"] # Canonical
}

# Control Plane Instances
resource "aws_instance" "consul_server" {
  count                  = 3
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.hashicorp_subnet[count.index].id
  vpc_security_group_ids = [aws_security_group.hashicorp_sg.id]
  key_name               = var.key_name

  tags = {
    Name = "consul-server-${count.index + 1}"
    Role = "consul"
  }
}

resource "aws_instance" "nomad_server" {
  count                  = 3
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.hashicorp_subnet[count.index].id
  vpc_security_group_ids = [aws_security_group.hashicorp_sg.id]
  key_name               = var.key_name

  tags = {
    Name = "nomad-server-${count.index + 1}"
    Role = "nomad"
  }
}

resource "aws_instance" "vault_server" {
  count                  = 3
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.hashicorp_subnet[count.index].id
  vpc_security_group_ids = [aws_security_group.hashicorp_sg.id]
  key_name               = var.key_name

  tags = {
    Name = "vault-server-${count.index + 1}"
    Role = "vault"
  }
}

# Worker Nodes
resource "aws_instance" "worker" {
  count                  = 2
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.hashicorp_subnet[count.index % 3].id
  vpc_security_group_ids = [aws_security_group.hashicorp_sg.id]
  key_name               = var.key_name

  tags = {
    Name = "nomad-worker-${count.index + 1}"
    Role = "worker"
  }
}
