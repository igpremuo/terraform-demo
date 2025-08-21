output "alb_dns_name" {
  value       = aws_lb.app.dns_name
  description = "URL to reach the app"
}
