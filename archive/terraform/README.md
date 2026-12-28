# Terrapo
> Terraform custom module

# Directory Structure
```
terrapo
├── example       # module 사용 예시
├── modules       # module 저장소
└── README.md
```

# Terraform versions
Terraform `v1.7.0` or later 버전 지원

# Usage
- terraform
```
module "vpc" {
  source = "git::https://<your-git-repository-url>/terrapo/modules/vpc"

  # 모듈별 변수
}
```
- terragrunt
```
terraform {
  source = "git::https://github.com/Ryu0n/terrapo.git//modules/<module_name>?ref=<version>"
}
```