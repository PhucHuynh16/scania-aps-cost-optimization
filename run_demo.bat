@echo off
setlocal DisableDelayedExpansion
pushd "%~dp0" || exit /b 1

set "DEMO_PYTHON=.venv\Scripts\python.exe"
set "DEMO_LOCK=configs\scania\phase2_requirements.lock.txt"
set "PYTHONHOME="
set "PYTHONPATH="
set "PYTHONNOUSERSITE=1"
set "PIP_REQUIRE_VIRTUALENV=1"
set "PIP_TARGET="
set "PIP_PREFIX="
set "PIP_ROOT="
set "PIP_USER=0"

if not exist "%DEMO_PYTHON%" (
    if exist ".venv" (
        echo The Scania .venv is incomplete. Rename it before recreating it.
        goto :failed
    )
    py -3.11 -I -c "import sys; sys.exit(sys.version_info[:3] != (3, 11, 9))"
    if errorlevel 1 (
        echo Install Python 3.11.9 so that py -3.11 finds it.
        goto :failed
    )
    py -3.11 -m venv .venv
    if errorlevel 1 goto :failed
)

"%DEMO_PYTHON%" -I -c "import sys; sys.exit(sys.version_info[:3] != (3, 11, 9) or sys.prefix == sys.base_prefix)"
if errorlevel 1 (
    echo The Scania .venv must use Python 3.11.9. Rename it and run this launcher to recreate it.
    goto :failed
)

echo Checking the Scania Phase 2 lockfile...
"%DEMO_PYTHON%" -m pip install --disable-pip-version-check --no-input --quiet -r "%DEMO_LOCK%"
if errorlevel 1 goto :failed
"%DEMO_PYTHON%" -m pip check
if errorlevel 1 goto :failed

"%DEMO_PYTHON%" app.py --open-browser %*
if errorlevel 1 goto :failed
popd
exit /b 0

:failed
echo Web Demo did not start or exited with an error.
pause
popd
exit /b 1
