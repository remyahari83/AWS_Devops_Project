resource "aws_security_group" "bastion_sg" {
  name        = "bastion-sg"
  description = "SSH access to Bastion"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.MYIP]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}



resource "aws_security_group" "automation_sg" {
  name   = "automation-sg"
  vpc_id = module.vpc.vpc_id

  ingress {
    description     = "SSH from Bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }

ingress {
  description     = "Jenkins UI from Bastion"
  from_port       = 8080
  to_port         = 8080
  protocol        = "tcp"
  security_groups = [aws_security_group.bastion_sg.id]
}

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "database_sg" {
  name   = "database-sg"
  vpc_id = module.vpc.vpc_id

  ingress {
    description     = "SSH from Automation"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.automation_sg.id]
  }

  ingress {
    description     = "Oracle listener from Automation"
    from_port       = 1521
    to_port         = 1521
    protocol        = "tcp"
    security_groups = [aws_security_group.automation_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


resource "aws_instance" "database" {

  ami           = var.ORACLE_AMI_ID
  instance_type = var.DB_INSTANCE_TYPE

  subnet_id = module.vpc.private_subnets[0]

  vpc_security_group_ids = [
    aws_security_group.database_sg.id
  ]

  key_name = "rg"

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "Oracle-Database"
    Role = "Database"
  }
}

resource "aws_instance" "bastion" {
  ami           = var.AMI_ID
  instance_type = "t3.micro"
  subnet_id     = module.vpc.public_subnets[0]

  vpc_security_group_ids = [
    aws_security_group.bastion_sg.id
  ]

  key_name = "rg"

  tags = {
    Name = "Database-Bastion"
    Role = "Bastion"
  }
  iam_instance_profile = aws_iam_instance_profile.bastion_profile.name
}



resource "aws_instance" "automation" {
  ami           = var.AMI_ID
  instance_type = "t3.micro"

  subnet_id = module.vpc.private_subnets[0]

  vpc_security_group_ids = [
    aws_security_group.automation_sg.id
  ]

  key_name = "rg"

  iam_instance_profile = aws_iam_instance_profile.automation_profile.name

  user_data = templatefile("${path.module}/userdata/automation.sh", {})
  
  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "Database-Automation"
    Role = "Automation"
  }
}