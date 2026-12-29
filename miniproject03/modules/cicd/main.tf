/*
cicd 모듈 작업 순서
[1차 apply: enable_pipeline = false]
1) GitHub 연결 생성
2) ECR 저장소 생성
3) 아티팩트용 S3 버킷 생성
4) S3 퍼블릭 액세스 차단
5) IAM 역할 2개 생성 - codebuild, codepipeline (for_each)
6) IAM 정책 2개 생성 (for_each)
7) CodeBuild 프로젝트 생성
[2차 apply: enable_pipeline = true]
8) CodePipeline 생성 (조건문 + count, dynamic "stage")
*/

# 1) GitHub 연결 생성
# Resource: aws_codeconnections_connection
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codeconnections_connection

resource "aws_codeconnections_connection" "myGitHub" {
  name          = "myGitHub"
  provider_type = "GitHub"
}

# 2) ECR 저장소 생성
# Resource: aws_ecr_repository
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecr_repository

resource "aws_ecr_repository" "myECRRepo" {
  name         = "cicd/myecr"
  force_delete = true
}


# 3) 아티팩트용 S3 버킷 생성
# Resource: aws_s3_bucket
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket
resource "aws_s3_bucket" "myS3" {
  bucket        = "ywy-bucket-0527"
  force_destroy = true
}


# 4) S3 퍼블릭 액세스 차단
# Resource: aws_s3_bucket_public_access_block
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block
resource "aws_s3_bucket_public_access_block" "myS3Block" {
  bucket = aws_s3_bucket.myS3.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 5) IAM 역할 2개 생성 - codebuild, codepipeline (for_each)
# Resource: aws_iam_role
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role
# variables.tf에서 선언후 for_each로 사용하였음 -> locals로 사용해야 하는 이유는 신뢰 대상은 바꿀 일이 없는 값이라 locals가 적합함
locals {
  iam_roles = {
    codebuild    = "codebuild.amazonaws.com"
    codepipeline = "codepipeline.amazonaws.com"
  }
}

resource "aws_iam_role" "myCICDRole" {
  for_each = local.iam_roles
  name     = "my-${each.key}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = each.value }
      },
    ]
  })
}

# 6) IAM 정책 2개 생성 (for_each)
# Resource: aws_iam_role_policy
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy
locals {
  iam_policies = {
    codebuild = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
          Resource = "arn:aws:logs:*:*:log-group:/aws/codebuild/mybuild*"
        },
        # S3: 아티팩트 읽기/쓰기
        {
          Effect   = "Allow"
          Action   = ["s3:GetObject", "s3:GetObjectVersion", "s3:PutObject"]
          Resource = "${aws_s3_bucket.myS3.arn}/*"
        },
        # ECR: 로그인
        {
          Effect   = "Allow"
          Action   = "ecr:GetAuthorizationToken"
          Resource = "*"
        },
        # ECR: 이미지 push
        {
          Effect = "Allow"
          Action = [
            "ecr:BatchCheckLayerAvailability",
            "ecr:BatchGetImage",
            "ecr:InitiateLayerUpload",
            "ecr:UploadLayerPart",
            "ecr:CompleteLayerUpload",
            "ecr:PutImage",
          ]
          Resource = aws_ecr_repository.myECRRepo.arn
        },
      ]
    })

    codepipeline = jsonencode({
      Version = "2012-10-17"
      Statement = [
        # S3: 아티팩트 읽기/쓰기
        {
          Effect   = "Allow"
          Action   = ["s3:GetObject", "s3:GetObjectVersion", "s3:PutObject"]
          Resource = "${aws_s3_bucket.myS3.arn}/*"
        },
        # S3: 버킷 정보 조회
        {
          Effect   = "Allow"
          Action   = ["s3:GetBucketVersioning", "s3:GetBucketLocation"]
          Resource = aws_s3_bucket.myS3.arn
        },
        # Source 단계: GitHub 연결 사용
        {
          Effect   = "Allow"
          Action   = ["codeconnections:UseConnection", "codestar-connections:UseConnection"]
          Resource = aws_codeconnections_connection.myGitHub.arn
        },
        # Build 단계: CodeBuild 실행
        {
          Effect   = "Allow"
          Action   = ["codebuild:StartBuild", "codebuild:BatchGetBuilds"]
          Resource = aws_codebuild_project.mybuild.arn
        },
        # Deploy 단계: ECS 배포
        {
          Effect = "Allow"
          Action = [
            "ecs:DescribeServices",
            "ecs:DescribeTaskDefinition",
            "ecs:DescribeTasks",
            "ecs:ListTasks",
            "ecs:RegisterTaskDefinition",
            "ecs:UpdateService",
            "ecs:TagResource",
          ]
          Resource = "*"
        },
        # Deploy 단계: 태스크 실행 역할 전달
        {
          Effect   = "Allow"
          Action   = "iam:PassRole"
          Resource = var.execution_role_arn
        },
      ]
    })
  }
}

