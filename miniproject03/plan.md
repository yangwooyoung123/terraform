# AWS CI/CD 파이프라인 Terraform 코드화 계획서

## 1. 목표

AWS 콘솔로 구축했던 CI/CD 파이프라인을 Terraform 모듈로 코드화한다.
최종 동작은 다음과 같다.

GitHub push → CodePipeline → CodeBuild(이미지 빌드, ECR push) → ECS Fargate 롤링 배포 → ALB 주소에서 변경 확인

## 2. 작업 규칙 (Claude Code가 지킬 것)

- 모듈은 net → elb → ecs → cicd 순서로 하나씩 작성한다. 한 모듈이 끝나면 멈추고 사용자 확인을 받는다.
- 모듈을 작성할 때마다 `terraform init`, `terraform fmt -recursive`, `terraform validate`, `terraform plan`을 실행하고 결과를 요약한다.
- `terraform apply`와 `terraform destroy`는 사용자가 승인한 뒤에만 실행한다.
- GitHub 연결 승인은 사용자가 AWS 콘솔에서 직접 한다.
- 계정 ID, 액세스 키, 토큰을 코드에 적지 않는다.
- 이 계획에 없는 리소스는 추가하지 않는다. 필요하면 이유를 설명하고 먼저 묻는다.
- 주석과 설명은 한국어로 쓴다.
- 구조가 같은 리소스가 반복되면 `for_each`, 생성 여부를 정할 때는 조건문과 `count`를 쓴다. 한 번만 쓰는 리소스에는 쓰지 않는다.
- 설계 흐름을 알려준 뒤, 사용자가 직접 코드를 작성한 후, claude code가 피드백을 하는 형식으로 한다.

## 3. 고정 값

| 항목 | 값 |
|---|---|
| 리전 | ap-northeast-2 |
| Provider | hashicorp/aws ~> 6.0 |
| 앱 레포 / 브랜치 | yangwooyoung123/myrepo / main |
| VPC | 기본 VPC (새로 만들지 않음) |
| ALB / 대상 그룹 | myALB / myALB-TG |
| ECS 클러스터 / 서비스 | mycluster / myweb-svc |
| 태스크 정의 / 컨테이너 | mytask / myweb (포트 80) |
| 태스크 크기 / 개수 | 1 vCPU, 2GB / 3개 |
| ECR | cicd/myecr |
| CodeBuild / CodePipeline | mybuild / myPipeline |
| GitHub 연결 | myGitHub |

앱 레포에는 Dockerfile, index.html, update.html, buildspec.yml이 이미 있다. 인프라 코드와 분리하며 수정하지 않는다.
buildspec.yml은 이미지를 `커밋 해시 7자리`와 `latest` 태그로 push하고, 컨테이너 이름 `myweb`으로 imagedefinitions.json을 만든다.

제외:
- 콘솔 실습 때 쓴 EC2(mydocker). 이미지 빌드는 CodeBuild가 한다.
- CloudWatch 로그 그룹. Terraform으로 만들지 않는다.

## 4. 폴더 구조

```
miniproject03/
├── provider.tf
├── main.tf            # 모듈 4개 호출 + 값 연결
├── variables.tf
├── outputs.tf         # ALB 주소, ECR URL, 연결 상태
└── modules/
    ├── net/           # main.tf, variables.tf, outputs.tf
    ├── elb/           # main.tf, variables.tf, outputs.tf
    ├── ecs/           # main.tf, variables.tf, outputs.tf
    └── cicd/          # main.tf, variables.tf, outputs.tf
```

- 루트 변수: region, github_repo, github_branch, desired_count, enable_pipeline(bool, 기본값 `false`)
- `desired_count`에는 `validation` 조건식을 넣어 1 이상만 허용한다.
- .gitignore: 상위 폴더(`tf/.gitignore`)의 것을 쓴다. `.terraform/`, `*.tfstate*`, `*.tfvars`는 무시하고, 이 프로젝트의 `.terraform.lock.hcl`만 예외로 커밋한다.

