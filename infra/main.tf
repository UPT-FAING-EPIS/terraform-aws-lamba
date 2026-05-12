terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
  required_version = ">= 1.0"
}

provider "aws" {
  region = var.region
}

# Kinesis Stream
resource "aws_kinesis_stream" "stream" {
  name             = var.kinesis_stream_name
  shard_count      = 1
  retention_period = 24
}

# DynamoDB Table not s3
resource "aws_dynamodb_table" "table" {
  name         = var.dynamodb_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Environment = "Lab"
  }
}

# SNS Topic
resource "aws_sns_topic" "topic" {
  name = var.sns_topic_name
}

# Lambda Function
resource "aws_lambda_function" "lambda" {
  function_name = var.lambda_function_name
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"
  role          = var.role_arn
  filename      = var.lambda_zip_file

  source_code_hash = filebase64sha256(var.lambda_zip_file)

  environment {
    variables = {
      DYNAMODB_TABLE = aws_dynamodb_table.table.name
      SNS_TOPIC_ARN  = aws_sns_topic.topic.arn
      KINESIS_STREAM = aws_kinesis_stream.stream.name
    }
  }
}

# Event Source Mapping para Kinesis -> Lambda
resource "aws_lambda_event_source_mapping" "kinesis_to_lambda" {
  event_source_arn  = aws_kinesis_stream.stream.arn
  function_name     = aws_lambda_function.lambda.arn
  starting_position = "LATEST"
  batch_size        = 100
}
