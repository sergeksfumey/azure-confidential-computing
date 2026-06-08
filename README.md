# Azure Confidential Computing for Financial Workloads

[![Case Study](https://img.shields.io/badge/Live%20Case%20Study-sergeksfumey.com-0A66C2?style=flat&logo=google-chrome&logoColor=white)](https://sergeksfumey.com/projects/azure-confidential-computing)
[![Architecture](https://img.shields.io/badge/Architecture-Confidential%20Computing-7B2D8B?style=flat)]()
[![Compliance](https://img.shields.io/badge/Compliance-PCI%20DSS%20%C2%B7%20GDPR%20%C2%B7%20ISO%2027001-green?style=flat)]()

> **Design Study** — Independent architecture exercise for regulated financial environments. Not associated with a production deployment.

Secure enclave architecture for SEPA payment transaction processing using hardware-backed isolation, managed cryptographic operations, and Zero Trust access controls on Microsoft Azure.

---

## Architecture Diagram

```mermaid
flowchart TD
    Client["SEPA Client
HTTPS only"]

    subgraph Network["Zero Trust Network Layer"]
        FW["Azure Firewall
Perimeter governance"]
        NSG["Network Security Group
Workload traffic control"]
    end

    subgraph Enclave["Confidential Compute Subnet"]
        CVM["Confidential VM
AMD SEV-SNP"]
        TL["Trusted Launch
Secure Boot + vTPM"]
        APP["Flask Microservice
Docker container"]
    end

    subgraph Crypto["Cryptographic Layer"]
        KV["Azure Key Vault
RSA signing key"]
        MI["Managed Identity
Passwordless auth"]
    end

    subgraph Security["Security and Compliance"]
        MDC["Defender for Cloud
Posture monitoring"]
        MON["Azure Monitor
Audit trail"]
    end

    Client -->|HTTPS| FW
    FW --> NSG
    NSG --> CVM
    CVM --> TL
    TL --> APP
    APP -->|Managed Identity| MI
    MI -->|Authenticate| KV
    KV -->|RSA sign| APP
    APP -->|Signed response| Client
    MDC -.->|Monitor| CVM
    MDC -.->|Monitor| KV
    MON -.->|Audit| APP
    MON -.->|Audit| KV
```

---

## Executive Summary

Architected a confidential computing platform for financial workloads on Microsoft Azure, enabling secure processing of sensitive SEPA transactions through hardware-backed isolation, managed cryptographic operations, and Zero Trust access controls.

The architecture leverages Azure Confidential VMs (AMD SEV-SNP), Trusted Launch, Azure Key Vault, Managed Identity, and Microsoft Defender for Cloud to establish a secure enclave environment protecting sensitive payment operations against infrastructure compromise, insider threats, and unauthorised key exposure.

---

## Architecture Principles

- Hardware-enforced workload isolation as a baseline security requirement
- Encryption of data in use — not only at rest and in transit
- Identity-driven service authentication eliminating implicit trust between components
- Separation of cryptographic operations from application logic
- Zero Trust access governance across all service and administrative interactions
- Least-privilege workload permissions enforced through RBAC
- Secure-by-default API exposure with no unencrypted communication paths
- Continuous compliance monitoring integrated into the operational model

---

## Architecture Layers

### 1. Confidential Compute Layer
Azure Confidential VMs leveraging AMD SEV-SNP (Secure Encrypted Virtualisation — Secure Nested Paging):
- Hardware-enforced memory encryption isolating workload data from the hypervisor
- Runtime isolation protecting active execution state from infrastructure-level access
- Protection against hypervisor-level attacks and privileged insider compromise
- Trusted Launch: Secure Boot + vTPM for boot integrity verification

### 2. Application Layer
Secure SEPA transaction microservice running inside the confidential enclave:
- Python Flask REST API with HTTPS-only communication
- Docker containerisation for workload portability
- Azure Cryptography SDK integration for Key Vault signing operations

### 3. Cryptographic and Key Management Layer
All cryptographic operations externalised to Azure Key Vault with Managed Identity:
- RSA signing key storage with hardware-backed protection
- Controlled cryptographic operations within Key Vault boundaries
- Passwordless, credential-free workload authentication via Managed Identity
- Full audit logging of all key access and signing operations

### 4. Security and Compliance Layer
- Microsoft Defender for Cloud: continuous posture monitoring
- PCI DSS and ISO 27001 compliance recommendations
- RBAC: least-privilege access across all administrative roles
- Azure Monitor: full audit trail of signing operations and access events

### 5. Networking and Access Layer
- HTTPS-only API communication — no unencrypted paths permitted
- Azure Firewall for perimeter traffic governance
- NSGs for workload-level traffic control
- Private endpoints for Key Vault and internal service isolation

---

## Design Decisions

### ADR-001 — Confidential VMs over Standard VMs
**Decision:** Azure Confidential VMs with AMD SEV-SNP
**Rationale:** Standard VMs provide software-level isolation only. AMD SEV-SNP provides hardware-enforced memory encryption and runtime isolation — protecting workloads from hypervisor-level access and privileged insider compromise. For sensitive financial transaction processing, hardware-enforced boundaries are a stronger trust model than software controls alone.
**Trade-off:** Higher compute cost than standard VM SKUs. Justified against PCI DSS Level 1 and GDPR regulatory risk reduction.

### ADR-002 — Externalised Cryptographic Operations
**Decision:** Azure Key Vault for all RSA signing operations
**Rationale:** Embedding cryptographic keys within application logic creates significant exposure risk. Key Vault separates key management from application execution — private RSA signing keys are never accessible to the application process, administrators, or underlying infrastructure at any point.
**Trade-off:** Network round-trip latency per signing operation. High-throughput scenarios may require Key Vault Premium with dedicated HSM backing.

### ADR-003 — Managed Identity over Credential-Based Authentication
**Decision:** System-assigned Managed Identity for all service-to-service authentication
**Rationale:** Credential-based authentication introduces secret management risk. Managed Identity eliminates this entirely through passwordless, platform-managed workload authentication — no embedded passwords or API keys.
**Trade-off:** Requires Azure AD integration. No additional cost overhead.

### ADR-004 — Trusted Launch for Boot Integrity
**Decision:** Secure Boot + vTPM via Trusted Launch
**Rationale:** Establishes a verifiable chain of trust from firmware through OS to application layer. Prevents boot-time tampering and provides cryptographic attestation of workload integrity before sensitive operations begin.
**Trade-off:** Adds attestation complexity to deployment lifecycle.

### ADR-005 — Zero Trust API Exposure Model
**Decision:** Identity-driven, encrypted communication for all API interactions
**Rationale:** Implicit trust between services creates lateral movement risk. Enforcing identity-driven, HTTPS-only communication ensures no service interaction proceeds without explicit authentication and authorisation — regardless of network position.
**Trade-off:** Additional latency from identity verification per request.

---

## Technologies

| Category | Technologies |
|---|---|
| Cloud Platform | Microsoft Azure |
| Confidential Computing | Azure Confidential VMs · AMD SEV-SNP · Trusted Launch · vTPM · Secure Boot |
| Application Platform | Python Flask · Docker |
| Cryptographic Services | Azure Key Vault · RSA Signing Keys · Azure Cryptography SDK |
| Identity and Access | Managed Identity · Azure RBAC |
| Security and Compliance | Microsoft Defender for Cloud · Azure Secure Score |
| Networking | Azure Firewall · Network Security Groups · Private Endpoints |
| Automation | Azure CLI · PowerShell · Bash |

---

## Compliance Mapping

| Control | Framework | Implementation |
|---|---|---|
| Data in use protection | PCI DSS 3.4 | AMD SEV-SNP hardware memory encryption |
| Cryptographic key management | PCI DSS 3.5 | Azure Key Vault · externalised signing operations |
| Access control | PCI DSS 7.1 | Managed Identity · RBAC · least-privilege |
| Audit logging | PCI DSS 10.2 | Azure Monitor · Key Vault audit logs |
| Boot integrity | ISO 27001 A.14 | Trusted Launch · Secure Boot · vTPM |
| Data protection by design | GDPR Art. 25 | Confidential VM isolation · private endpoints |
| Security of processing | GDPR Art. 32 | Hardware-enforced enclave · Zero Trust networking |
| Continuous monitoring | ISO 27001 A.12 | Defender for Cloud · Secure Score |

---

## Repository Structure

```
azure-confidential-computing/
├── terraform/
│   ├── modules/
│   │   ├── confidential-vm/
│   │   ├── key-vault/
│   │   └── networking/
│   └── environments/
│       └── prod/
├── app/
│   ├── main.py
│   ├── requirements.txt
│   └── Dockerfile
├── runbooks/
│   ├── Deploy-ConfidentialVM.ps1
│   └── Rotate-KeyVaultKey.ps1
├── docs/
│   ├── architecture.md
│   └── compliance-mapping.md
└── pipelines/
    └── azure-pipelines.yml
```

---

## Key Challenges and Trade-offs

| Challenge | Solution | Trade-off |
|---|---|---|
| Protecting data in use | AMD SEV-SNP hardware memory encryption | Higher VM SKU cost |
| Key exposure risk | Externalised Key Vault signing operations | Latency per transaction |
| Credential management | Managed Identity passwordless auth | Requires Azure AD integration |
| Boot-time integrity | Trusted Launch Secure Boot and vTPM | Attestation complexity |
| SKU availability | DCasv5 / ECasv5 series only | Region availability constraints |

---

## Future Evolution

- Confidential AKS for containerised payment processing at scale
- Azure Key Vault Managed HSM for highest-assurance cryptographic operations
- Confidential AI/ML workload processing for fraud detection
- Automated compliance validation pipelines for continuous PCI DSS and GDPR assessment
- Multi-region confidential workload replication for geographic resilience

---

*Part of the [sergeksfumey](https://github.com/sergeksfumey) infrastructure architecture portfolio · [sergeksfumey.com](https://sergeksfumey.com)*
