# ============================================================
# Runs the gemini-java container with mounted projects and
# host credentials (to avoid logging in every time).
#
# Prerequisites:
#   1. Built image: docker build -t gemini-java -f .gemini\sandbox.Dockerfile .
#   2. One-time login on host: gemini  (Login with Google)
# ============================================================

$ErrorActionPreference = "Stop"

# --- Host paths - UPDATE according to your needs ---
$ATeamPath        = "C:\Projects\a-team"
$SpProdPath       = "C:\Projects\sp-prod"
$SpMetGlobalPath  = "C:\Projects\sp-met-global"
$SpCorePath       = "C:\Projects\sp-core"
$GeminiHomePath   = "$env:USERPROFILE\.gemini"
$ImageName        = "gemini-java"

# --- Quick validation to avoid unreadable Docker errors ---
$pathsToCheck = @($ATeamPath, $SpProdPath, $SpMetGlobalPath, $SpCorePath, $GeminiHomePath)
foreach ($p in $pathsToCheck) {
    if (-not (Test-Path $p)) {
        Write-Warning "Path does not exist: $p (check variables at the top of the script)"
    }
}

# --- Load environment variables from .env if present ---
$EnvFileArg = @()
$EnvFilePath = "${ATeamPath}\.env"
if (Test-Path $EnvFilePath) {
    Write-Host "Loading environment variables from $EnvFilePath..." -ForegroundColor Green
    $EnvFileArg = @("--env-file", $EnvFilePath)
}

Write-Host "Starting container '$ImageName'..." -ForegroundColor Cyan

docker run -it --rm `
  @EnvFileArg `
  -v "${ATeamPath}:/workspace/a-team" `
  -v "${SpProdPath}:/workspace/sp-prod" `
  -v "${SpMetGlobalPath}:/workspace/sp-met-global" `
  -v "${SpCorePath}:/workspace/sp-core:ro" `
  -v "${GeminiHomePath}:/home/node-user/.gemini" `
  -w /workspace/a-team `
  $ImageName gemini
