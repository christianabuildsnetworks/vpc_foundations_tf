# 1. Creating virtual private cloud (VPC): A private, isolated network
resource "aws_vpc" "main_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "${var.project_name}-vpc"
  }
}


data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs             = slice(data.aws_availability_zones.available.names, 0, 2)
  public_subnets  = { for i, az in local.azs : az => cidrsubnet(var.vpc_cidr, 8, i) }
  private_subnets = { for i, az in local.azs : az => cidrsubnet(var.vpc_cidr, 8, i + 10) }
# the map for public subnets looks like this 
# {
#   "eu-west-2a" = "10.0.0.0/24"
#   "eu-west-2b" = "10.0.1.0/24"
# }
}


#2. creating public subnets
resource "aws_subnet" "public_subnets" {
  for_each          = local.public_subnets
  vpc_id            = aws_vpc.main_vpc.id
  availability_zone = each.key
  cidr_block        = each.value

  tags = {
    Name = "public-subnet-${each.key}"
    # Name must use capital N
  }
}

#3. creating private subnets
resource "aws_subnet" "private_subnets" {
  for_each          = local.private_subnets
  vpc_id            = aws_vpc.main_vpc.id
  availability_zone = each.key
  cidr_block        = each.value

  tags = {
    Name = "private-subnet-${each.key}"
  }
}

#4. creating an internet gateway
resource "aws_internet_gateway" "internet_gw" {
  vpc_id = aws_vpc.main_vpc.id

  tags = {
    Name = "${var.project_name}-internet-gateway"
  }
}

#5. creating nat gateway
resource "aws_eip" "nat_gw_ip" {
  domain = "vpc"

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.internet_gw]
}

resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_gw_ip.id
  subnet_id     = aws_subnet.public_subnets[local.azs[0]].id
  #subnets were created with for_each, so they're looked up by AZ name, not by number.

  tags = {
    Name = "${var.project_name}-nat-gw"
  }


  depends_on = [aws_internet_gateway.internet_gw]
}

#6. creating route table for the public subnets
resource "aws_route_table" "public_subnet_rt" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.internet_gw.id
    # a local VPC route is automatically added to every route table by default
  }

  tags = {
    Name = "public-subnet-rt"
  }
}

resource "aws_route_table_association" "public_rt_association" {
  for_each       = aws_subnet.public_subnets
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public_subnet_rt.id
}

#7. creating route table for the private subnets
resource "aws_route_table" "private_subnet_rt" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat_gw.id
    # a local VPC route is automatically added to every route table by default
  }

  tags = {
    Name = "private-subnet-rt"
  }
}

resource "aws_route_table_association" "private_rt_association" {
  for_each       = aws_subnet.private_subnets
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_subnet_rt.id
}

#8. creating security group for cloudshell connectivity
resource "aws_security_group" "cloudshell_sg" {
  name        = "cloudshell-sg"
  description = "communication with cloudshell"
  vpc_id      = aws_vpc.main_vpc.id

  tags = {
    Name = "cloudshell-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "inbound_rule_self" {
  security_group_id            = aws_security_group.cloudshell_sg.id
  referenced_security_group_id = aws_security_group.cloudshell_sg.id
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}

resource "aws_vpc_security_group_egress_rule" "allow_outbound_https" {
  security_group_id = aws_security_group.cloudshell_sg.id
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
}