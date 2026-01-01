# Prowler-K8s-AutoInstall.ps1
param(
    [string]$Namespace = "prowler-ns",
    [string]$JobName = "prowler",  # Matches the official prowler/kubernetes/job.yaml
    [switch]$NoCleanup,
    [string]$OutputDir = ".\prowler-reports"
)

Write-Host "--- Starting Prowler Kubernetes deployment ---" -ForegroundColor Green

# 1. Namespace Setup
kubectl create namespace $Namespace --dry-run=client -o yaml | kubectl apply -f -

# 2. Deploy RBAC & Job
$rbacFiles = @(
    "https://raw.githubusercontent.com/prowler-cloud/prowler/master/kubernetes/prowler-sa.yaml",
    "https://raw.githubusercontent.com/prowler-cloud/prowler/master/kubernetes/prowler-role.yaml",
    "https://raw.githubusercontent.com/prowler-cloud/prowler/master/kubernetes/prowler-rolebinding.yaml",
    "https://raw.githubusercontent.com/prowler-cloud/prowler/master/kubernetes/job.yaml"
)

foreach ($file in $rbacFiles) {
    kubectl apply -f $file -n $Namespace
}

# 3. Wait and find the Pod (Dynamic Discovery)
Write-Host "Waiting for pod to be created..." -ForegroundColor Yellow
$podName = ""
$retry = 0
while (-not $podName -and $retry -lt 12) {
    # We search by label 'job-name' which K8s automatically adds to pods created by jobs
    $podName = kubectl get pods -n $Namespace --selector=job-name=$JobName -o jsonpath='{.items[0].metadata.name}' 2>$null
    if (-not $podName) { Start-Sleep -Seconds 5; $retry++ }
}

if (-not $podName) {
    Write-Host "Critical Error: Could not find pod for job '$JobName'." -ForegroundColor Red
    exit 1
}

# 4. Status Check & Logs
$status = kubectl get pod $podName -n $Namespace -o jsonpath='{.status.phase}'
Write-Host "Pod '$podName' is in phase: $status" -ForegroundColor Cyan

# Even if completed, we can still get logs
Write-Host "Fetching logs..." -ForegroundColor Green
kubectl logs $podName -n $Namespace

# 5. Report Extraction (The ISO Evidence)
if ($status -eq "Succeeded" -or $status -eq "Running") {
    if (-not (Test-Path $OutputDir)) { New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null }
    
    Write-Host "Attempting to extract reports (Evidence for ISO 27001)..." -ForegroundColor Cyan
    # Note: 'kubectl cp' works on Completed pods as long as they aren't deleted!
    kubectl cp "$Namespace/${podName}:/output" $OutputDir 2>$null
    Write-Host "Reports saved to $OutputDir" -ForegroundColor Green
}

if (-not $NoCleanup) {
    Write-Host "`nCleanup (Run to reset): kubectl delete ns $Namespace" -ForegroundColor Magenta
}