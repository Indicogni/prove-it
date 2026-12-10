@echo off
rem SPDX-License-Identifier: MIT
rem a new terminal after scripts\get-tools.ps1 may not have elan on PATH yet
where lake >nul 2>nul && goto run
if defined ELAN_HOME set "PATH=%ELAN_HOME%\bin;%PATH%"
if not defined ELAN_HOME set "PATH=%USERPROFILE%\.elan\bin;%PATH%"
:run
lake --dir "%~dp0." exe prove %*
