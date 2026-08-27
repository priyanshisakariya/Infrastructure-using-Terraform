resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = var.instance_type

  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.security_group_id]
  associate_public_ip_address = true

  iam_instance_profile = var.iam_instance_profile

  user_data = <<-EOF
              #!/bin/bash

              dnf update -y
              dnf install -y httpd

              systemctl start httpd
              systemctl enable httpd

              echo "<h1>Hello from Terraform ${var.environment}!</h1>" > /var/www/html/index.html
              echo "<p>Infrastructure created using Terraform.</p>" >> /var/www/html/index.html
              EOF

  tags = {
    Name        = "${var.environment}-web-server"
    Environment = var.environment
    Project     = "aws-terraform-infrastructure"
  }
}