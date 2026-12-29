variable "project" {
  description = "Short project name used in resource names."
  type        = string
  default     = "web"
}

variable "environment" {
  description = "Environment name: dev or prod."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "me-central-1"
}

variable "tags" {
  description = "Extra tags added to every resource."
  type        = map(string)
  default     = {}
}

variable "vpc_cidr" {
  description = "VPC CIDR (/16)."
  type        = string
  default     = "10.20.0.0/16"
}

variable "az_count" {
  description = "Number of availability zones (2 or 3)."
  type        = number
  default     = 2
}

variable "single_nat_gateway" {
  description = "One shared NAT gateway (dev) instead of one per AZ (prod)."
  type        = bool
  default     = true
}

variable "allowed_http_cidrs" {
  description = "CIDRs allowed to reach the load balancer."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "certificate_arn" {
  description = "Optional ACM certificate ARN to enable HTTPS."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type for the app tier."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum instances in the Auto Scaling group."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum instances in the Auto Scaling group."
  type        = number
  default     = 4
}

variable "desired_capacity" {
  description = "Initial instances in the Auto Scaling group."
  type        = number
  default     = 2
}

variable "cpu_target_percent" {
  description = "Average CPU the target tracking policy aims for."
  type        = number
  default     = 50
}

variable "enable_deletion_protection" {
  description = "Protect the load balancer from deletion (turn on in prod)."
  type        = bool
  default     = false
}

variable "alarm_email" {
  description = "Email for alarm notifications (optional)."
  type        = string
  default     = null
}

variable "log_retention_days" {
  description = "Retention for VPC flow logs and nginx logs."
  type        = number
  default     = 30
}
