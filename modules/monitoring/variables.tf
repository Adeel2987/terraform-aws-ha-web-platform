variable "name" {
  description = "Name prefix for all resources."
  type        = string
}

variable "alb_arn_suffix" {
  description = "ARN suffix of the load balancer."
  type        = string
}

variable "target_group_arn_suffix" {
  description = "ARN suffix of the target group."
  type        = string
}

variable "asg_name" {
  description = "Name of the Auto Scaling group."
  type        = string
}

variable "alarm_email" {
  description = "Email address subscribed to alerts. Leave null to skip (confirm the subscription email after apply)."
  type        = string
  default     = null
}

variable "target_5xx_threshold" {
  description = "Number of target 5xx responses in 5 minutes that raises an alarm."
  type        = number
  default     = 10
}

variable "latency_p95_seconds" {
  description = "p95 response time (seconds) that raises an alarm."
  type        = number
  default     = 1
}

variable "cpu_alarm_percent" {
  description = "Average CPU percent that raises an alarm."
  type        = number
  default     = 80
}

variable "memory_alarm_percent" {
  description = "Average memory percent that raises an alarm."
  type        = number
  default     = 85
}
