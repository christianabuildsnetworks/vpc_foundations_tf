output "vpc_arn" {
  description = "amazon resource name for VPC"
  value       = aws_vpc.main_vpc.id
}