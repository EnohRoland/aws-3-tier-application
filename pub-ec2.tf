resource "aws_instance" "public_web_ec2" {
  ami                         = "ami-0779ad3d32d4d4402" #  Amazon Linux 2 (customized image)
  instance_type               = "t2.micro"
  subnet_id                   = aws_subnet.public_web_az1.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_instance_profile.name

  user_data = <<-EOF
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

  tags = {
    Name        = "Public-Web-EC2"
    Environment = "Dev/Test"
  }
}
