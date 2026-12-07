env      = "dev"
vpc_cidr = "172.30.0.0/16"
public_subnets = {
  a = { cidr = "172.30.1.0/24", az = "us-east-1a" }
  b = { cidr = "172.30.2.0/24", az = "us-east-1b" }
}
private_subnets = {
  a = { cidr = "172.30.11.0/24", az = "us-east-1a" }
  b = { cidr = "172.30.12.0/24", az = "us-east-1b" }
}
single_nat_gateway = true
