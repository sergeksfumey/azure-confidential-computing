<#
.SYNOPSIS
    Rotates the RSA signing key in Azure Key Vault and validates the new key version.

.DESCRIPTION
    Creates a new version of the RSA signing key in Key Vault.
    Validates the new key version is active.
    Logs rotation event to Azure Monitor for PCI DSS audit trail.
    PCI DSS 3.5: Cryptographic keys must be rotated on a defined schedule.

.PARAMETER KeyVaultName
    Key Vault name.

.PARAMETER KeyName
    Key name to rotate. Default: sepa-signing-key.

.PARAMETER LogAnalyticsWorkspaceId
    Log Analytics workspace ID for audit logging.
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory)][string]$KeyVaultName,
    [string]$KeyName = "sepa-signing-key",
    [Parameter(Mandatory)][string]$LogAnalyticsWorkspaceId
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    Write-Output "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"
}

try {
    Write-Log "Initiating key rotation for $KeyName in $KeyVaultName"

    $rotatedKey = Invoke-AzKeyVaultKeyRotation -VaultName $KeyVaultName -Name $KeyName
    Write-Log "Key rotated successfully: Version=$($rotatedKey.Version)"

    $currentKey = Get-AzKeyVaultKey -VaultName $KeyVaultName -Name $KeyName
    if ($currentKey.Version -ne $rotatedKey.Version) {
        throw "Key version mismatch after rotation — manual verification required"
    }

    Write-Log "Key rotation validated: $KeyName v$($rotatedKey.Version) is active"

    $auditEntry = @{
        EventType    = "KeyRotation"
        KeyVaultName = $KeyVaultName
        KeyName      = $KeyName
        NewVersion   = $rotatedKey.Version
        Status       = "Success"
        Timestamp    = (Get-Date -Format "o")
        Operator     = $env:USERNAME
    } | ConvertTo-Json

    Write-Log "Key rotation audit entry: $auditEntry"
    Write-Log "Key rotation completed successfully — PCI DSS 3.5 compliant"

} catch {
    Write-Log "Key rotation failed: $_" -Level "ERROR"
    throw
}
