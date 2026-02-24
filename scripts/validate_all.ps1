$ErrorActionPreference = "Stop"

Write-Host "==> Checking dependencies..."

function Install-WingetPackage {
    param (
        [string]$PackageId,
        [string]$CommandName
    )
    if (Get-Command $CommandName -ErrorAction SilentlyContinue) {
        Write-Host "$CommandName is already installed."
    }
    else {
        Write-Host "Installing $PackageId..."
        winget install $PackageId -e --accept-source-agreements --accept-package-agreements --silent
    }
}

Install-WingetPackage -PackageId "Hashicorp.Terraform" -CommandName "terraform"
Install-WingetPackage -PackageId "Hashicorp.Consul" -CommandName "consul"
Install-WingetPackage -PackageId "Hashicorp.Nomad" -CommandName "nomad"

# Refresh PATH
$env:PATH = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")

Write-Host "`n=============================================="
Write-Host "1. Validating Terraform Configuration"
Write-Host "=============================================="
Set-Location -Path "$PSScriptRoot\..\terraform"
try {
    terraform init -backend=false | Out-Null
    terraform validate
    if ($LASTEXITCODE -ne 0) { throw "Terraform validation failed." }
    Write-Host "[SUCCESS] Terraform configuration is valid!" -ForegroundColor Green
}
catch {
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=============================================="
Write-Host "2. Validating Consul Configurations"
Write-Host "=============================================="
Set-Location -Path "$PSScriptRoot\..\consul"
try {
    consul validate server.json
    if ($LASTEXITCODE -ne 0) { throw "Consul server.json validation failed." }
    Write-Host "[SUCCESS] Consul server.json is valid!" -ForegroundColor Green

    consul validate client.json
    if ($LASTEXITCODE -ne 0) { throw "Consul client.json validation failed." }
    Write-Host "[SUCCESS] Consul client.json is valid!" -ForegroundColor Green
}
catch {
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=============================================="
Write-Host "3. Validating Nomad Jobs"
Write-Host "=============================================="
Set-Location -Path "$PSScriptRoot\..\nomad"
try {
    nomad job validate payment-api.nomad
    if ($LASTEXITCODE -ne 0) { throw "Nomad payment-api.nomad validation failed." }
    Write-Host "[SUCCESS] Nomad payment-api.nomad is valid!" -ForegroundColor Green
}
catch {
    # If the user does not have a running Nomad server, 'nomad job validate' might fail trying to reach it depending on the version. 
    # Just in case, if it fails, we will catch it. Sometimes offline validation works.
    Write-Host "[WARNING/ERROR] Nomad validation: $($_.Exception.Message)" -ForegroundColor Yellow
}

Set-Location -Path "$PSScriptRoot\.."
Write-Host "`n[DONE] Overall validation script execution completed."
