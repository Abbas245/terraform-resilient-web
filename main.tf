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

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "resilient-web-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
  tags = {
    Name = "resilient-web-public-rt"
  }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}   

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "alb" {
  name        = "resilient-web-alb"
  description = "Security group for the web load balancer"
  vpc_id      = aws_vpc.main.id
   tags = {
    Name = "resilient-web-alb"
    }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow public HTTP requests"

cidr_ipv4 = "0.0.0.0/0"
ip_protocol = "tcp"
from_port   = 80
to_port     = 80
}

resource "aws_security_group" "web" {
  name        = "resilient-web-servers"
  description = "Security group for the web servers"
  vpc_id      = aws_vpc.main.id
   tags = {
    Name = "resilient-web-servers"
    }
}

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.web.id
  referenced_security_group_id = aws_security_group.alb.id
  description       = "Allow HTTP requests from the load balancer"
 
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "alb_to_web" {
  security_group_id = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.web.id
  description       = "Send HTTP requests to the web servers"
 
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "web_outbound" {
  security_group_id = aws_security_group.web.id
  description       = "Allow web servers to download software"
 
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}