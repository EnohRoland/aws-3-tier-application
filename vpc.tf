resource "aws_vpc" "goshen_ignite" {
  cidr_block           = "172.16.0.0/16" # Adjust CIDR block as needed
  enable_dns_support   = true
  enable_dns_hostnames = true
  instance_tenancy     = "default"

  tags = {
    Name = "goshen_ignite-tf"
  }
}
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.goshen_ignite.id

  tags = {
    Name = "goshen_ignite-igw"
  }
}
