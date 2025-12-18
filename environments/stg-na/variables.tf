variable "environment" {
  description = "Deployment Environment name"
  type        = string
  default     = "stg-na"
}

variable "aws_region" {
  description = "AWS Region to deploy the resources"
  type        = string
  default     = "us-east-2"
}

variable "function_name" {
  description = "Name of the authentication manager function."
  type        = string
}

variable "user_pool_id" {
  description = "Cognito User Pool ID"
  type        = string
}

variable "client_id" {
  description = "Cognito User Pool Client ID"
  type        = string
}
