# ---------- Security Groups ----------
resource "aws_security_group" "alb_sg" {
  name        = "${var.deployment_name}-alb-sg"
  description = "Allow HTTP from anywhere"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.deployment_name}-alb-sg" }
}

resource "aws_security_group" "asg_sg" {
  name        = "${var.deployment_name}-asg-sg"
  description = "Allow HTTP from ALB; full egress"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "HTTP from ALB"
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.deployment_name}-asg-sg" }
}

# ---------- ALB (public) ----------
resource "aws_lb" "app" {
  name               = "${var.deployment_name}-alb"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = module.vpc.public_subnet_ids
  idle_timeout       = 60
  tags               = { Name = "${var.deployment_name}-alb" }
}

resource "aws_lb_target_group" "app_tg" {
  name        = "${var.deployment_name}-tg"
  port        = var.app_port
  protocol    = "HTTP"
  vpc_id      = module.vpc.vpc_id
  target_type = "instance"

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = { Name = "${var.deployment_name}-tg" }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }
}

# ---------- Launch Template ----------
resource "aws_launch_template" "app" {
  name_prefix            = "${var.deployment_name}-lt-"
  image_id               = data.aws_ssm_parameter.al2023_ami.value
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.asg_sg.id]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    docker compose up
  EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "${var.deployment_name}-asg-instance" }
  }
}

# ---------- Auto Scaling Group (in PRIVATE subnets) ----------
resource "aws_autoscaling_group" "app" {
  name             = "${var.deployment_name}-asg"
  desired_capacity = var.asg_desired_capacity
  min_size         = var.asg_min_size
  max_size         = var.asg_max_size

  vpc_zone_identifier = module.vpc.private_subnet_ids

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.app_tg.arn]

  health_check_type         = "EC2"
  health_check_grace_period = 90

  tag {
    key                 = "Name"
    value               = "${var.deployment_name}-asg-instance"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}