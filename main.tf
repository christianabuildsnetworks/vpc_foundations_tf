resource "aws_vpc" "main_vpc" {
  cidr_block = "10.0.0.0/24"

  tags = {
    Name = "${var.project_name}-vpc"
  }
}
