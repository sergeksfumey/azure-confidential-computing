# Compliance Control Mapping

## PCI DSS v4.0

| Requirement | Description | Implementation |
|---|---|---|
| 3.4 | Protect stored account data | AMD SEV-SNP hardware memory encryption |
| 3.5 | Cryptographic key management | Azure Key Vault Premium · RSA 4096 · automatic rotation |
| 6.4 | Secure public-facing components | Azure Firewall · NSG · HTTPS-only exposure |
| 7.1 | Limit access to system components | Managed Identity · RBAC least-privilege |
| 8.2 | User identification and authentication | Managed Identity · no shared credentials |
| 10.2 | Audit log implementation | Azure Monitor · Key Vault diagnostic logs |
| 10.3 | Audit log protection | Log Analytics immutable storage |
| 12.3 | Risk assessment | Defender for Cloud · Secure Score |

## GDPR

| Article | Description | Implementation |
|---|---|---|
| Art. 5(1)(f) | Integrity and confidentiality | AMD SEV-SNP · private endpoints · TLS |
| Art. 25 | Data protection by design | Hardware isolation · no data persistence |
| Art. 32 | Security of processing | Confidential VM · Trusted Launch · Zero Trust |
| Art. 30 | Records of processing | Azure Monitor audit trail · Log Analytics |

## ISO 27001:2022

| Control | Description | Implementation |
|---|---|---|
| A.8.24 | Use of cryptography | RSA 4096-bit · Key Vault · automatic rotation |
| A.8.9 | Configuration management | Terraform IaC · immutable infrastructure |
| A.8.15 | Logging | Azure Monitor · diagnostic settings |
| A.5.15 | Access control | RBAC · Managed Identity · least-privilege |
| A.8.6 | Capacity management | Confidential VM scaling · Key Vault throttling limits |
