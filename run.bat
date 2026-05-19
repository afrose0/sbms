@echo off
setlocal EnableExtensions

set "ROOT=%~dp0"
if "%ROOT:~-1%"=="\" set "ROOT=%ROOT:~0,-1%"

set "RUNTIME_DIR=%ROOT%\.runtime"
set "FRONTEND_DIR=%ROOT%\frontend"
set "BACKEND_DIR=%ROOT%\backend"
set "FRONTEND_PID=%RUNTIME_DIR%\frontend.pid"
set "BACKEND_PID=%RUNTIME_DIR%\backend.pid"
set "FRONTEND_LOG=%FRONTEND_DIR%\frontend.log"
set "FRONTEND_ERR=%FRONTEND_DIR%\frontend.err.log"
set "BACKEND_LOG=%BACKEND_DIR%\backend.log"
set "BACKEND_ERR=%BACKEND_DIR%\backend.err.log"

if not exist "%RUNTIME_DIR%" mkdir "%RUNTIME_DIR%"

call :stop_from_pid "%FRONTEND_PID%" "frontend"
call :stop_from_pid "%BACKEND_PID%" "backend"

if not exist "%FRONTEND_DIR%\node_modules" (
  echo Installing frontend dependencies...
  pushd "%FRONTEND_DIR%" || exit /b 1
  call npm.cmd install
  if errorlevel 1 (
    popd
    exit /b 1
  )
  popd
)

echo Starting React frontend...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$p = Start-Process -FilePath 'npm.cmd' -ArgumentList @('run','dev','--','--host','0.0.0.0','--port','5173') -WorkingDirectory $env:FRONTEND_DIR -RedirectStandardOutput $env:FRONTEND_LOG -RedirectStandardError $env:FRONTEND_ERR -WindowStyle Hidden -PassThru; $p.Id" > "%FRONTEND_PID%"
if errorlevel 1 exit /b 1

timeout /t 3 /nobreak > nul

set "MAVEN_CMD="
if exist "%BACKEND_DIR%\mvnw.cmd" (
  set "MAVEN_CMD=%BACKEND_DIR%\mvnw.cmd"
) else (
  where mvn.cmd > nul 2> nul
  if not errorlevel 1 set "MAVEN_CMD=mvn.cmd"
)

if not defined MAVEN_CMD (
  where mvn > nul 2> nul
  if not errorlevel 1 set "MAVEN_CMD=mvn"
)

if not defined MAVEN_CMD (
  echo Maven was not found. Install Maven and make sure mvn.cmd is on PATH, or add a Maven wrapper to backend.
  exit /b 1
)

echo Starting Spring Boot backend...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$p = Start-Process -FilePath $env:MAVEN_CMD -ArgumentList @('spring-boot:run') -WorkingDirectory $env:BACKEND_DIR -RedirectStandardOutput $env:BACKEND_LOG -RedirectStandardError $env:BACKEND_ERR -WindowStyle Hidden -PassThru; $p.Id" > "%BACKEND_PID%"
if errorlevel 1 exit /b 1

echo.
echo SBMS started.
echo Frontend: http://localhost:5173
echo Backend:  http://localhost:8080
echo.
echo Logs:
echo   %FRONTEND_LOG%
echo   %BACKEND_LOG%
echo.
echo Use .\shutdown.bat to stop both services.
exit /b 0

:stop_from_pid
set "PID_FILE=%~1"
set "PROCESS_NAME=%~2"
if not exist "%PID_FILE%" exit /b 0

set "EXISTING_PID="
set /p EXISTING_PID=<"%PID_FILE%"
if defined EXISTING_PID (
  tasklist /FI "PID eq %EXISTING_PID%" | findstr /R /C:"[ ]%EXISTING_PID%[ ]" > nul
  if not errorlevel 1 (
    echo Stopping existing %PROCESS_NAME% process with PID %EXISTING_PID%...
    taskkill /PID %EXISTING_PID% /T /F > nul 2> nul
    timeout /t 1 /nobreak > nul
  )
)
del /F /Q "%PID_FILE%" > nul 2> nul
exit /b 0
