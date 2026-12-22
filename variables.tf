variable "aws_region" {
  description = "AWS region to deploy resources into"
  type        = string
  default     = "eu-west-2"
}

variable "project_name" {
  description = "prefix for naming resources"
  type        = string
  default     = "chris-builds"
}