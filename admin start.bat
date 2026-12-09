@echo off

:: Start Jekyll website
start "Jekyll" cmd /k "cd /d C:\Users\lethu\Desktop\site\juleslethuaut.github.io && bundle exec jekyll serve"

:: Open main website after startup
start "" cmd /c "timeout /t 5 >nul & start http://127.0.0.1:4000/"

:: Start admin panel
start "Vippy Admin" cmd /k "cd /d C:\Users\lethu\Desktop\site\juleslethuaut.github.io\vippy-admin && npm.cmd start"

:: Open admin panel after startup
start "" cmd /c "timeout /t 5 >nul & start http://localhost:3080/vippy"

exit