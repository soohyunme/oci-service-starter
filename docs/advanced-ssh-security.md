# 고급 SSH 보안 설정

## SSH 접근 범위 제한

기본 구성은 모든 IPv4 주소에서 SSH 22 Port 연결을 허용하고 SSH Key 인증만 사용한다. Password, Keyboard Interactive 및 Root 로그인은 비활성화된다.

관리 위치가 고정된 경우 `terraform.tfvars`의 `ssh_allowed_cidr`에 허용할 IPv4 CIDR을 지정하여 Network 접근 범위를 제한할 수 있다.

단일 IPv4 주소만 허용하는 예시는 다음과 같다.

```hcl
ssh_allowed_cidr = "203.0.113.10/32"
```

관리 Network 범위를 허용하는 예시는 다음과 같다.

```hcl
ssh_allowed_cidr = "203.0.113.0/24"
```

공인 IPv4 주소가 변경되면 Terraform 설정을 갱신하고 Security List 변경을 적용해야 한다. 이동이 잦거나 공인 IPv4 주소가 고정되지 않은 환경에서는 기본 SSH Key 전용 구성을 유지하거나 별도의 Bastion 또는 Private Network 접근 방식을 검토한다.
