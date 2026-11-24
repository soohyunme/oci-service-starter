# 애플리케이션 연결 요청문

다음 요청문에서 애플리케이션 저장소 경로 또는 Container Image를 실제 값으로 변경한다.

```text
이 저장소의 AGENTS.md와 docs/connect-application.md를 기준으로 다음 애플리케이션을 OCI Service Starter 환경에 연결할 준비를 한다.

애플리케이션 위치: <로컬 저장소 경로 또는 Container Image>

1. 기존 Container Image, Registry, Dockerfile, Build Context와 Runtime 구성을 확인한다.
2. Monorepo인 경우 연결 대상 Service Root를 식별한다.
3. 내부 Port, 환경변수, Secret, 영속 Volume과 Health Check Endpoint를 확인한다.
4. OCI Compute와 Container Image의 CPU Architecture 호환성을 확인한다.
5. Dockerfile이 없으면 실제 Build와 Runtime 요구사항을 기준으로 최소 Dockerfile과 .dockerignore를 제안한다.
6. 기존 Registry가 있으면 유지하고, 없으면 OCIR 사용안을 제시한다.
7. 변경할 파일, 외부 URL, 인증정보 처리, 검증 방법과 Rollback 방법을 보고한다.
8. 명시적 승인 전에는 애플리케이션 저장소 수정, Image Push 또는 Server 배포를 수행하지 않는다.
9. Secret을 Git, Terraform State 또는 Compose 파일에 저장하지 않는다.
```
