# 시스템 구성도

```mermaid
flowchart LR
    Developer["개발자"]
    Agent["AI 에이전트<br/>설정 확인 · Plan 요약 · 승인 확인"]
    Terraform["Terraform<br/>OCI Provider"]
    Browser["서비스 사용자<br/>Browser"]
    Admin["관리자<br/>SSH Key 보유"]
    Registry["Container Registry<br/>OCIR · GHCR"]

    Developer --> Agent
    Agent --> Terraform

    subgraph OCI["OCI Tenancy · Region"]
        direction LR

        subgraph Scope["배포 범위 · Root Compartment 기본 / 기존 전용 Compartment 선택"]
            direction LR

            subgraph VCN["VCN"]
                direction LR
                IGW["Internet Gateway"]
                Route["Route Table<br/>0.0.0.0/0 → Internet Gateway"]
                Security["Security List<br/>TCP 80·443 공개<br/>TCP 22 SSH Key 전용"]

                subgraph Subnet["Public Subnet"]
                    direction TB
                    PublicIP["Reserved Public IPv4"]
                    VNIC["Primary VNIC · Private IPv4"]

                    subgraph Compute["OCI Compute · Ubuntu 24.04 ARM64<br/>VM.Standard.A1.Flex · 2 OCPU · 12GB"]
                        direction LR
                        Caddy["Caddy<br/>HTTP/HTTPS · Reverse Proxy"]
                        Network["Docker Network<br/>oci-service"]
                        App1["Application Container"]
                        AppN["Additional Containers"]
                        Compose["Docker Compose"]
                        Boot["Boot Volume<br/>100GB"]

                        Caddy --> Network
                        Network --> App1
                        Network --> AppN
                        Compose -. 실행 관리 .-> Caddy
                        Compose -. 실행 관리 .-> App1
                        Compose -. 실행 관리 .-> AppN
                        Boot --- Compose
                    end

                    PublicIP --> VNIC
                    VNIC --> Caddy
                end

                Route --> IGW
                IGW --> PublicIP
                Security -. Ingress 정책 적용 .-> PublicIP
            end
        end
    end

    Terraform -->|7개 Resource 생성·관리| VCN
    Browser -->|HTTP·HTTPS 80·443| IGW
    Admin -->|SSH 22 · Key 인증| IGW
    Registry -->|Versioned Image Pull| Compute

    classDef control fill:#f0edff,stroke:#7157c8,color:#172033
    classDef infrastructure fill:#eaf1ff,stroke:#2563eb,color:#172033
    classDef runtime fill:#e7f7f0,stroke:#16835d,color:#172033
    classDef security fill:#fff0ed,stroke:#c74634,color:#172033

    class OCI,Scope,VCN,IGW,Route,Subnet,PublicIP,VNIC,Compute,Boot infrastructure
    class Caddy,Network,App1,AppN,Compose runtime
    class Security security
    class Developer,Agent,Terraform,Browser,Admin,Registry control
```

## 구성 원칙

- 기본 배포 범위는 Root Compartment이며 기존 전용 Compartment OCID를 선택적으로 사용할 수 있다.
- Compartment는 배포 대상 범위이며 이 저장소가 생성하거나 삭제하는 Resource가 아니다.
- Terraform은 OCI Network와 단일 Compute Instance를 구성한다.
- 외부에는 HTTP 80, HTTPS 443과 SSH 22를 허용하며 SSH는 Key 인증만 사용한다.
- Caddy는 외부 요청을 `oci-service` Docker Network의 Application Container로 전달한다.
- Application Port는 Host에 직접 공개하지 않는다.
- 기존 Container Registry를 우선 사용하며 Registry가 없는 경우 OCIR을 기본 선택지로 제시한다.
- OCI API Key, Registry Token, SSH Private Key와 Application Secret은 Git 또는 Terraform State에 저장하지 않는다.

## 생성 리소스와 관계

| 구분 | 역할과 관계 | 관리 방식 |
| --- | --- | --- |
| Root 또는 전용 Compartment | 모든 Starter Resource가 배치되는 범위 | 입력값으로 선택하며 Starter가 생성·삭제하지 않음 |
| VCN | Starter Network의 최상위 경계 | Terraform Resource |
| Internet Gateway | VCN과 Internet 사이의 통신 경로 | Terraform Resource |
| Route Table | Public Subnet의 `0.0.0.0/0` Traffic을 Internet Gateway로 전달 | Terraform Resource |
| Security List | Public Subnet에 HTTP 80, HTTPS 443, Key 전용 SSH 22 정책 적용 | Terraform Resource |
| Public Subnet | Compute의 VNIC가 연결되는 공개 Subnet | Terraform Resource |
| Compute Instance | Ubuntu, Docker, Caddy와 Application Container 실행 | Terraform Resource |
| Reserved Public IPv4 | Region에 유지되며 Compute 교체 시 새 Primary Private IP에 다시 연결할 수 있는 공개 주소 | Terraform Resource |
| Primary VNIC·Private IPv4 | Compute를 Public Subnet에 연결하고 Reserved Public IPv4의 연결 대상 제공 | Compute 생성 과정에서 연결 |
| Boot Volume | OS와 Container Runtime Data 저장 | Compute 생성 과정에서 연결되며 Compute 삭제 시 함께 삭제 |

Terraform Plan에는 VCN, Internet Gateway, Route Table, Security List, Public Subnet, Compute Instance와 Reserved Public IPv4의 7개 Resource가 표시된다. Primary VNIC, Private IPv4와 Boot Volume은 Compute 생성 과정에서 연관 Resource로 구성된다. 전체 환경을 삭제하면 Reserved Public IPv4도 함께 삭제된다.