## 5. 모듈 간 값 전달

| 모듈 | 입력 | 출력 |
|---|---|---|
| net | 없음 | vpc_id, subnet_ids, alb_sg_id, ecs_sg_id |
| elb | vpc_id, subnet_ids, alb_sg_id | target_group_arn, alb_dns_name |
| ecs | subnet_ids, ecs_sg_id, target_group_arn, desired_count, container_name, initial_image | cluster_name, service_name, execution_role_arn |
| cicd | cluster_name, service_name, execution_role_arn, github_repo, github_branch, enable_pipeline | ecr_repository_url, connection_status |

모듈끼리 직접 참조하지 않고 루트 main.tf에서 연결한다.

## 6. 모듈별 세부 계획

### 6-1. net

- 기본 VPC와 가용 영역별 기본 서브넷을 data source로 조회 (`default-for-az = true`)
- ALB 보안 그룹: 인바운드 80을 0.0.0.0/0에서 허용
- ECS 보안 그룹: 인바운드 80을 ALB 보안 그룹에서만 허용
- 두 보안 그룹 모두 아웃바운드 전체 허용을 명시한다. Terraform은 기본 아웃바운드 규칙을 제거하므로 빠지면 이미지 pull이 실패한다.
- 반복문: 보안 그룹 2개와 아웃바운드 규칙 2개는 `for_each`(키: `alb`, `ecs`)로 만든다.
- 인바운드 규칙 2개는 소스 종류(CIDR, 보안 그룹)가 다르므로 반복문으로 묶지 않고 따로 작성한다.
- 완료 확인: plan 결과가 `6 to add`이고, ECS 보안 그룹의 인바운드 소스가 ALB 보안 그룹 ID이다.

### 6-2. elb

- 외부용 Application Load Balancer
- 대상 그룹: HTTP 80, `target_type = "ip"`, 헬스 체크 경로 `/`, `deregistration_delay = 30`
- 리스너: HTTP 80 → 대상 그룹 forward
- target_group_arn 출력에 리스너 `depends_on`을 건다. ECS 서비스가 리스너보다 먼저 생성되는 것을 막기 위해서다.
- 완료 확인: ALB 주소 접속 시 503 (연결된 태스크가 없으므로 정상)

### 6-3. ecs

- ECS 클러스터
- 태스크 실행 역할 `myecsTaskExecutionRole`: 신뢰 대상 ecs-tasks.amazonaws.com, 정책 AmazonECSTaskExecutionRolePolicy
- 태스크 정의: FARGATE, awsvpc, CPU 1024, 메모리 2048 (CloudWatch 로그 설정은 넣지 않는다)
- 초기 이미지는 `public.ecr.aws/docker/library/httpd:2.4`를 쓴다. 처음에는 ECR이 비어 있기 때문이며, 첫 파이프라인 실행에서 내 이미지로 교체된다.
- 서비스: `assign_public_ip = true`, 대상 그룹 연결
- 서비스에 `lifecycle { ignore_changes = [task_definition] }`을 넣는다. 없으면 다음 apply 때 파이프라인이 배포한 버전이 되돌아간다.
- 완료 확인: 대상 그룹 healthy 3개, ALB 주소에서 "It works!" 표시

### 6-4. cicd

코드는 한 번에 작성하고, `enable_pipeline` 값을 바꿔 두 번에 나눠 apply한다.

| 문법 | 적용 대상 |
|---|---|
| 조건문 + `count` | CodePipeline: `count = var.enable_pipeline ? 1 : 0` |
| `for_each` | IAM 역할 2개와 정책 2개 (키: `codebuild`, `codepipeline`) |
| `dynamic "stage"` | 파이프라인 3단계 (Source, Build, Deploy) |

