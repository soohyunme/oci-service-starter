# 저장소 범위

## 저장소 정의

OCI Service Starter는 1인 개발자와 소규모 팀이 AI 에이전트를 활용하여 웹 서비스 실행에 필요한 OCI 환경을 구축할 수 있도록 지원한다.

이 저장소는 OCI에서 서비스를 실행하는 사용자 경험에 집중한다. AI 에이전트는 구축 절차를 수행하고 검증하는 인터페이스로 사용한다.

## 초기 아키텍처

```text
Internet
  -> OCI network
  -> OCI Compute
       -> Caddy (HTTP/HTTPS entry point)
       -> Docker Compose
            -> application containers
```

초기 구현 범위는 다음과 같다.

- 선택한 OCI Profile의 Root Compartment를 기본 배포 범위로 사용하며 기존 전용 Compartment를 선택적으로 지정
- VCN, Public Subnet, 인터넷 라우팅 및 최소 범위의 보안 규칙
- Compute 교체 후 다시 연결할 수 있는 Reserved Public IPv4
- 기본 2 OCPU 및 12GB Memory로 구성하며 사양을 조정할 수 있는 단일 `VM.Standard.A1.Flex` Compute 인스턴스
- 기본 100GB Boot Volume
- Password와 Root 로그인을 비활성화한 SSH 공개 키 인증
- Docker Engine 및 Docker Compose
- Reverse Proxy와 도메인 기반 HTTPS 구성을 위한 Caddy
- 환경 상태 검증에 필요한 Terraform 출력과 확인 절차

## 애플리케이션 연결

애플리케이션 배포는 범용 배포 플랫폼이 아니라 에이전트가 수행하는 연결 절차로 정의한다.

에이전트는 다음 정보를 저장소에서 확인하며, 자동 확인이 불가능한 항목만 사용자에게 요청한다.

- 기존 컨테이너 이미지 또는 애플리케이션 저장소
- Dockerfile과 Build Context 및 Monorepo의 Service Root
- 애플리케이션 내부 포트
- 도메인
- 환경변수와 Secret
- 영속 Volume
- 선택적 Health Check Endpoint
- Compute와 컨테이너 이미지의 CPU Architecture 호환성

Registry 처리 원칙은 다음과 같다.

- 기존 GHCR, OCIR 또는 호환 Registry 구성을 우선 유지한다.
- 기존 Registry가 없는 경우에만 OCIR을 기본 선택지로 제시한다.
- Registry 인증정보는 Git과 Terraform State에 저장하지 않는다.

애플리케이션에 Dockerfile이 없는 경우 에이전트는 실제 Build 및 Runtime 요구사항을 분석한 후 Dockerfile 추가안을 제시할 수 있다. 생성된 Dockerfile은 애플리케이션 저장소에서 관리하고 해당 저장소의 검증 절차를 통과해야 한다.

기본 Compute Shape인 `VM.Standard.A1.Flex`는 ARM64 Architecture를 사용한다. 연결할 이미지는 ARM64를 지원해야 하며, 지원하지 않는 경우 호환 Shape 또는 Multi-Architecture 이미지 구성을 사용해야 한다.

## 비용 정책

본 저장소는 Free Tier 최적화 도구가 아니다.

비용 안내에는 다음 원칙을 적용한다.

- 리소스 사양을 변경할 수 있어야 한다.
- 현재 가격과 계정의 기존 사용량에 따라 비용이 발생할 수 있음을 명시한다.
- 에이전트는 Terraform 적용 전에 과금 가능성을 안내한다.
- 문서는 무료 사용을 보장하지 않는다.

## 초기 범위 제외 항목

- Kubernetes, k3s 및 Argo CD
- OCI Load Balancer와 다중 인스턴스 기반 고가용성
- 호스팅 방식의 구축 웹 서비스
- 범용 애플리케이션 CI/CD 생성기
- 데이터베이스 프로비저닝과 백업 자동화
- 통합 모니터링 및 로깅 플랫폼
- Free Tier 적용 여부 자동 보장
- Compartment 생성·가져오기·삭제
