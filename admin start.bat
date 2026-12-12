@echo off
setlocal EnableExtensions

:: Locate the repository root from this BAT file.
set "ROOT=%~dp0"
if exist "%ROOT%Gemfile" goto :root_found
for %%I in ("%ROOT%..") do set "ROOT=%%~fI\"
if exist "%ROOT%Gemfile" goto :root_found

echo ERROR: Could not find Gemfile beside this BAT file or one folder above it.
echo BAT location: %~dp0
pause
exit /b 1

:root_found
if not exist "%ROOT%vippy-admin\package.json" (
    echo ERROR: Could not find "%ROOT%vippy-admin\package.json".
    echo Check that the vippy-admin folder is inside the project root.
    pause
    exit /b 1
)

where.exe curl.exe >nul 2>&1
if errorlevel 1 (
    echo ERROR: curl.exe was not found. It is normally included with Windows 10 and 11.
    pause
    exit /b 1
)

:: Start both servers in separate, correctly located terminal windows.
start "Jekyll" /D "%ROOT%" cmd.exe /k "bundle exec jekyll serve"
start "Vippy Admin" /D "%ROOT%vippy-admin" cmd.exe /k "npm.cmd start"

:: Open each page only after its server responds over HTTP.
echo Waiting for the Jekyll website on port 4000...
call :wait_for_url "http://127.0.0.1:4000/"
if errorlevel 1 (
    echo ERROR: Jekyll did not respond within 90 seconds. Check the Jekyll terminal.
    pause
    exit /b 1
)
start "" "http://127.0.0.1:4000/"

echo Waiting for Vippy Admin on port 3080...
call :wait_for_url "http://127.0.0.1:3080/vippy"
if errorlevel 1 (
    echo ERROR: Vippy Admin did not respond within 90 seconds. Check the Vippy Admin terminal.
    pause
    exit /b 1
)
start "" "http://127.0.0.1:3080/vippy"

echo Both pages have been sent to your default browser.
timeout /t 2 /nobreak >nul
exit /b 0

:wait_for_url
set "CHECK_URL=%~1"
for /L %%N in (1,1,90) do (
    curl.exe --silent --show-error --output NUL --connect-timeout 1 --max-time 2 "%CHECK_URL%" >nul 2>&1
    if not errorlevel 1 exit /b 0
    timeout /t 1 /nobreak >nul
)
exit /b 1
