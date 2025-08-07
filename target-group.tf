resource "aws_lb_target_group" "app_tier_tg" {
  name        = "AppTierTargetGroup"
  port        = 4000
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = aws_vpc.goshen_ignite.id

  health_check {
    protocol            = "HTTP"
    port                = "80"
    path                = "/"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }

  tags = {
    Name        = "App-Tier-TG"
    Environment = "Dev/Test"
  }
}
#create a target group for the web tier

resource "aws_lb_target_group" "web_tier_tg" {
  name        = "WebTierTargetGroup"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = aws_vpc.goshen_ignite.id

  health_check {
    protocol            = "HTTP"
    port                = "80"
    path                = "/health"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }

  tags = {
    Name        = "Web-Tier-TG"
    Environment = "Dev/Test"
  }
}


