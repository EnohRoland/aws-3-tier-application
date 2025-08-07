resource "aws_lb" "app_tier_internal_lb" {
  name               = "app-tier-internal-lb"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.internal_lb_sg.id]
  subnets = [
    aws_subnet.private_app_az1.id,
    aws_subnet.private_app_az2.id
  ]

  enable_deletion_protection = false

  tags = {
    Name        = "App-Tier-Internal-LB"
    Environment = "Dev/Test"
  }
}

resource "aws_lb_listener" "app_tier_listener" {
  load_balancer_arn = aws_lb.app_tier_internal_lb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tier_tg.arn
  }
}

#create  web tier internet facing load balancer


resource "aws_lb" "web_tier_lb" {
  name               = "web-tier-internet-lb"
  internal           = false #  Internet-facing
  load_balancer_type = "application"
  security_groups    = [aws_security_group.internet_facing_lb_sg.id]
  subnets = [
    aws_subnet.public_web_az1.id,
    aws_subnet.public_web_az2.id
  ]

  enable_deletion_protection = false

  tags = {
    Name        = "Web-Tier-Internet-LB"
    Environment = "Dev/Test"
  }
}

# Listener on Port 80
resource "aws_lb_listener" "web_tier_listener" {
  load_balancer_arn = aws_lb.web_tier_lb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web_tier_tg.arn
  }
}
