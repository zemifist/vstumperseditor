@echo off
setlocal
cd /d "%~dp0"

copy /Y "VStumpers.html" "index.html" >nul
if errorlevel 1 (
  echo [sync] copy failed
  exit /b 1
)

git add index.html
git diff --cached --quiet
if not errorlevel 1 (
  echo [sync] no change
  exit /b 0
)

for /f "tokens=1-3 delims=/- " %%a in ("%DATE%") do set "d=%%c-%%b-%%a"
git commit -m "sync %d% %TIME%" --quiet
if errorlevel 1 (
  echo [sync] commit failed
  exit /b 1
)

git push --quiet
if errorlevel 1 (
  echo [sync] push failed
  exit /b 1
)

echo [sync] pushed %TIME%
