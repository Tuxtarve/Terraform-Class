# 1. Provider 설정
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-2"
}

# 2. 기존 Default VPC 및 Internet Gateway 정보 참조
data "aws_vpc" "default" {
  default = true
}

data "aws_internet_gateway" "default_igw" {
  filter {
    name   = "attachment.vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# 3. Public Subnet 생성 (CIDR 자동 할당 예시)
resource "aws_subnet" "exam_public_subnet" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block              = "172.31.111.0/24" # 기본 VPC 대역 내에서 임의 설정
  availability_zone       = "ap-northeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "extra-exam1-public-subnet"
  }
}

# 4. Routing Table 생성 및 외부 경로(IGW) 설정
resource "aws_route_table" "exam_rt" {
  vpc_id = data.aws_vpc.default.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = data.aws_internet_gateway.default_igw.id
  }

  tags = {
    Name = "extra-exam1-rt"
  }
}

# 5. Subnet과 Routing Table 연결
resource "aws_route_table_association" "exam_rt_assoc" {
  subnet_id      = aws_subnet.exam_public_subnet.id
  route_table_id = aws_route_table.exam_rt.id
}

# 6. 실습 결과 출력을 위한 Output 설정
output "vpc_id" {
  description = "사용된 Default VPC의 ID"
  value       = data.aws_vpc.default.id
}

output "public_subnet_id" {
  description = "생성된 Public Subnet의 ID"
  value       = aws_subnet.exam_public_subnet.id
}

output "routing_table_id" {
  description = "생성된 Routing Table의 ID"
  value       = aws_route_table.exam_rt.id
}

output "subnet_cidr_block" {
  description = "할당된 Subnet의 CIDR 블록"
  value       = aws_subnet.exam_public_subnet.cidr_block
}