terraform {
  backend "s3" {
    bucket         = "terraform-state-demo-mkay"
    key            = "dev/webapp/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
