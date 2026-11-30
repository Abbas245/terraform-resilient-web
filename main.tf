resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "resilient-web-vpc"
  }
} 
resource "aws_subnet" "public_a" {  
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
    tags = {
    Name = "resilient-web-public-a"
    }
}

resource "aws_subnet" "public_b" {  
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
    tags = {
    Name = "resilient-web-public-b"
    }
}