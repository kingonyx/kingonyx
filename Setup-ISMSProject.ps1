# Update-ISMSStructure.ps1
$basePath = "C:\Users\amstj\iso27001-stack"

# Define the comprehensive directory list
$directories = @(
    "docs\governance",
    "docs\risk",
    "docs\compliance\findings",
    "prowler-reports",
    "scripts",
    "k8s\lab-setup",
    "k8s\prowler",
    "k8s\mkdocs"
)

Write-Host "--- Updating ISMS Project Structure ---" -ForegroundColor Green

foreach ($dir in $directories) {
    $path = Join-Path $basePath $dir
    if (!(Test-Path $path)) {
        New-Item -ItemType Directory -Path $path -Force | Out-Null
        Write-Host "[+] Created Folder: $dir" -ForegroundColor Cyan
    }
}

# Add placeholder files for the pentesting lab
$kaliPath = "$basePath\k8s\lab-setup\kali-linux.yaml"
if (!(Test-Path $kaliPath)) {
    New-Item -ItemType File -Path $kaliPath | Out-Null
    Write-Host "[+] Created Placeholder: k8s\lab-setup\kali-linux.yaml" -ForegroundColor Green
}

Write-Host "`nStructure update complete for Adrian St. John's ISO 27001 Lab." -ForegroundColor Yellow