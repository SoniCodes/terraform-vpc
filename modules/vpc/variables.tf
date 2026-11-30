variable "env" {
  description = "Which environment does the subnet belong to"
  type        = string
}

variable "vpc_cidr" {
  description = "Each environment gets its own range of addresses"
  type        = string
}

variable "public_subnets" {
  description = "Add or remove public subnets per environment"
  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "private_subnets" {
  description = "Add or remove private subnets per environment"
  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "single_nat_gateway" {
  description = "Decide how many nat gateways needed"
  type        = bool
}
