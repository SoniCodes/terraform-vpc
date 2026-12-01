resource "aws_vpc" "this" { //creates vpc in aws, passes in address range defined in tfvar. 
  cidr_block = var.vpc_cidr

  tags = {
    Name = "${var.env}-vpc"
  }
}

resource "aws_subnet" "public" { //for each entry in the map make one copy of public aws_subnet.
  for_each = var.public_subnets

  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true
  vpc_id                  = aws_vpc.this.id

  tags = {
    Name = "${var.env}-public-${each.key}"
  }

}

resource "aws_subnet" "private" { //for each entry in the map make one copy of private aws_subnet.
  for_each = var.private_subnets

  cidr_block        = each.value.cidr
  availability_zone = each.value.az
  vpc_id            = aws_vpc.this.id

  tags = {
    Name = "${var.env}-private-${each.key}"
  }
}

resource "aws_internet_gateway" "gw" { //gateway lets the private subnets and nat gateway have access to the internet.
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${var.env}-igw"
  }
}

resource "aws_route_table" "public" { //traffic going to 0.0.0.0 gets sent to the gateway target. 
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "${var.env}-public-rt"

  }
}

resource "aws_route_table" "private" { //traffic going to (anywhere) gets sent to the nat gateway.
    for_each = aws_subnet.private //gives private subnets a way to reach the internet. 

    vpc_id = aws_vpc.this.id

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.public-nat-gw[each.key].id
    }

    tags = {
        Name = "${var.env}-private-rt-${each.key}"
    }
}

resource "aws_route_table_association" "public" { //connects public subnets to the public route table.
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" { //connects private subnets to the private route table.
    for_each = aws_route_table.private

    subnet_id = aws_subnet.private[each.key].id
    route_table_id = aws_route_table.private[each.key].id
}

resource "aws_eip" "elastic_ip" { //elastic ips(public ip) that are assigned to the NAT gateway. 
    for_each = aws_subnet.public //on the way out NAT replaces priv server address with this public address
    domain = "vpc"              //each AZ has its own NAT gateway in its public subnet with an elastic IP

    tags = {
        Name = "${var.env}-${each.key}"
    }
}

resource "aws_nat_gateway" "public-nat-gw" { //NAT gw lets private subnets have access to the internet. EIP belongs to NAT.
    for_each = aws_subnet.public            //private subnets get access this way (private route table)

    allocation_id = aws_eip.elastic_ip[each.key].id
    subnet_id = each.value.id

    depends_on = [aws_internet_gateway.gw]

    tags = {
        Name = "${var.env}-nat-${each.key}"
    }
}


