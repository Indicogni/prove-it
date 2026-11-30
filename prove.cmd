@echo off
rem SPDX-License-Identifier: MIT
lake --dir "%~dp0." exe prove %*
