output "vpc_id" {
  value = aws_vpc.main.id
  description = "The ID of the project VPC"
}
output "amazon_linux_ami_id" {
  value =nonsensitive(data.aws_ssm_parameter.amazon_linux.value)
  description = "Amazon Linux Image ID for our servers"
}
