output "app_url" {
  description = "URL of the load balancer."
  value       = var.certificate_arn == null ? "http://${module.compute.alb_dns_name}" : "https://${module.compute.alb_dns_name}"
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.network.vpc_id
}

output "nat_public_ips" {
  description = "Outbound public IPs of the app tier."
  value       = module.network.nat_public_ips
}

output "asg_name" {
  description = "Auto Scaling group name (use with SSM Session Manager to reach instances)."
  value       = module.compute.asg_name
}

output "nginx_log_group" {
  description = "CloudWatch log group with nginx access and error logs."
  value       = module.compute.nginx_log_group
}

output "sns_topic_arn" {
  description = "Alert topic ARN."
  value       = module.monitoring.sns_topic_arn
}

output "dashboard_name" {
  description = "CloudWatch dashboard name."
  value       = module.monitoring.dashboard_name
}
