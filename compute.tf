resource "aws_launch_template" "web" {
  name_prefix = "resilient-web-"
  image_id = nonsensitive(data.aws_ssm_parameter.amazon_linux.value)
  instance_type = "t3.micro"
  network_interfaces {
    associate_public_ip_address = true
    security_groups = [aws_security_group.web.id]
  }
  user_data = filebase64("${path.module}/user-data.sh")
}