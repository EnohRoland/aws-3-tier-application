resource "aws_launch_template" "app_tier_lt" {
  name_prefix   = "app-tier-lt-"
  image_id      = "ami-0c101f26f147fa7fd"
  instance_type = "t2.micro"

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_instance_profile.name
  }

  # ✅ Prevent public IP, attach app SG
  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.app_sg.id]
  }

  #   user_data = base64encode(file("mysql-setup.sh"))

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name        = "AppTierInstance"
      Environment = "Dev/Test"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

#web tier lt

resource "aws_launch_template" "web_tier_lt" {
  name_prefix   = "web-tier-lt-"
  image_id      = "ami-0779ad3d32d4d4402" # Amazon Linux 2 custom image
  instance_type = "t2.micro"

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_instance_profile.name
  }

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.web_sg.id]
  }

  user_data = base64encode(<<-EOF
              #!/bin/bash
              # Switch to ec2-user context
              sudo -u ec2-user -i <<'USER_COMMANDS'
              cd ~
              ping -c 4 8.8.8.8
              curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.38.0/install.sh | bash
              export NVM_DIR="$HOME/.nvm"
              [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
              nvm install 16
              nvm use 16
              aws s3 cp s3://goshen-s3-terraform/web-tier/ web-tier --recursive
              cd ~/web-tier
              npm install
              npm run build
              USER_COMMANDS

              # Install nginx and configure
              dnf install -y nginx
              rm -f /etc/nginx/nginx.conf
              aws s3 cp s3://goshen-s3-terraform/nginx.conf /etc/nginx/nginx.conf
              systemctl restart nginx
              chkconfig nginx on

              # Fix permissions
              chmod -R 755 /home/ec2-user
              EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name        = "WebTierInstance"
      Environment = "Dev/Test"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}