resource "aws_iam_role_policy" "myCICDPolicy" {
  for_each = local.iam_policies
  name     = "my-${each.key}-policy"
  role     = aws_iam_role.myCICDRole[each.key].id
  policy   = each.value
}

# CodeBuild 및 CodePipeline은 Terraform으로 처음 작성한 부분 -> AI 참고 후 공식 문서로 이해
# 7) CodeBuild 프로젝트 생성
# Resource: aws_codebuild_project
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codebuild_project
resource "aws_codebuild_project" "mybuild" {
  name         = "mybuild"
  service_role = aws_iam_role.myCICDRole["codebuild"].arn

  source {
    type = "CODEPIPELINE"
  }

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    type            = "LINUX_CONTAINER"
    compute_type    = "BUILD_GENERAL1_SMALL"
    image           = "aws/codebuild/amazonlinux-x86_64-standard:5.0"
    privileged_mode = true # docker build에 필수
  }
}

# 8) CodePipeline 생성 (조건문 + count, dynamic "stage")
# Resource: aws_codepipeline
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codepipeline
locals {
  pipeline_stages = [
    {
      name     = "Source"
      category = "Source"
      provider = "CodeStarSourceConnection"
      input    = []
      output   = ["source_output"]
      configuration = {
        ConnectionArn    = aws_codeconnections_connection.myGitHub.arn
        FullRepositoryId = var.github_repo
        BranchName       = var.github_branch
      }
    },
    {
      name     = "Build"
      category = "Build"
      provider = "CodeBuild"
      input    = ["source_output"]
      output   = ["build_output"]
      configuration = {
        ProjectName = aws_codebuild_project.mybuild.name
      }
    },
    {
      name     = "Deploy"
      category = "Deploy"
      provider = "ECS"
      input    = ["build_output"]
      output   = []
      configuration = {
        ClusterName = var.cluster_name
        ServiceName = var.service_name
        FileName    = "imagedefinitions.json"
      }
    },
  ]
}

resource "aws_codepipeline" "myPipeline" {
  count = var.enable_pipeline ? 1 : 0 # true면 1개, false면 0개

  name           = "myPipeline"
  role_arn       = aws_iam_role.myCICDRole["codepipeline"].arn
  pipeline_type  = "V2"
  execution_mode = "QUEUED"

  artifact_store {
    type     = "S3"
    location = aws_s3_bucket.myS3.bucket
  }

  # pipeline_stages의 항목마다 stage 블록을 하나씩 만든다.
  dynamic "stage" {
    for_each = local.pipeline_stages
    content {
      name = stage.value.name

      action {
        name             = stage.value.name
        category         = stage.value.category
        owner            = "AWS"
        provider         = stage.value.provider
        version          = "1"
        input_artifacts  = stage.value.input
        output_artifacts = stage.value.output
        configuration    = stage.value.configuration
      }
    }
  }

  depends_on = [aws_iam_role_policy.myCICDPolicy]
}