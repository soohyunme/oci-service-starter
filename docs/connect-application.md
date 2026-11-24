# 애플리케이션 연결 가이드

## 목적

이 가이드는 애플리케이션을 OCI Service Starter 환경에 연결할 때 필요한 정보와 검증 절차를 안내합니다. 특정 Framework, Build Tool 또는 Container Registry에 종속되지 않습니다.

## 연결 조건

연결할 애플리케이션에서 다음 항목을 확인합니다.

- Container Image 또는 재현 가능한 Container Build 절차
- Container 내부의 Listen Port
- 환경변수 또는 별도 Secret으로 주입할 Runtime 설정
- 영속 데이터 경로와 Backup 요구사항
- 기본 Compute와 Container Image의 CPU Architecture 호환성

기본 Compute Shape인 `VM.Standard.A1.Flex`는 ARM64 Architecture를 사용합니다. AMD64 전용 Image는 실행할 수 없습니다.

## 에이전트 확인 순서

에이전트는 다음 순서로 애플리케이션을 확인합니다.

1. 기존 Container Image와 Registry Configuration을 확인합니다.
2. Dockerfile과 Build Context를 확인합니다.
3. Monorepo인 경우 Service Root와 필요한 Build Context 범위를 확인합니다.
4. Build 및 Runtime Command와 내부 Port를 확인합니다.
5. 환경변수, Secret, Volume과 Health Check Endpoint를 확인합니다.
6. Container Image의 CPU Architecture를 확인합니다.
7. 변경안과 검증 절차를 설명한 후 사용자 승인을 요청합니다.

## Container Image 결정

Container Image는 다음 우선순위로 선택합니다.

1. 기존 배포에서 사용 중인 Versioned Image
2. 기존 Dockerfile로 검증한 Image
3. 애플리케이션 분석 후 추가한 Dockerfile로 생성한 Image

Dockerfile이 없으면 에이전트가 Language, Framework, 의존성 설치, Build Command, Runtime Command와 Port를 확인한 후 최소 Dockerfile과 `.dockerignore`를 제안합니다. 해당 파일은 애플리케이션 저장소에서 관리합니다.

Image Tag는 `latest` 대신 Release Version 또는 Commit SHA처럼 변경 이력을 식별할 수 있는 값을 사용합니다.

## Registry 결정

기존 Registry 구성이 있으면 우선 재사용합니다.

- 기존 GHCR Image가 있으면 GHCR을 사용합니다.
- 기존 OCIR Image가 있으면 OCIR을 사용합니다.
- 다른 Docker Registry가 있으면 호환성과 인증 방식을 확인한 후 사용합니다.
- 기존 Registry가 없으면 OCIR을 기본 선택지로 제시합니다.

Private Registry 인증정보는 Git, Terraform Variable, Terraform State 또는 Compose 파일에 저장하지 않습니다. OCIR Auth Token 또는 GHCR Token의 생성과 저장은 Terraform 외부에서 수행합니다.

## Runtime 연결

애플리케이션별 서버 경로는 `/opt/apps/<application-name>`을 기본으로 사용합니다. Compose File은 해당 디렉터리의 `compose.yaml`에 두고, Secret은 Git이나 Compose File이 아닌 Root 소유의 `.env` 파일에 저장해 권한을 `600`으로 제한합니다. Secret 값은 에이전트 채팅에 입력하지 않고 사용자가 서버에서 직접 입력하거나 안전한 경로로 전송합니다. 서버에서 Docker 명령을 실행할 때는 `sudo docker`를 사용합니다.

초기 환경에는 `oci-service` Docker Network가 생성됩니다. 애플리케이션 Compose 구성은 이 Network를 External Network로 참조합니다.

```yaml
services:
  app:
    image: registry.example.com/example/app:version
    env_file:
      - .env
    restart: unless-stopped
    expose:
      - "3000"
    networks:
      - service

networks:
  service:
    external: true
    name: oci-service
```

애플리케이션 Port는 Host에 직접 Publish하지 않습니다. Caddy가 동일한 Docker Network를 통해 애플리케이션의 내부 Port로 요청을 전달합니다.

도메인이 있으면 다음 형식으로 Caddy Route를 구성합니다.

```caddyfile
app.example.com {
	reverse_proxy app:3000
}
```

도메인이 없는 단일 애플리케이션은 공인 IP의 HTTP 요청을 전달할 수 있습니다.

```caddyfile
:80 {
	handle /health {
		respond "ok" 200
	}

	handle {
		reverse_proxy app:3000
	}
}
```

로그인, 개인정보 또는 기타 민감정보를 처리하는 서비스는 HTTP 상태로 운영하지 않습니다. 도메인과 HTTPS를 구성한 후 외부에 공개합니다.

도메인을 사용하면 Reserved Public IP를 가리키는 DNS A Record가 조회되는 것을 확인한 뒤 Caddy Route를 적용합니다. Compute Instance가 교체되면 같은 Reserved Public IP가 새 Instance에 연결되었는지 확인합니다.

환경을 삭제하면 Reserved Public IP도 반환됩니다. 외부 DNS에서 관리하는 A Record는 자동으로 삭제되지 않으므로 함께 정리합니다.

서버의 Caddy Configuration은 `/opt/oci-service-starter/Caddyfile`에 있으며 Compose File은 `/opt/oci-service-starter/compose.yaml`에 있습니다. 두 파일은 Root 소유이므로 승인된 변경만 `sudo`로 적용합니다. 초기 `:80` 설정의 기본 응답은 애플리케이션 Route로 교체해야 합니다.

Caddyfile을 변경한 후에는 새 설정을 검증하고 Caddy Container를 재생성하여 현재 파일을 다시 Mount합니다.

```bash
sudo docker run --rm \
  -v /opt/oci-service-starter/Caddyfile:/etc/caddy/Caddyfile:ro \
  caddy:2.11.9-alpine \
  caddy validate --config /etc/caddy/Caddyfile

sudo docker compose \
  --project-directory /opt/oci-service-starter \
  -f /opt/oci-service-starter/compose.yaml \
  up -d --force-recreate caddy
```

## 여러 애플리케이션 연결

여러 애플리케이션은 독립된 Compose Project와 Container Image로 관리하며 공통 `oci-service` Network를 사용합니다. 외부 Route는 애플리케이션별 도메인으로 구분합니다.

```caddyfile
app.example.com {
	reverse_proxy app:3000
}

api.example.com {
	reverse_proxy api:8000
}
```

서로 다른 Compose Project에서 동일한 Container Name을 사용하지 않습니다. Caddy Route에 사용되는 Network Alias가 중복되지 않도록 확인합니다.

## 적용 전 보고 항목

에이전트는 적용 전에 다음 항목을 설명합니다.

- 변경할 저장소와 파일
- 사용할 Image와 CPU Architecture
- 내부 Port와 외부 URL
- 필요한 환경변수, Secret 및 Volume
- Registry 인증 방식
- Build, 실행, Health Check 및 외부 접속 검증 방법
- Rollback에 사용할 이전 Image Tag
