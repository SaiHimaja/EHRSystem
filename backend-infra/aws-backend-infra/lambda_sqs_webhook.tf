resource "aws_sqs_queue" "webhook_dlq" {
  name                      = "${var.app_name}-webhook-dlq"
  message_retention_seconds = 1209600
}

resource "aws_sqs_queue" "webhook_queue" {
  name                       = "${var.app_name}-webhook-queue"
  visibility_timeout_seconds = 30

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.webhook_dlq.arn
    maxReceiveCount     = 5
  })
}

data "archive_file" "webhook_ingestor_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda_src/webhook_ingestor.py"
  output_path = "${path.module}/webhook_ingestor.zip"
}

data "archive_file" "sqs_worker_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda_src/sqs_worker.py"
  output_path = "${path.module}/sqs_worker.zip"
}

resource "aws_iam_role" "webhook_ingestor_lambda_role" {
  name = "${var.app_name}-webhook-ingestor-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "webhook_ingestor_basic" {
  role       = aws_iam_role.webhook_ingestor_lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "webhook_ingestor_sqs" {
  name = "${var.app_name}-webhook-send-sqs"
  role = aws_iam_role.webhook_ingestor_lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["sqs:SendMessage"]
      Resource = aws_sqs_queue.webhook_queue.arn
    }]
  })
}

resource "aws_lambda_function" "webhook_ingestor" {
  function_name    = "${var.app_name}-webhook-ingestor"
  role             = aws_iam_role.webhook_ingestor_lambda_role.arn
  handler          = "webhook_ingestor.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.webhook_ingestor_zip.output_path
  source_code_hash = data.archive_file.webhook_ingestor_zip.output_base64sha256
  timeout          = 10

  environment {
    variables = {
      QUEUE_URL = aws_sqs_queue.webhook_queue.url
    }
  }
}

resource "aws_iam_role" "sqs_worker_lambda_role" {
  name = "${var.app_name}-sqs-worker-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "sqs_worker_basic" {
  role       = aws_iam_role.sqs_worker_lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "sqs_worker_queue_access" {
  name = "${var.app_name}-sqs-worker-queue-access"
  role = aws_iam_role.sqs_worker_lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "sqs:ReceiveMessage",
        "sqs:DeleteMessage",
        "sqs:GetQueueAttributes",
        "sqs:ChangeMessageVisibility"
      ]
      Resource = aws_sqs_queue.webhook_queue.arn
    }]
  })
}

resource "aws_lambda_function" "sqs_worker" {
  function_name    = "${var.app_name}-sqs-worker"
  role             = aws_iam_role.sqs_worker_lambda_role.arn
  handler          = "sqs_worker.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.sqs_worker_zip.output_path
  source_code_hash = data.archive_file.sqs_worker_zip.output_base64sha256
  timeout          = 30

  environment {
    variables = {
      OUTBOUND_WEBHOOK_URL = var.outbound_webhook_url
    }
  }
}

resource "aws_lambda_event_source_mapping" "sqs_to_worker" {
  event_source_arn = aws_sqs_queue.webhook_queue.arn
  function_name    = aws_lambda_function.sqs_worker.arn
  batch_size       = 10
}

resource "aws_apigatewayv2_api" "webhook" {
  name          = "${var.app_name}-webhook-api"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_integration" "webhook_ingestor" {
  api_id                 = aws_apigatewayv2_api.webhook.id
  integration_type       = "AWS_PROXY"
  integration_method     = "POST"
  integration_uri        = aws_lambda_function.webhook_ingestor.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "webhook_post" {
  api_id    = aws_apigatewayv2_api.webhook.id
  route_key = "POST ${var.webhook_path}"
  target    = "integrations/${aws_apigatewayv2_integration.webhook_ingestor.id}"
}

resource "aws_apigatewayv2_stage" "webhook_default" {
  api_id      = aws_apigatewayv2_api.webhook.id
  name        = "$default"
  auto_deploy = true
}

resource "aws_lambda_permission" "allow_apigw_invoke" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.webhook_ingestor.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.webhook.execution_arn}/*/*"
}
