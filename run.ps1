$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$RuntimeDir = Join-Path $Root ".runtime"
$FrontendDir = Join-Path $Root "frontend"
$BackendDir = Join-Path $Root "backend"
$FrontendPid = Join-Path $RuntimeDir "frontend.pid"
$BackendPid = Join-Path $RuntimeDir "backend.pid"
$FrontendLog = Join-Path $FrontendDir "frontend.log"
$FrontendErr = Join-Path $FrontendDir "frontend.err.log"
$BackendLog = Join-Path $BackendDir "backend.log"
$BackendErr = Join-Path $BackendDir "backend.err.log"

New-Item -ItemType Directory -Force -Path $RuntimeDir | Out-Null

function Stop-ProcessTree {
  param([int]$ProcessId)

  Get-CimInstance Win32_Process -Filter "ParentProcessId = $ProcessId" -ErrorAction SilentlyContinue | ForEach-Object {
    Stop-ProcessTree $_.ProcessId
  }

  Stop-Process -Id $ProcessId -Force -ErrorAction SilentlyContinue
}

function Stop-FromPidFile {
  param([string]$PidFile, [string]$Name)

  if (!(Test-Path $PidFile)) {
    return
  }

  $ExistingPid = Get-Content $PidFile -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($ExistingPid -and (Get-Process -Id $ExistingPid -ErrorAction SilentlyContinue)) {
    Write-Host "Stopping existing $Name process with PID $ExistingPid..."
    Stop-ProcessTree $ExistingPid
    Start-Sleep -Seconds 1
  }

  Remove-Item $PidFile -Force -ErrorAction SilentlyContinue
}

Stop-FromPidFile $FrontendPid "frontend"
Stop-FromPidFile $BackendPid "backend"

if (!(Test-Path (Join-Path $FrontendDir "node_modules"))) {
  Write-Host "Installing frontend dependencies..."
  Push-Location $FrontendDir
  try {
    & npm.cmd install
  } finally {
    Pop-Location
  }
}

Write-Host "Starting React frontend..."
$Frontend = Start-Process `
  -FilePath "npm.cmd" `
  -ArgumentList @("run", "dev", "--", "--host", "0.0.0.0", "--port", "5173") `
  -WorkingDirectory $FrontendDir `
  -RedirectStandardOutput $FrontendLog `
  -RedirectStandardError $FrontendErr `
  -WindowStyle Hidden `
  -PassThru
$Frontend.Id | Set-Content $FrontendPid

Start-Sleep -Seconds 3

$MavenCommand = $null
$MavenWrapper = Join-Path $BackendDir "mvnw.cmd"
if (Test-Path $MavenWrapper) {
  $MavenCommand = $MavenWrapper
} elseif (Get-Command "mvn.cmd" -ErrorAction SilentlyContinue) {
  $MavenCommand = "mvn.cmd"
} elseif (Get-Command "mvn" -ErrorAction SilentlyContinue) {
  $MavenCommand = "mvn"
}

if (!$MavenCommand) {
  throw "Maven was not found. Install Maven and make sure mvn.cmd is on PATH, or add a Maven wrapper to backend."
}

Write-Host "Starting Spring Boot backend..."
$Backend = Start-Process `
  -FilePath $MavenCommand `
  -ArgumentList @("spring-boot:run") `
  -WorkingDirectory $BackendDir `
  -RedirectStandardOutput $BackendLog `
  -RedirectStandardError $BackendErr `
  -WindowStyle Hidden `
  -PassThru
$Backend.Id | Set-Content $BackendPid

Write-Host ""
Write-Host "SBMS started."
Write-Host "Frontend: http://localhost:5173"
Write-Host "Backend:  http://localhost:8080"
Write-Host ""
Write-Host "Logs:"
Write-Host "  $FrontendLog"
Write-Host "  $BackendLog"
Write-Host ""
Write-Host "Use .\shutdown.bat or powershell -ExecutionPolicy Bypass -File .\shutdown.ps1 to stop both services."
