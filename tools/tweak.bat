@echo off
rem No arguments  -> interactive menu (windows for numbers).
rem With arguments -> one-shot tweak, e.g. tools\tweak.bat --scale 0.8
setlocal
set "PY=K:\preloud\casual-preloader\python.exe"
if not exist "%PY%" set "PY=python"
if "%~1"=="" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tweak_menu.ps1"
  endlocal
  exit /b
)
"%PY%" "%~dp0tweak_beam.py" --dir "%~dp0..\particles" %*
if errorlevel 1 pause
endlocal
