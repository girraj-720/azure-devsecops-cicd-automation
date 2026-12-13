<#
.SYNOPSIS
    Generates a deployment/drift report and optionally sends a Teams/Slack webhook notification on failure or drift.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Environment,

    [Parameter(Mandatory = $true)]
    [string]$Status,

    [string]$SummaryFile = '',
    [string]$WebhookUrl = $env:DEPLOYMENT_WEBHOOK_URL,
    [string]$ReportDir = 'reports'
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -Path $ReportDir)) {
    New-Item -ItemType Directory -Path $ReportDir -Force | Out-Null
}

$timestamp = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
$reportPath = Join-Path $ReportDir "deployment-$Environment.md"

$summarySnippet = if ($SummaryFile -and (Test-Path $SummaryFile)) {
    (Get-Content -Path $SummaryFile -TotalCount 40) -join "`n"
} else {
    "No plan output file supplied."
}

$markdown = @"
# CI/CD Deployment Report

- **Environment:** $Environment
- **Status:** $Status
- **Timestamp (UTC):** $timestamp

## Plan / Execution Snippet
``````text
$summarySnippet
``````
"@

Set-Content -Path $reportPath -Value $markdown -Encoding UTF8
Write-Host "Deployment report written to $reportPath"

if ($WebhookUrl -and ($Status -match 'Failed|DRIFT_DETECTED|failure')) {
    $payload = @{
        text = "[$Status] Azure DevSecOps Pipeline alert for environment '$Environment' at $timestamp."
    } | ConvertTo-Json

    Invoke-RestMethod -Uri $WebhookUrl -Method Post -ContentType 'application/json' -Body $payload | Out-Null
    Write-Host "Notification delivered to webhook."
}
