@echo off
setlocal EnableExtensions DisableDelayedExpansion

if defined OAS_GUI_HIDDEN_ARG_COUNT goto launch
start "" "%SystemRoot%\System32\wscript.exe" //nologo "%~dp0start-gui.vbs" %*
exit /b %errorlevel%

:launch
pushd "%~dp0" || exit /b 1

set "OAS_GUI_PYTHON=.venv\Scripts\python.exe"
if not exist "log" mkdir "log"
"%OAS_GUI_PYTHON%" -X utf8 gui.py >nul 2>>"log\gui-launcher.txt"
set "OAS_GUI_EXIT_CODE=%errorlevel%"
popd
exit /b %OAS_GUI_EXIT_CODE%
