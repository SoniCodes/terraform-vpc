output "nat_public_ips" {
  description = "Public ips"
  value       = module.vpc.nat_public_ips
}
