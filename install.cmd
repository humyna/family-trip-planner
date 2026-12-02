@echo off
rem Double-click to install family-trip-planner on Windows.
rem Passes any arguments through, e.g.  install.cmd -Target claude
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
if "%~1"=="" pause
