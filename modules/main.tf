data "aws_region" "current" {}

data "aws_iam_policy_document" "lambda_assume_role_policy" {
    statement {
        actions = ["sts:AssumeRole"]
        principals {
            type        = "Service"
            identifiers = ["lambda.amazonaws.com"]
        }
    }
}

resource "aws_iam_role" "lambda_execution_role" {
    name = "${var.function_name}-role"
    assume_role_policy = data.aws_iam_policy_document.lambda_assume_role_policy.json
}

# Attach AWSLambdaBasicExecutionRole managed policy to the role
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
    role = aws_iam_role.lambda_execution_role.name
    policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  
}

resource "aws_lambda_layer_version" "dependencies_layer" {
    filename         = "${path.module}/../../../terraform/.terraform/temp/layers/lambda_layers.zip"
    layer_name       = "${var.function_name}-dependencies-layer"
    compatible_runtimes = ["python3.8", "python3.9", "python3.10"]
    source_code_hash = fileexists("${path.module}/../../../terraform/.terraform/temp/layers/lambda_layers.zip") ? filebase64sha256("${path.module}/../../../terraform/.terraform/temp/layers/lambda_layers.zip") : null
  
}

#Pacakge Lambda code ONLY. No layers.
data "archive_file" "lambda_code" {
    type = "zip"
    source_dir = "${path.module}/../../../lambda"
    output_path = "${path.module}/../../../terraform/.terraform/tmp/lambda_code.zip"
}


#Create Lambda function
resource "aws_lambda_function" "authentication_manager" {
  filename = data.archive_file.lambda_code.output_path
  function_name = var.function_name
  role = aws_iam_role.lambda_execution_role.arn
  runtime = "python3.10"
  handler = "handler.lambda_handler"
  source_code_hash = data.archive_file.lambda_code.output_base64sha256
  timeout = 300
  layers = [aws_lambda_layer_version.dependencies_layer.arn]
  environment {
    variables = {
      USER_POOL_ID = var.user_pool_id
      REGION = var.region
      CLIENT_ID = var.client_id
    }
  }
  depends_on = [aws_lambda_layer_version.dependencies_layer, aws_iam_role_policy_attachment.lambda_basic_execution]
}

#CloudWatch Logs
resource "aws_cloudwatch_log_group" "lambda_logs"{
    name = "/aws/lambda/${var.function_name}"
    retention_in_days = 30
}