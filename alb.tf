module "load_balancer" {
  source = "./modules/load-balancer"

  vpc_id            = aws_vpc.main.id
  subnet_ids        = local.public_subnet_ids
  security_group_id = aws_security_group.alb.id
}

moved {
  from = aws_lb.web
  to   = module.load_balancer.aws_lb.web
}

moved {
  from = aws_lb_listener.http
  to   = module.load_balancer.aws_lb_listener.http
}

moved {
  from = aws_lb_target_group.web
  to   = module.load_balancer.aws_lb_target_group.web
}