resource "aws_autoscaling_group" "app_tier_asg" {
  name             = "app-tier-asg"
  max_size         = 4
  min_size         = 1
  desired_capacity = 2
  vpc_zone_identifier = [
    aws_subnet.private_app_az1.id,
    aws_subnet.private_app_az2.id
  ]
  health_check_type         = "ELB"
  health_check_grace_period = 60

  # Register EC2s with Target Group
  target_group_arns = [aws_lb_target_group.app_tier_tg.arn]

  #  Launch Template reference
  launch_template {
    id      = aws_launch_template.app_tier_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "AppTier-ASG-Instance"
    propagate_at_launch = true
  }

  tag {
    key                 = "Environment"
    value               = "Dev/Test"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}

#web tier auto scaling group
resource "aws_autoscaling_group" "web_tier_asg" {
  name             = "web-tier-asg"
  desired_capacity = 2
  max_size         = 4
  min_size         = 1
  vpc_zone_identifier = [
    aws_subnet.public_web_az1.id,
    aws_subnet.public_web_az2.id
  ]
  target_group_arns         = [aws_lb_target_group.web_tier_tg.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 60

  launch_template {
    id      = aws_launch_template.web_tier_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "WebTier-ASG-Instance"
    propagate_at_launch = true
  }

  tag {
    key                 = "Environment"
    value               = "Dev/Test"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}


