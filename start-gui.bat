@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1

set "OAS_GUI_PYTHON=.venv\Scripts\python.exe"
if not exist "%OAS_GUI_PYTHON%" (
    echo Project Python was not found: "%CD%\%OAS_GUI_PYTHON%"
    pause
    popd
    exit /b 1
)

"%OAS_GUI_PYTHON%" -X utf8 gui.py %*
set "OAS_GUI_EXIT_CODE=%errorlevel%"
if not "%OAS_GUI_EXIT_CODE%"=="0" (
    echo(
    echo OAS GUI exited with code %OAS_GUI_EXIT_CODE%.
    pause
)

popd
exit /b %OAS_GUI_EXIT_CODE%
