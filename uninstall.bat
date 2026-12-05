@echo off
title Uninstall Object Detector
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$n='Object Detector'; Get-Process -Name $n -EA SilentlyContinue | Stop-Process -Force;" ^
  "Remove-Item (Join-Path $env:LOCALAPPDATA \"Programs\$n\") -Recurse -Force -EA SilentlyContinue;" ^
  "Remove-Item (Join-Path ([Environment]::GetFolderPath('Desktop')) \"$n.lnk\") -EA SilentlyContinue;" ^
  "Remove-Item (Join-Path ([Environment]::GetFolderPath('Programs')) \"$n.lnk\") -EA SilentlyContinue;" ^
  "Write-Host 'Object Detector removed. Extra models you downloaded are kept in %APPDATA%\ObjectDetector.'"
pause
