variable "region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "kinesis_stream_name" {
  description = "Nombre del Kinesis Stream"
  type        = string
  default     = "streamProduct"
}

variable "dynamodb_table_name" {
  description = "Nombre de la tabla DynamoDB"
  type        = string
  default     = "product"
}

variable "sns_topic_name" {
  description = "Nombre del topic SNS"
  type        = string
  default     = "topicProduct"
}

variable "lambda_function_name" {
  description = "Nombre de la función Lambda"
  type        = string
  default     = "WriteDynamoDBSendSNS"
}

variable "lambda_zip_file" {
  description = "Archivo zip con el código Lambda"
  type        = string
  default     = "WriteDynamoDBSendSNS.zip"
}
variable "role_arn" {
  description = "ARN del rol IAM existente que usará la función Lambda"
  type        = string
}