**1차: `enable_pipeline = false` (파이프라인을 제외한 전체)**
- `aws_codeconnections_connection` (myGitHub, provider_type GitHub)
- ECR: `force_delete = true`
- 아티팩트용 S3: `bucket = "ywy-bucket-0527"` 사용, `force_destroy = true`, 퍼블릭 액세스 차단
- CodeBuild: source와 artifacts 모두 CODEPIPELINE, 이미지 `aws/codebuild/amazonlinux-x86_64-standard:5.0`, `privileged_mode = true` (docker build에 필수)
- IAM 역할과 정책 (아래 표)
- GitHub 연결의 생성 직후 상태는 PENDING이다. 사용자가 콘솔(개발자 도구 > 설정 > 연결)에서 승인해 AVAILABLE이 된 것을 확인한 뒤 2차로 넘어간다.

**2차: `enable_pipeline = true` (파이프라인 생성)**
- CodePipeline: V2, QUEUED, main 브랜치 push 시 자동 시작
- 한 번 `true`로 바꾼 뒤 다시 `false`로 apply하면 파이프라인이 삭제되므로 `true`를 유지한다.

| 단계 | provider | configuration |
|---|---|---|
| Source | CodeStarSourceConnection | ConnectionArn, FullRepositoryId, BranchName |
| Build | CodeBuild | ProjectName |
| Deploy | ECS | ClusterName, ServiceName, FileName(imagedefinitions.json) |

Source의 provider 이름은 서비스명이 CodeConnections로 바뀐 뒤에도 CodeStarSourceConnection을 쓴다.

| IAM 역할 | 권한 |
|---|---|
| CodeBuild | 로그 쓰기(CodeBuild가 로그 그룹을 자동 생성하므로 logs:CreateLogGroup 포함), 아티팩트 S3 읽기/쓰기, cicd/myecr에 이미지 push, ecr:GetAuthorizationToken(리소스 `*`) |
| CodePipeline | 아티팩트 S3 읽기/쓰기, codeconnections:UseConnection과 codestar-connections:UseConnection, codebuild:StartBuild와 BatchGetBuilds, ECS 조회와 RegisterTaskDefinition과 UpdateService와 TagResource, iam:PassRole(태스크 실행 역할만) |

- 파이프라인은 생성 즉시 실행되므로 IAM 정책에 `depends_on`을 건다.
- 완료 확인: Source, Build, Deploy 모두 성공, ALB 화면이 "WEB"으로 변경

## 7. 사용자가 직접 할 일

- [ ] AWS 자격 증명 설정 (`aws sts get-caller-identity`로 확인)
- [ ] 이전 콘솔 실습 리소스가 남아 있지 않은지 확인 (이름 충돌 방지)
- [ ] 남아 있는 ECR `cicd/myecr` 정리 (cicd 모듈 1차 apply 전까지)
- [ ] plan 결과를 보고 apply 승인
- [ ] 콘솔에서 GitHub 연결 승인, myrepo에 앱 설치
- [ ] 연결이 AVAILABLE이 되면 `enable_pipeline`을 `true`로 변경
- [ ] 단계별 화면 캡처

## 8. 최종 검증

1. myrepo의 HTML을 수정해 push하면 파이프라인이 자동 실행된다.
2. ALB 주소에서 변경 내용이 보인다.
3. ECR에 커밋 해시 태그 이미지가 생긴다.
4. `terraform plan` 결과가 No changes이다.

## 9. 정리

- 캡처가 끝나면 `terraform destroy`를 실행한다. ALB와 Fargate는 켜둔 시간만큼 과금된다.
- 직접 지울 것: 파이프라인이 등록한 mytask 개정, CodeBuild가 자동 생성한 로그 그룹 `/aws/codebuild/mybuild`, GitHub의 AWS Connector 앱 설치
- destroy 후 처음부터 다시 만들 때는 `enable_pipeline = false`로 apply하고, 연결을 승인한 뒤 `true`로 바꿔 다시 apply한다.

## 10. 제출 문서용 캡처

- 폴더 구조와 코드 작성 화면
- 모듈별 plan, apply 결과
- GitHub 연결 PENDING과 AVAILABLE
- ALB 화면: 503 → It works! → WEB → 수정한 페이지
- 파이프라인 3단계 성공, ECR 이미지 목록
- `No changes` 결과, destroy 결과