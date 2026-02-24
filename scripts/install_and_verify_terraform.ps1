$ErrorActionPreference = "Stop"

Write-Host "==> Checking if Terraform is installed..."
if (Get-Command terraform -ErrorAction SilentlyContinue) {
    Write-Host "Terraform is already installed."
    terraform version
} else {
    Write-Host "==> Installing Terraform..."
    try {
        # Using winget to install terraform cleanly on Windows
        winget install Hashicorp.Terraform -e --accept-source-agreements --accept-package-agreements --silent
        
        # Refresh the current PowerShell session's PATH environment variable
        $env:PATH = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
        
        Write-Host "Terraform installation complete."
        terraform version
    } catch {
        Write-Host "Failed to install using winget. Please download Terraform manually from https://developer.hashicorp.com/terraform/install" -ForegroundColor Red
        exit 1
    }
}

Write-Host "`n==> Initializing Terraform (Backend Disabled)..."
# $PSScriptRoot gets the path of the directory where this script is located (scripts/)
Set-Location -Path "$PSScriptRoot\..\terraform"

# Initialize terraform without setting up remote backends, just enough for validation
terraform init -backend=false

Write-Host "`n==> Validating Terraform Configuration..."
terraform validate

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n[SUCCESS] Terraform configuration is valid!" -ForegroundColor Green
} else {
    Write-Host "`n[ERROR] Terraform configuration validation failed." -ForegroundColor Red
}

Write-Host "`n==> Formatting Terraform files..."
terraform fmt

# Return to script directory
Set-Location -Path $PSScriptRoot
