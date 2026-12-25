# --- Network -----------------------------------------------------------------

resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = { Name = "${var.server_name}-vpc" }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = { Name = "${var.server_name}-gw" }
}

resource "aws_subnet" "main" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.0.0/24"
  map_public_ip_on_launch = true

  tags = { Name = "${var.server_name}-subnet" }
}

resource "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = { Name = "${var.server_name}-rt" }
}

resource "aws_route_table_association" "main" {
  subnet_id      = aws_subnet.main.id
  route_table_id = aws_route_table.main.id
}

# --- Firewall ----------------------------------------------------------------

resource "aws_security_group" "main" {
  name        = "${var.server_name}-sg"
  description = "${var.server_name} inbound rules"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "${var.server_name}-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "icmp" {
  security_group_id = aws_security_group.main.id
  description       = "ICMP"
  ip_protocol       = "icmp"
  from_port         = -1
  to_port           = -1
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "open" {
  for_each = var.open_ports

  security_group_id = aws_security_group.main.id
  description       = each.key
  ip_protocol       = each.value.protocol
  from_port         = tonumber(each.value.port)
  to_port           = tonumber(each.value.port)
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.main.id
  description       = "All outbound"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# --- Server ------------------------------------------------------------------

resource "aws_key_pair" "dominik" {
  key_name   = "dominik"
  public_key = var.ssh_public_key
}

data "aws_ami" "debian" {
  most_recent = true
  owners      = ["136693071363"] # Debian project

  filter {
    name   = "name"
    values = ["debian-13-amd64-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_instance" "main" {
  ami                    = data.aws_ami.debian.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.main.id
  key_name               = aws_key_pair.dominik.key_name
  vpc_security_group_ids = [aws_security_group.main.id]

  tags = { Name = var.server_name }

  lifecycle {
    ignore_changes = [ami]
  }
}

resource "aws_ec2_instance_state" "main" {
  instance_id = aws_instance.main.id
  state       = "running"
}

resource "aws_eip" "main" {
  domain   = "vpc"
  instance = aws_instance.main.id

  tags = { Name = "${var.server_name}-eip" }

  depends_on = [aws_internet_gateway.main]
}
