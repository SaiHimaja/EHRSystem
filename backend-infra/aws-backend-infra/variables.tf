variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "app_name" {
  type    = string
  default = "backend-app"
}

variable "ecr_image_uri" {
  type        = string
  description = "Full ECR image URI, e.g. 123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest"
}

variable "app_port" {
  type    = number
  default = 8000
}

variable "instance_type" {
  type    = string
  default = "t4g.micro"
}

variable "ec2_architecture" {
  type        = string
  description = "EC2 architecture for app instance. Allowed values: x86_64 or arm64."
  default     = "arm64"

  validation {
    condition     = contains(["x86_64", "arm64"], var.ec2_architecture)
    error_message = "ec2_architecture must be either x86_64 or arm64."
  }
}

variable "ec2_ami_id" {
  type        = string
  description = "Optional override AMI ID. Leave null to use ECS-optimized AL2 AMI from SSM (recommended for no-NAT private EC2)."
  default     = null
}

variable "allowed_ingress_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "health_check_path" {
  type    = string
  default = "/healthz"
}

variable "db_name" {
  type    = string
  default = "backenddb"
}

variable "db_username" {
  type    = string
  default = "appuser"
}

variable "fargate_image_uri" {
  type        = string
  description = "Optional ECR image URI for Fargate. Defaults to ecr_image_uri."
  default     = null
}

variable "fargate_container_port" {
  type    = number
  default = 8000
}

variable "fargate_health_check_path" {
  type    = string
  default = "/healthz"
}

variable "fargate_cpu" {
  type    = number
  default = 256
}

variable "fargate_memory" {
  type    = number
  default = 512
}

variable "fargate_desired_count" {
  type    = number
  default = 1
}

variable "webhook_path" {
  type    = string
  default = "/webhook"
}

variable "outbound_webhook_url" {
  type        = string
  description = "Webhook URL where the SQS worker Lambda forwards queued payloads."
  default     = "https://httpbin.org/post"
}
