#!/usr/bin/env sh
set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
export SBMS_ROOT="$ROOT_DIR"

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command - <<'PS'
$ErrorActionPreference = "Stop"

$Root = $env:SBMS_ROOT
$RuntimeDir = Join-Path $Root ".runtime"
$FrontendPid = Join-Path $RuntimeDir "frontend.pid"
$BackendPid = Join-Path $RuntimeDir "backend.pid"

function Stop-FromPidFile {
  param([string]$PidFile, [string]$Name)

  if (!(Test-Path $PidFile)) {
    Write-Host "No saved $Name PID found."
    return
  }

  $SavedPid = Get-Content $PidFile -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($SavedPid -and (Get-Process -Id $SavedPid -ErrorAction SilentlyContinue)) {
    Write-Host "Stopping $Name process with PID $SavedPid..."
    Stop-ProcessTree $SavedPid
  } else {
    Write-Host "$Name process is not running."
  }

  Remove-Item $PidFile -Force -ErrorAction SilentlyContinue
}

function Stop-ProcessTree {
  param([int]$ProcessId)

  Get-CimInstance Win32_Process -Filter "ParentProcessId = $ProcessId" -ErrorAction SilentlyContinue | ForEach-Object {
    Stop-ProcessTree $_.ProcessId
  }

  Stop-Process -Id $ProcessId -Force -ErrorAction SilentlyContinue
}

Stop-FromPidFile $BackendPid "backend"
Stop-FromPidFile $FrontendPid "frontend"

Write-Host "Shutdown complete."
PS
