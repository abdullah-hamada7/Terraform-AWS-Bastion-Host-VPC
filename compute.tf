data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_key_pair" "dev_key" {
  key_name = "dev-key"

  public_key = file("~/.ssh/dev-key.pub")
}

# 1. Create the Bastion Host
resource "aws_instance" "bastion_host" {
  ami             = data.aws_ami.amazon_linux_2.id
  instance_type   = var.instance_type
  subnet_id       = aws_subnet.public_1.id
  security_groups = [aws_security_group.bastion_host_sg.id]
  key_name        = aws_key_pair.dev_key.key_name

  tags = {
    Name = "bastion-host"
  }
}

# 2. Create a Launch Template for the Web Servers
resource "aws_launch_template" "web_server_template" {
  name_prefix   = "web-server-"
  image_id      = data.aws_ami.amazon_linux_2.id
  instance_type = var.instance_type

  iam_instance_profile {
    name = aws_iam_instance_profile.s3_access_profile.name
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.web_server_sg.id]
  }

  # This script installs Apache and creates a simple index page
  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Hello from Web Server $(hostname -f)</h1>" > /var/www/html/index.html
  EOF
  )

  tags = {
    Name = "Web-Server-Template"
  }
}

# 3. Create the Auto Scaling Group
resource "aws_autoscaling_group" "web_servers" {
  name                = "web-server-asg"
  min_size            = 1
  max_size            = 3
  desired_capacity    = 2
  vpc_zone_identifier = [aws_subnet.private_1.id, aws_subnet.private_2.id]
  target_group_arns   = [aws_lb_target_group.web_app.arn]
  health_check_type   = "ELB"

  launch_template {
    id      = aws_launch_template.web_server_template.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "Web-Server"
    propagate_at_launch = true
  }
}