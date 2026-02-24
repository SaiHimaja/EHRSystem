aws_region           = "us-east-1"
app_name             = "backend-app"
ecr_image_uri        = "273194326924.dkr.ecr.us-east-1.amazonaws.com/backend-app:latest"
app_port             = 8000
health_check_path    = "/"
instance_type        = "t4g.micro"
ec2_architecture     = "arm64"
db_name              = "backenddb"
db_username          = "appuser"
webhook_path         = "/webhook"
outbound_webhook_url = "https://httpbin.org/post"

allowed_ingress_cidrs = ["0.0.0.0/0"]
