resource "aws_launch_template" "web" {
  name_prefix = "resilient-web-"
  image_id = nonsensitive(data.aws_ssm_parameter.amazon_linux.value)
  instance_type = var.instance_type
  network_interfaces {
    associate_public_ip_address = true
    security_groups = [aws_security_group.web.id]
  }
  user_data = filebase64("${path.module}/user-data.sh")
}
resource "aws_autoscaling_group" "web" {
  name             = "resilient-web"
  desired_capacity = 2
  min_size         = 2
  max_size         = 2
  target_group_arns = [module.load_balancer.target_group_arn]
  health_check_type = "ELB"

  vpc_zone_identifier = local.public_subnet_ids

  launch_template {
    id      = aws_launch_template.web.id
    version = aws_launch_template.web.latest_version
  }
    instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 100
      max_healthy_percentage = 100
    }
  }
}