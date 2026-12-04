@echo off
echo ================================================================
echo  iSecure EduMaster CCE Pro - Public Releases Mirror Publisher
echo ================================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\publish_public_release.ps1" %*
pause
