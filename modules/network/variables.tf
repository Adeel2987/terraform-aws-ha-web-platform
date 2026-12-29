variable "name" {
  description = "Name prefix for all resources, e.g. web-dev."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC. Must be a /16 so the /24 subnet maths works."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && endswith(var.vpc_cidr, "/16")
    error_message = "vpc_cidr must be a valid /16 CIDR, for example 10.20.0.0/16."
  }
}

variable "az_count" {
  description = "Number of availability zones to spread subnets across (2 or 3)."
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}

variable "single_nat_gateway" {
  description = "true = one shared NAT gateway (cheaper, for dev). false = one NAT gateway per AZ (for prod)."
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Retention for the VPC flow log group."
  type        = number
  default     = 30
}
