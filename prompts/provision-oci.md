# OCI 환경 구축 요청문

다음 요청을 AI 에이전트에 제공한다.

```text
이 저장소의 AGENTS.md와 docs/getting-started.md를 기준으로 OCI 서비스 환경 구축을 준비한다.

1. OCI 설정 파일(`~/.oci/config`), Terraform, SSH Key와 필수 입력을 검증한다.
2. `terraform/terraform.tfvars`에 유효한 `compartment_id`가 이미 있으면 유지한다. 값이 없고 사용자가 전용 Compartment를 지정하지 않았다면 선택한 OCI Profile의 `tenancy` OCID를 `compartment_id`로 사용해 Root Compartment에 배포한다. 여러 OCI Profile이 있고 사용자가 선택하지 않았다면 Plan 전에 사용할 Profile을 확인한다.
3. 사용자가 기존 전용 Compartment 사용을 명시한 경우 해당 OCID를 확인한다. 이 저장소의 Terraform으로 Compartment를 생성·가져오기·삭제하지 않는다. `~/.oci/config` 전문이나 인증정보를 출력하지 않고, 사용자 응답에는 불필요한 Tenancy OCID 전문을 포함하지 않는다.
4. 저장소에 정의된 기본값과 안전하게 확인 가능한 정보를 우선 사용한다.
5. 진행에 반드시 필요한 정보만 질문하고, 여러 질문이 있으면 한 번의 간결한 메시지로 모아서 안내한다.
6. 초기 인프라 구축에 필요하지 않은 애플리케이션, 도메인 또는 고급 보안 설정은 질문하지 않는다.
7. 사용자가 제공해야 하는 값에는 확인 위치 또는 생성 방법을 함께 안내한다.
8. `terraform -chdir=terraform init` 후 `terraform -chdir=terraform plan -input=false -out=starter.tfplan`을 실행하고 생성·변경·교체·삭제 예정 Resource를 확인한다.
9. 선택한 OCI Profile, Region, 배포 범위(Root 또는 전용 Compartment), Compute 사양, Network 공개 범위, Reserved Public IP의 Region별 생성 한도, 서비스 중단 가능성, 데이터 손실 가능성과 과금 가능성을 이해하기 쉬운 용어로 설명한다. 대상 식별에 필요하지 않은 전체 OCID는 응답에 포함하지 않는다.
10. 검증하지 못한 전제 조건을 별도로 보고한다.
11. 명시적 승인 전에는 terraform apply 또는 terraform destroy를 실행하지 않는다.
12. 승인된 Plan File만 `terraform -chdir=terraform apply starter.tfplan`로 적용한 후 Cloud-Init, Docker, Docker Compose, Caddy와 외부 접속 상태를 검증한다. Plan을 다시 생성했다면 새 승인을 받는다.
13. 완료 후 생성된 Resource, 접속 주소, 검증 결과와 애플리케이션 연결을 위한 다음 단계를 보고한다.
14. 로컬 Terraform State의 저장 위치와 향후 변경·삭제를 위해 안전하게 보존해야 한다는 점을 안내한다.
15. 인증정보, Secret 및 Terraform State의 내용을 출력하거나 Git에 추가하지 않는다.
16. Apply가 중간에 실패하더라도 Terraform State를 삭제하지 않는다. 이미 생성된 Resource를 확인하고 재시도 또는 Destroy 절차를 안내한다.
17. Compute 교체가 포함되면 Reserved Public IP는 새 Compute에 다시 연결되지만 일시적인 접속 중단, SSH Host Key 변경과 Boot Volume 데이터 삭제가 발생할 수 있음을 별도로 경고한다. 전체 환경 삭제 시 Reserved Public IP도 함께 삭제된다.
18. 생성 후 SSH Public Key 또는 Cloud-Init 변경은 실행 중인 OS에 자동 반영되지 않으므로 별도 변경 절차가 필요함을 안내한다.
```
