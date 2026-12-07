variable "env" {
  description = "Environment name, used in the Name tags (for example dev)."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the security groups are created in."
  type        = string
}

variable "bastion_subnet_id" {
  description = "ID of the public subnet the bastion is launched in."
  type        = string
}

variable "app_subnet_ids" {
  description = "Private subnet IDs keyed by AZ letter (a, b). One app server is launched in each."
  type        = map(string)
}

variable "instance_type" {
  description = "EC2 instance type for every server. Limited to small types so a typo can't launch a large or GPU instance."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t3.micro", "t3.small"], var.instance_type)
    error_message = "The instance_type must be t3.micro or t3.small."
  }
}

variable "my_ip_cidr" {
  description = "The one public IP allowed to SSH to the bastion, as a /32 CIDR. No default: pass it at plan time and never commit it."
  type        = string
  validation {
    condition     = endswith(var.my_ip_cidr, "/32") && can(cidrhost(var.my_ip_cidr, 0))
    error_message = "The my_ip_cidr must be one IPv4 address in CIDR form, like 203.0.113.7/32."
  }
}
