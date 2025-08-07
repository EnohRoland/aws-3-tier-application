# --- Subnets ---

# Public Web Subnets
resource "aws_subnet" "public_web_az1" {
  vpc_id                  = aws_vpc.goshen_ignite.id
  cidr_block              = "172.16.0.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "Public-Web-Subnet-1A"
  }
}

resource "aws_subnet" "public_web_az2" {
  vpc_id                  = aws_vpc.goshen_ignite.id
  cidr_block              = "172.16.1.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "Public-Web-Subnet-us-east-1B"
  }
}

# Private App Subnets
resource "aws_subnet" "private_app_az1" {
  vpc_id            = aws_vpc.goshen_ignite.id
  cidr_block        = "172.16.2.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "Private-App-Subnet-1A"
  }
}

resource "aws_subnet" "private_app_az2" {
  vpc_id            = aws_vpc.goshen_ignite.id
  cidr_block        = "172.16.3.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "Private-App-Subnet-1B"
  }
}

# Private DB Subnets
resource "aws_subnet" "private_db_az1" {
  vpc_id            = aws_vpc.goshen_ignite.id
  cidr_block        = "172.16.4.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "Private-DB-Subnet-1A"
  }
}

resource "aws_subnet" "private_db_az2" {
  vpc_id            = aws_vpc.goshen_ignite.id
  cidr_block        = "172.16.5.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "Private-DB-Subnet-1B"
  }
}

# Elastic IP for NAT Gateway in AZ1
resource "aws_eip" "nat_eip_az1" {
  domain = "vpc"

  tags = {
    Name = "NAT-EIP-us-east-1a"
  }
}

# NAT Gateway in AZ1 (Public Subnet)
resource "aws_nat_gateway" "nat_gw_az1" {
  allocation_id = aws_eip.nat_eip_az1.id
  subnet_id     = aws_subnet.public_web_az1.id

  tags = {
    Name = "NAT-Gateway-us-east-1a"
  }

  depends_on = [aws_internet_gateway.igw]
}

# Elastic IP for NAT Gateway in AZ2
resource "aws_eip" "nat_eip_az2" {
  domain = "vpc"

  tags = {
    Name = "NAT-EIP-us-east-1b"
  }
}

# NAT Gateway in AZ2 (Public Subnet)
resource "aws_nat_gateway" "nat_gw_az2" {
  allocation_id = aws_eip.nat_eip_az2.id
  subnet_id     = aws_subnet.public_web_az2.id

  tags = {
    Name = "NAT-Gateway-us-east-1b"
  }

  depends_on = [aws_internet_gateway.igw]
}
