param(
    [string]$PackagePath = "build/windows/x64/runner/Release/wishi.msix",
    [string]$ReportPath = "build/wack/wishi-wack-report.xml"
)

$ErrorActionPreference = "Stop"

$principal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "WACK requires an elevated PowerShell session (Run as administrator)."
}

$workspaceRoot = Split-Path -Parent $PSScriptRoot
$resolvedPackage = [IO.Path]::GetFullPath((Join-Path $workspaceRoot $PackagePath))
$resolvedReport = [IO.Path]::GetFullPath((Join-Path $workspaceRoot $ReportPath))
$appCert = Join-Path ${env:ProgramFiles(x86)} "Windows Kits/10/App Certification Kit/appcert.exe"

if (-not (Test-Path -LiteralPath $appCert -PathType Leaf)) {
    throw "Windows App Certification Kit was not found at: $appCert"
}
if (-not (Test-Path -LiteralPath $resolvedPackage -PathType Leaf)) {
    throw "Store package was not found at: $resolvedPackage"
}

$reportDirectory = Split-Path -Parent $resolvedReport
New-Item -ItemType Directory -Force -Path $reportDirectory | Out-Null

& $appCert reset
if ($LASTEXITCODE -ne 0) {
    throw "WACK reset failed with exit code $LASTEXITCODE."
}

& $appCert test -appxpackagepath $resolvedPackage -reportoutputpath $resolvedReport
if ($LASTEXITCODE -ne 0) {
    throw "WACK failed with exit code $LASTEXITCODE. Report: $resolvedReport"
}

Write-Host "WACK completed. Report: $resolvedReport"
