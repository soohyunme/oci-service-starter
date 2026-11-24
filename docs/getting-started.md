# 시작 가이드

## 필수 조건

- OCI Account
- OCI API Signing Key가 등록된 OCI 설정 파일(`~/.oci/config`)
- Terraform 1.10 이상
- SSH Key Pair
- Terraform과 OCI 설정 파일에 접근할 수 있는 AI 에이전트

OCI 인증정보와 SSH 개인 키는 저장소에 복사하지 않는다. 기본 설정은 사용자 Home Directory의 `~/.oci/config`와 해당 Profile이 참조하는 API Private Key를 사용한다. OCI CLI 프로그램 자체는 필수가 아니다.

## 준비 절차

1. [Oracle 공식 문서](https://docs.oracle.com/en-us/iaas/Content/API/Concepts/apisigningkey.htm)에 따라 API Signing Key를 생성하고 OCI Console에 Public Key를 등록한다. Console에서 제공하는 Configuration File Preview를 `~/.oci/config`에 저장하고 `key_file`을 다운로드한 Private Key 경로로 설정한다. `~/.oci` Directory는 `700`, 설정 파일과 API Private Key는 `600` 권한으로 제한한다.
2. SSH Key Pair가 없으면 `ssh-keygen -t ed25519`로 생성한다. 기존 Key를 사용한다면 Public Key와 Private Key 경로를 이후 `terraform/terraform.tfvars`에 지정한다.
3. [HashiCorp 공식 설치 문서](https://developer.hashicorp.com/terraform/install)에 따라 Terraform 1.10 이상을 설치한다.
4. OCI 사용자가 Root Compartment 또는 선택한 전용 Compartment에서 Network와 Compute Resource를 관리할 권한이 있는지 확인한다. 권한이 없다면 Tenancy 관리자에게 Policy 설정을 요청한다.

## 구성 입력

`terraform/terraform.tfvars.example`을 복사해 `terraform/terraform.tfvars`를 작성한다. 이 파일은 Git 관리 대상에서 제외된다.

기본 배포 범위는 Root Compartment다. 에이전트는 선택한 `oci_profile`의 `tenancy` 값을 확인해 `compartment_id`로 설정하며, 해당 OCID를 사용자 응답에 복사하지 않고 로컬 입력으로만 사용한다. 기존 전용 Compartment를 사용하려면 해당 Compartment OCID를 선택적으로 지정한다. 이 저장소는 Compartment 자체를 생성하거나 삭제하지 않는다.

필수 입력은 다음과 같다.

| 항목 | 설명 |
| --- | --- |
| `oci_profile` | `~/.oci/config`에서 사용할 Profile 이름. 기본값은 `DEFAULT` |
| `region` | OCI Resource를 생성할 구독 Region. Always Free 사용을 기대한다면 Home Region |
| `compartment_id` | Resource를 생성할 필수 입력값. 에이전트는 별도 지정이 없으면 선택한 OCI Profile의 Tenancy OCID(Root Compartment)를 입력하며, 기존 전용 Compartment OCID로 변경 가능 |
| `ssh_public_key_path` | Compute에 등록할 OpenSSH Public Key 경로 |
| `ssh_private_key_path` | 접속 명령에 사용할 Private Key 경로 |

Root Compartment는 OCI 계정 전체의 최상위 범위이므로 기존 Resource와 같은 목록에 새 Resource가 표시될 수 있다. Terraform은 현재 State에 포함된 Resource만 관리하므로 기존 Resource를 자동으로 가져오거나 변경하지 않는다. 더 명확한 분리가 필요하다면 OCI Console의 **Identity & Security → Compartments**에서 기존 전용 Compartment의 OCID를 확인해 사용한다. Compartment는 Resource를 구분하는 범위이며 과금이나 계정 한도를 별도로 차단하지 않는다.

기본 Compute 구성은 `VM.Standard.A1.Flex`, 2 OCPU, 12GB Memory 및 100GB Boot Volume이다. 계정 유형, 기존 사용량과 현재 가격 정책에 따라 비용이 발생할 수 있다.

## 에이전트 요청

저장소의 [OCI 환경 구축 요청문](../prompts/provision-oci.md)을 AI 에이전트에 제공한다. 다음과 같이 요청문을 직접 참조할 수 있다.

```text
이 저장소의 AGENTS.md와 prompts/provision-oci.md를 읽고 OCI 서비스 환경 구축을 준비해 주세요.

확인할 수 없는 정보만 질문하고, Terraform Plan에서 생성·변경되는 리소스와 과금 가능성을 이해하기 쉽게 설명해 주세요. 제 명시적 승인 전에는 terraform apply를 실행하지 마세요.
```

기존 전용 Compartment를 사용하려면 요청문 끝에 `전용 Compartment를 사용합니다: <Compartment OCID>`를 추가하거나 `terraform/terraform.tfvars`의 `compartment_id`에 해당 OCID를 미리 입력한다. 이미 유효한 값이 있으면 에이전트는 이를 Root Compartment 값으로 덮어쓰지 않는다.

## 실행 계획 검토

에이전트는 Terraform 적용 전에 다음 항목을 보고한다.

- 생성·변경·교체·삭제 예정 Resource
- 선택한 OCI Profile, Region과 배포 범위(Root 또는 전용 Compartment)
- Compute Shape, OCPU, Memory 및 Boot Volume
- Reserved Public IP와 Compute의 연결 방식
- 외부에 공개되는 Port와 SSH Key 인증 정책
- 예상되는 서비스 중단 및 데이터 손실 가능성
- 현재 확인 가능한 과금 항목
- 검증하지 못한 전제 조건

Terraform 출력만으로 변경 승인을 요청하지 않는다. 변경의 목적과 영향을 함께 제공해야 한다.

에이전트가 실행하는 기본 명령은 다음과 같다. Plan File이 다시 생성되면 기존 승인은 유효하지 않으므로 변경 내용을 다시 검토한다.

```bash
terraform -chdir=terraform init
terraform -chdir=terraform plan -input=false -out=starter.tfplan
terraform -chdir=terraform apply starter.tfplan
```

## 환경 검증

Terraform 적용 후 다음 항목을 확인한다.

1. Terraform 적용 완료와 OCI Console에서 Compute Instance가 `RUNNING` 상태인지 확인한다.
2. Terraform의 `ssh_command` 출력으로 접속한다. 최초 준비에는 몇 분이 걸릴 수 있으므로 즉시 접속되지 않으면 잠시 기다린다.
3. SSH로 접속한 후 `cloud-init status --wait`가 `status: done`을 반환하는지 확인한다.
4. `sudo docker info`와 `sudo docker ps`로 Docker Service와 Caddy Container 상태를 확인한다.
5. Terraform의 `readiness_url` 출력에 HTTP 200 응답이 반환되는지 확인한다.

초기 Caddy Configuration은 HTTP 상태 확인 Endpoint만 제공한다. 도메인 기반 HTTPS와 애플리케이션 연결은 별도 구성 절차에서 적용한다.

`terraform apply` 도중 Compute 용량 부족 등의 이유로 실패해도 이미 생성된 Network Resource는 Terraform State에 기록될 수 있다. State를 삭제하지 말고 원인을 해결해 다시 적용하거나 현재 State를 사용해 `terraform destroy`로 정리한다. 선택한 Region에 다른 Availability Domain이 있을 때만 `availability_domain_index` 변경을 검토한다. 그렇지 않으면 기다렸다가 다시 시도한다. 호환되는 다른 Flex Shape를 선택할 때는 CPU Architecture와 과금 영향을 먼저 확인한다.

Compute 생성 후 SSH Public Key나 Cloud-Init Template을 변경해도 실행 중인 OS에는 자동으로 반영되지 않는다. 변경이 필요하면 적용 방법과 서비스 중단·데이터 보존 계획을 별도로 검토한다. Plan에 Compute 교체가 표시되면 일시적인 접속 중단과 Boot Volume 데이터 삭제 가능성을 구분해 설명하고, Backup 여부를 확인하기 전에는 적용하지 않는다. Reserved Public IP는 교체된 Compute의 Primary Private IP에 다시 연결되지만 전체 환경을 삭제하면 함께 삭제된다. 새 Compute의 SSH Host Key가 달라지면 기존 `known_hosts` 항목을 확인한 후 `ssh-keygen -R <Reserved Public IP>`로 제거하고 다시 접속한다.

## Terraform State 보관

기본 구성은 `terraform/terraform.tfstate`에 로컬 State를 저장한다. Terraform 적용 후에는 Clone한 디렉터리, State, `terraform/terraform.tfvars`, OCI 설정 파일과 SSH Key를 보존해야 동일한 OCI Resource를 안전하게 변경하거나 삭제할 수 있다.

Terraform State는 다음 기준으로 관리한다.

- Git에 추가하거나 공개 저장소에 업로드하지 않는다.
- 파일 내용을 에이전트 응답, Issue 또는 로그에 출력하지 않는다.
- 저장된 Plan File에도 Resource 정보가 포함되므로 적용 또는 검토가 끝나면 안전하게 삭제한다.
- 장비 손실에 대비하여 접근이 제한된 위치에 안전하게 백업한다.
- 다른 장비나 여러 사용자가 함께 관리해야 하는 경우 별도의 Remote Backend 구성을 검토한다.

## 환경 삭제

더 이상 환경이 필요하지 않으면 현재 State가 보존된 동일한 Clone Directory에서 삭제 계획을 먼저 확인한다.

```bash
terraform -chdir=terraform plan -destroy -input=false -out=destroy.tfplan
```

삭제 대상에 기존 Resource가 포함되지 않았는지 검토한 후에만 다음 명령을 실행한다.

```bash
terraform -chdir=terraform apply destroy.tfplan
```

삭제 전에 Boot Volume에 필요한 애플리케이션 데이터가 없는지 확인한다. 삭제 완료 후 `terraform -chdir=terraform state list`에 관리 대상이 남아 있지 않은지 확인하고 OCI Console에서 Compute Instance, Reserved Public IP, Boot Volume과 Network Resource가 제거됐는지 확인한다. 본 구성은 Compute 삭제 시 Boot Volume을 보존하지 않는다.

전용 Compartment, Container Registry Image, Auth Token과 DNS Record처럼 Terraform 밖에서 만든 항목은 자동으로 삭제되지 않는다. 필요하지 않다면 각 관리 화면에서 별도로 정리한다.

## 비용 확인

본 저장소는 무료 사용을 보장하지 않는다. Terraform 적용 전에 다음 공식 자료에서 현재 가격과 계정 사용량을 확인한다.

- [OCI Cloud Price List](https://www.oracle.com/cloud/price-list/)
- [OCI Cost Estimator](https://www.oracle.com/cloud/costestimator.html)
- [OCI Always Free Resources](https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm)
- OCI Console의 Cost Analysis 및 Limits, Quotas and Usage

Reserved Public IP를 생성할 수 있는 Region별 한도가 남아 있는지도 함께 확인한다. 한도가 부족하면 Network와 Compute가 먼저 생성된 뒤 Public IP 연결 단계에서 적용이 실패할 수 있으므로 Terraform State를 삭제하지 않고 한도를 해결하거나 `terraform destroy`로 정리한다.

기본 A1 사양인 2 OCPU와 12GB Memory는 Always Free 계정에서 제공되는 월간 A1 사용량 전체에 해당할 수 있다. 기존 A1 사용량이 있거나 계정 정책이 다르면 한도 초과 또는 비용이 발생할 수 있으므로 적용 전에 현재 Usage를 확인한다.

Always Free Resource의 제공 조건과 회수 정책은 변경될 수 있다. 장기간 유지할 환경이라면 위 공식 문서와 현재 계정 상태를 기준으로 판단한다.
