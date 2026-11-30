resource "aws_vpc" "this" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = "${var.env}-vpc"
  }
}

resource "aws_subnet" "public" {
  for_each = var.public_subnets

  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true
  vpc_id                  = aws_vpc.this.id

  tags = {
    Name = "${var.env}-public-${each.key}"
  }

}

resource "aws_subnet" "private" {
  for_each = var.private_subnets

  cidr_block        = each.value.cidr
  availability_zone = each.value.az
  vpc_id            = aws_vpc.this.id

  tags = {
    Name = "${var.env}-private-${each.key}"
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.env}-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "${var.env}-public-rt"

  }
}

resource "aws_route_table" "private" {
    for_each = aws_subnet.private

    vpc_id = aws_vpc.this.id

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.public-nat-gw[each.key].id
    }

    tags = {
        Name = "${var.env}-private-rt-${each.key}"
    }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
    for_each = aws_route_table.private

    subnet_id = aws_subnet.private[each.key].id
    route_table_id = aws_route_table.private[each.key].id
}

resource "aws_eip" "elastic_ip" {
    for_each = aws_subnet.public
    domain = "vpc"

    tags = {
        Name = "${var.env}-${each.key}"
    }
}

resource "aws_nat_gateway" "public-nat-gw" {
    for_each = aws_subnet.public

    allocation_id = aws_eip.elastic_ip[each.key].id
    subnet_id = each.value.id

    depends_on = [aws_internet_gateway.gw]

    tags = {
        Name = "${var.env}-nat-${each.key}"
    }
}


