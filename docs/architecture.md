# Architecture Notes — Azure Confidential Computing

## Confidential VM Configuration

- **VM Series:** DCasv5 (AMD SEV-SNP) — Standard_DC2as_v5 minimum
- **OS Image:** Ubuntu 22.04 LTS Confidential VM (Canonical)
- **Memory encryption:** Hardware-enforced via AMD SEV-SNP — memory inaccessible to hypervisor
- **Trusted Launch:** Secure Boot + vTPM enabled — validates firmware → OS → application chain
- **Identity:** System-assigned Managed Identity — no credential management required

## Key Vault Design

- **SKU:** Premium (hardware-backed HSM for production)
- **Network access:** Private endpoint only — public access disabled
- **Key type:** RSA 4096-bit signing key
- **Key operations:** Sign and Verify only — no export permitted
- **Rotation:** Automatic rotation policy — 30 days before expiry, 1-year lifetime
- **Audit:** All operations logged to Log Analytics via diagnostic settings
- **Purge protection:** Enabled — 90-day soft delete retention

## Network Architecture

- **Confidential compute subnet:** Isolated subnet with restrictive NSG
- **Inbound:** HTTPS (443) from Azure Firewall only — all other traffic denied
- **Outbound:** Azure Key Vault (443) + Azure Monitor (443) only — all other traffic denied
- **Private endpoint:** Key Vault accessible only via private endpoint within VNet
- **No public IP** on Confidential VM

## Signing Operation Flow

1. SEPA client sends HTTPS request to Azure Firewall
2. Firewall routes to NSG → Confidential VM
3. Flask microservice receives transaction payload
4. Microservice authenticates to Key Vault via Managed Identity (no credentials)
5. Key Vault performs RSA signing within its own boundary — private key never leaves KV
6. Signed payload returned to microservice → client over TLS
7. Full operation logged to Azure Monitor

## Compliance Notes

- PCI DSS 3.5 (key management): RSA 4096-bit, automatic rotation, audit log
- PCI DSS 10.2 (audit trail): All Key Vault operations → Log Analytics
- GDPR Art. 25 (privacy by design): Hardware isolation, private endpoints, no data persistence
- GDPR Art. 32 (security of processing): AMD SEV-SNP, Trusted Launch, Zero Trust networking
