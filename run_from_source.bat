@echo off
REM Quick start without building an .exe (needs install.bat to have run once, or a .venv)
"%~dp0.venv\Scripts\pythonw.exe" "%~dp0run.py" %*
