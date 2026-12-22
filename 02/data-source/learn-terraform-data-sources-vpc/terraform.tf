# Copyright (c) HashiCorp, Inc.
# SPDX-License-Identifier: MPL-2.0

terraform {
  # 이 코드는 테라폼 클라우드 일때만 가능함
  # cloud {
  #   workspaces {
  #     name = "learn-terraform-data-sources-vpc"
  #   }
  # }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.45.0"
    }
  }

  required_version = "~> 1.2"
}
