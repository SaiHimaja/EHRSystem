resource "aws_instance" "app" {
  ami                    = "ami-0dc2d3e4c0f9ebd18" # Amazon Linux 2 AMI
  instance_type          = "t3.micro"
  subnet_id              = module.vpc.private_subnets[0]
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  tags = {
    Name = "backend-app"
  }
}