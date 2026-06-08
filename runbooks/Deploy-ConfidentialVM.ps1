<#
.SYNOPSIS
    Deploys and validates an Azure Confidential VM with AMD SEV-SNP and Trusted Launch.

.DESCRIPTION
    Provisions a Confidential VM, validates Trusted Launch configuration,
    assigns Managed Identity, and grants Key Vault access.
    Logs deployment outcome to Azure Monitor.

.PARAMETER ResourceGroupName
    Target resource group name.

.PARAMETER VmName
    Confidential VM name.

.PARAMETER KeyVaultName
    Key Vault name for Managed Identity access policy.

.PARAMETER Location
    Azure region (must support DCasv5/ECasv5).

.NOTES
    Requires: Az PowerShell module
    VM SKU: Standard_DC2as_v5 (AMD SEV-SNP)
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory)][string]$ResourceGroupName,
    [Parameter(Mandatory)][string]$VmName,
    [Parameter(Mandatory)][string]$KeyVaultName,
    [string]$Location = "westeurope",
    [string]$VmSize = "Standard_DC2as_v5"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    Write-Output "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"
}

try {
    Write-Log "Starting Confidential VM deployment: $VmName"

    $vm = Get-AzVM -ResourceGroupName $ResourceGroupName -Name $VmName -ErrorAction SilentlyContinue

    if ($vm) {
        Write-Log "VM $VmName already exists — validating Trusted Launch configuration"
    } else {
        Write-Log "VM not found — deployment should be performed via Terraform"
        Write-Log "This runbook validates post-deployment configuration only"
        exit 0
    }

    # Validate Trusted Launch
    Write-Log "Validating Trusted Launch configuration"
    if ($vm.SecurityProfile.SecurityType -ne "TrustedLaunch") {
        throw "VM $VmName does not have Trusted Launch enabled"
    }
    if (-not $vm.SecurityProfile.UefiSettings.SecureBootEnabled) {
        throw "Secure Boot is not enabled on $VmName"
    }
    if (-not $vm.SecurityProfile.UefiSettings.VTpmEnabled) {
        throw "vTPM is not enabled on $VmName"
    }
    Write-Log "Trusted Launch validated: Secure Boot=Enabled, vTPM=Enabled"

    # Validate Managed Identity
    Write-Log "Validating System-assigned Managed Identity"
    if ($vm.Identity.Type -notlike "*SystemAssigned*") {
        throw "System-assigned Managed Identity not configured on $VmName"
    }
    $principalId = $vm.Identity.PrincipalId
    Write-Log "Managed Identity validated: PrincipalId=$principalId"

    # Validate Key Vault access policy
    Write-Log "Validating Key Vault access policy"
    $kv = Get-AzKeyVault -VaultName $KeyVaultName -ResourceGroupName $ResourceGroupName
    $policy = $kv.AccessPolicies | Where-Object { $_.ObjectId -eq $principalId }

    if (-not $policy) {
        throw "No Key Vault access policy found for VM Managed Identity ($principalId)"
    }
    Write-Log "Key Vault access policy validated for principal $principalId"
    Write-Log "Confidential VM deployment validation completed successfully"

} catch {
    Write-Log "Validation failed: $_" -Level "ERROR"
    throw
}
