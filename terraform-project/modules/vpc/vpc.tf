############################################
# provider & versions
############################################
terraform {
  required_version = ">= 1.4.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-3" # Jakarta
}

############################################
# VPC
############################################
resource "aws_vpc" "kpk_vpc" {
  cidr_block           = "172.17.0.0/22"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "kpk-vpc"
  }
}

############################################
# Internet Gateway
############################################
resource "aws_internet_gateway" "kpk_igw" {
  vpc_id = aws_vpc.kpk_vpc.id
  tags = {
    Name = "kpk-igw"
  }
}

############################################
# Subnets
############################################
# Public A: 172.17.0.0/24  (ap-southeast-3a)
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.kpk_vpc.id
  cidr_block              = "172.17.0.0/24"
  availability_zone       = "ap-southeast-3a"
  map_public_ip_on_launch = true
  tags = {
    Name = "kpk-jkt-subnet-public-a"
    Tier = "public"
  }
}

# Public B: 172.17.1.0/24  (ap-southeast-3b)
resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.kpk_vpc.id
  cidr_block              = "172.17.1.0/24"
  availability_zone       = "ap-southeast-3b"
  map_public_ip_on_launch = true
  tags = {
    Name = "kpk-jkt-subnet-public-b"
    Tier = "public"
  }
}

# Private B: 172.17.2.0/24  (ap-southeast-3b)
resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.kpk_vpc.id
  cidr_block        = "172.17.2.0/24"
  availability_zone = "ap-southeast-3b"
  tags = {
    Name = "kpk-jkt-subnet-private-b"
    Tier = "private"
  }
}

# Private A: 172.17.3.0/24  (ap-southeast-3a)
resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.kpk_vpc.id
  cidr_block        = "172.17.3.0/24"
  availability_zone = "ap-southeast-3a"
  tags = {
    Name = "kpk-jkt-subnet-private-a"
    Tier = "private"
  }
}

############################################
# NAT Gateway (placed in Public A)
############################################
resource "aws_eip" "kpk_nat_eip" {
  domain = "vpc"
  tags = {
    Name = "kpk-nat-eip"
  }
}

resource "aws_nat_gateway" "kpk_nat_gw" {
  allocation_id = aws_eip.kpk_nat_eip.id
  subnet_id     = aws_subnet.public_a.id
  tags = {
    Name = "kpk-nat-gw"
  }

  depends_on = [aws_internet_gateway.kpk_igw]
}

############################################
# Route Tables
############################################
# Public RT: 0.0.0.0/0 -> IGW
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.kpk_vpc.id
  tags = {
    Name = "kpk-jkt-rt-public"
  }
}

resource "aws_route" "public_inet" {
  route_table_id         = aws_route_table.public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.kpk_igw.id
}

# Private RT: 0.0.0.0/0 -> NAT GW
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.kpk_vpc.id
  tags = {
    Name = "kpk-jkt-rt-private"
  }
}

resource "aws_route" "private_nat" {
  route_table_id         = aws_route_table.private_rt.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.kpk_nat_gw.id
}

############################################
# Route Table Associations
############################################
# Public subnets -> Public RT
resource "aws_route_table_association" "public_a_assoc" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_b_assoc" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public_rt.id
}

# Private subnets -> Private RT
resource "aws_route_table_association" "private_a_assoc" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "private_b_assoc" {
  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private_rt.id
}

############################################
# Useful Outputs
############################################
output "vpc_id" {
  value = aws_vpc.kpk_vpc.id
}

output "public_subnet_ids" {
  value = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

output "private_subnet_ids" {
  value = [aws_subnet.private_a.id, aws_subnet.private_b.id]
}

output "internet_gateway_id" {
  value = aws_internet_gateway.kpk_igw.id
}

output "nat_gateway_id" {
  value = aws_nat_gateway.kpk_nat_gw.id
}
