resource "aws_subnet" "public" {
  for_each = {
    a = "10.20.1.0/24"
    b = "10.20.2.0/24"
  }

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = "ap-southeast-2${each.key}"
  map_public_ip_on_launch = false

  tags = {
    Name = "platformops-public-${each.key}"
    Tier = "Public"
  }
}

resource "aws_subnet" "private" {
  for_each = {
    a = "10.20.11.0/24"
    b = "10.20.12.0/24"
  }

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = "ap-southeast-2${each.key}"
  map_public_ip_on_launch = false

  tags = {
    Name = "platformops-private-${each.key}"
    Tier = "Private"
  }
}
