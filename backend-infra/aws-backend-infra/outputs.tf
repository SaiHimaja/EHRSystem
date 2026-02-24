output "ec2_private_ip" {
  value = aws_instance.app.private_ip
}

output "alb_dns_name" {
  value = aws_lb.app.dns_name
}

output "app_url" {
  value = "http://${aws_lb.app.dns_name}"
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.address
}

output "rds_master_secret_arn" {
  value = aws_db_instance.postgres.master_user_secret[0].secret_arn
}

output "fargate_alb_dns_name" {
  value = aws_lb.fargate.dns_name
}

output "fargate_app_url" {
  value = "http://${aws_lb.fargate.dns_name}"
}

output "webhook_endpoint" {
  value = "${aws_apigatewayv2_api.webhook.api_endpoint}${var.webhook_path}"
}

output "webhook_queue_url" {
  value = aws_sqs_queue.webhook_queue.url
}
