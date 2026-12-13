param(
    [switch]$SkipTests,
    [switch]$RunWack
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$workspaceRoot = Split-Path -Parent $PSScriptRoot
$packageRelativePath = "build/windows/x64/runner/Release/gachy.msix"
$packagePath = Join-Path $workspaceRoot $packageRelativePath
$checksumPath = "$packagePath.sha256"

function Invoke-ExternalCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Label,
        [Parameter(Mandatory = $true)]
        [string]$Executable,
        [Parameter(Mandatory = $true)]
        [string[]]$CommandArguments
    )

    Write-Host "`n==> $Label" -ForegroundColor Cyan
    & $Executable @CommandArguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Label failed with exit code $LASTEXITCODE."
    }
}

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "Flutter was not found in PATH."
}
if (-not (Get-Command dart -ErrorAction SilentlyContinue)) {
    throw "Dart was not found in PATH."
}

Push-Location $workspaceRoot
try {
    $pendingChanges = git status --porcelain
    if ($LASTEXITCODE -ne 0) {
        throw "Unable to inspect the Git working tree."
    }
    if ($pendingChanges) {
        Write-Warning "The working tree has uncommitted changes. The MSIX will contain the current files."
    }

    # A Store package must never reuse Debug or stale Flutter artifacts.
    Invoke-ExternalCommand "Cleaning previous Flutter build" "flutter" @("clean")
    Invoke-ExternalCommand "Resolving dependencies" "flutter" @("pub", "get")
    Invoke-ExternalCommand "Generating localizations" "flutter" @("gen-l10n")
    Invoke-ExternalCommand "Running static analysis" "flutter" @("analyze")

    if (-not $SkipTests) {
        Invoke-ExternalCommand "Running automated tests" "flutter" @("test")
    }

    # msix:create performs the Windows Release build itself. Remove only its
    # previous outputs first, otherwise an old MSIX in the Release directory
    # can be included inside the next package and inflate it recursively.
    if (Test-Path -LiteralPath $packagePath -PathType Leaf) {
        Remove-Item -LiteralPath $packagePath -Force
    }
    if (Test-Path -LiteralPath $checksumPath -PathType Leaf) {
        Remove-Item -LiteralPath $checksumPath -Force
    }

    Invoke-ExternalCommand "Creating Partner Center MSIX" "dart" @(
        "run",
        "msix:create",
        "--store"
    )

    if (-not (Test-Path -LiteralPath $packagePath -PathType Leaf)) {
        throw "The expected MSIX was not created at: $packagePath"
    }

    $package = Get-Item -LiteralPath $packagePath
    $checksum = Get-FileHash -LiteralPath $packagePath -Algorithm SHA256
    Set-Content -LiteralPath $checksumPath -Value "$($checksum.Hash)  $($package.Name)" -Encoding ascii

    if ($RunWack) {
        Write-Host "`n==> Running Windows App Certification Kit" -ForegroundColor Cyan
        & (Join-Path $PSScriptRoot "run_wack.ps1") -PackagePath $packageRelativePath
        if ($LASTEXITCODE -ne 0) {
            throw "Windows App Certification Kit failed with exit code $LASTEXITCODE."
        }
    }

    Write-Host "`nStore package ready" -ForegroundColor Green
    Write-Host "MSIX:   $packagePath"
    Write-Host "Size:   $($package.Length) bytes"
    Write-Host "SHA256: $($checksum.Hash)"
    Write-Host "Hash:   $checksumPath"
    if (-not $RunWack) {
        Write-Host "WACK:   Not run. Add -RunWack from an elevated PowerShell session."
    }
}
finally {
    Pop-Location
}
