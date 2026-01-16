This project will demonstrate how to provision a production-ready AWS infrastructure using Terraform

You will deploy a highly available web application backed by EC2, running inside a custom VPC.

terraform-aws-webapp/ │ ├── modules/ │ ├── vpc/ │ │ ├── main.tf │ │ ├── variables.tf │ │ └── outputs.tf │ │ │ ├── ec2/ │ │ ├── main.tf │ │ ├── variables.tf │ │ └── outputs.tf │ ├── envs/ │ └── dev/ │ ├── main.tf │ ├── variables.tf │ ├── terraform.tfvars │ ├── backend.tf ├── providers.tf ├── versions.tf └── README.md

Create a working folder

Firstly, ensure you have:

AWS account

AWS CLI installed

Terraform installed

AWS credentials configured

Check: bash

terraform -v

aws --version

Configure AWS Credentials

bash

aws configure

Enter:

AWS Access Key

Secret Key

Region (e.g. us-east-1)

Output format: Json

💾 Remote State Configuration (Backend)

backend.tf

terraform {
  backend "s3" {
    bucket         = "terraform-state-demo-mkay"
    key            = "dev/webapp/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}

🌐 VPC Module

modules/vpc/main.tf

resource "aws_vpc" "this" {
  cidr_block           = var.cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "webapp-vpc"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.public_subnet
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this.id
}

modules/vpc/variables.tf

variable "cidr_block" {}
variable "public_subnet" {}

modules/vpc/outputs.tf

output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

🖥️ EC2 Module

modules/ec2/main.tf

resource "aws_instance" "web" {
  ami                    = var.ami
  instance_type          = "t2.micro"
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "<h1>Deployed with Terraform</h1>" > /var/www/html/index.html
              EOF

  tags = {
    Name = "terraform-web-server"
  }
}

modules/ec2/variables.tf

variable "ami" {}
variable "subnet_id" {}
variable "security_group" {}

🔐 Security Group

envs/dev/main.tf

resource "aws_security_group" "web_sg" {
  name   = "web-sg"
  vpc_id = module.vpc.vpc_id

  ingress {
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
}

🔗 Environment Composition

envs/dev/main.tf

module "vpc" {
  source         = "../../modules/vpc"
  cidr_block     = "10.0.0.0/16"
  public_subnet  = "10.0.1.0/24"
}

module "ec2" {
  source         = "../../modules/ec2"
  ami            = "ami-0c02fb55956c7d316"
  subnet_id      = module.vpc.public_subnet_id
  security_group = aws_security_group.web_sg.id
}

▶️ How to Deploy

1️⃣ Clone Repository

git clone https://github.com/yourname/terraform-aws-webapp.git
cd terraform-aws-webapp/envs/dev

2️⃣ Initialize Terraform

terraform init
terraform validate

3️⃣ Review Execution Plan

terraform plan

4️⃣ Deploy Infrastructure

terraform apply

Type yes when prompted.

🌍 Verify Deployment

Go to AWS EC2 Console

Copy the Public IPv4 Address

Open in browser

🎉 You should see:

http://<EC2_PUBLIC_IP>

(You’ll see Amazon Linux default or blank page — that’s expected for now)

✔ Real enterprise Terraform structure
✔ Uses modules & environments
✔ Demonstrates AWS networking
✔ Shows DevOps best practices
✔ Perfect for GitHub portfolio

Cleanup

terraform destroy
