/*
ecs 모듈 작업 순서
1) ECS 클러스터 생성
2) 태스크 실행 역할 생성 (IAM Role)
3) 태스크 실행 역할에 정책 연결
4) 태스크 정의 생성 (Fargate)
5) ECS 서비스 생성 (태스크 3개 + 대상 그룹 연결)
*/

# 1) ECS 클러스터 생성
# Resource: aws_ecs_cluster
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_cluster

resource "aws_ecs_cluster" "mycluster" {
  name = "mycluster"
}

# 2) 태스크 실행 역할 생성 (IAM Role)
# Resource: aws_iam_role
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role

resource "aws_iam_role" "myecsTaskExecutionRole" {
  name = "myecsTaskExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      },
    ]
  })
}


# 3) 태스크 실행 역할에 정책 연결
# 참고) ECS 파트는 Terraform으로 처음 작성하는 부분이라 AI의 참고를 통해서 작성함
# AI 피드백 - 기존 AWS의 정책을 적용한다고 하면 공식문서에서 아래의 코드만 작성하면 된다!
# Resource: aws_iam_role_policy_attachment
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment

resource "aws_iam_role_policy_attachment" "myecsTaskExecutionRole_att" {
  role       = aws_iam_role.myecsTaskExecutionRole.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# 4) 태스크 정의 생성 (Fargate예시 참조)
# Resource: aws_ecs_task_definition
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_task_definition

resource "aws_ecs_task_definition" "myTask" {
  family                   = "mytask"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 1024
  memory                   = 2048
  execution_role_arn       = aws_iam_role.myecsTaskExecutionRole.arn

  container_definitions = jsonencode([
    {
      name      = var.container_name
      image     = var.initial_image
      essential = true
      portMappings = [
        {
          containerPort = var.web_port
          protocol      = "tcp"
        }
      ]
    }
  ])
}


# 5) ECS 서비스 생성 (태스크 3개 + 대상 그룹 연결)
# Resource: aws_ecs_service
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_service
resource "aws_ecs_service" "myweb-svc" {
  name            = "myweb-svc"
  cluster         = aws_ecs_cluster.mycluster.id
  task_definition = aws_ecs_task_definition.myTask.arn
  launch_type     = "FARGATE"
  desired_count   = var.desired_count

  network_configuration {
    subnets          = var.pubSN_ids
    security_groups  = [var.ecs_sg_id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = var.container_name
    container_port   = var.web_port
  }

  lifecycle {
    ignore_changes = [task_definition]
  }

  depends_on = [aws_iam_role_policy_attachment.myecsTaskExecutionRole_att]
}
