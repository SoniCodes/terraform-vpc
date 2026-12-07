output "vpc_id" {
  description = "Name of the vpc id"
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet ids"
  value       = { for k, s in aws_subnet.public : k => s.id }
}

output "private_subnet_ids" {
  description = "Private subnet ids"
  value       = { for k, s in aws_subnet.private : k => s.id }
}

output "nat_public_ips" {
  description = "Public ips"
  value       = { for k, n in aws_nat_gateway.public-nat-gw : k => n.public_ip }
}
