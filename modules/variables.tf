variable "function_name" {
  description = "Name of the authentication manager function."
  type        = string
  
}

variable "user_pool_id" {
  description = "Cognito User Pool ID"
  type        = string
  
}

variable "region" {
  description = "AWS region where resources will be created."
  type        = string
  
}

variable "client_id" {
  description = "Cognito User Pool Client ID"
  type        = string
  
}