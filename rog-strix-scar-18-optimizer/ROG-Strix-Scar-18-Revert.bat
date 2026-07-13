@echo off
:: ============================================================================
::  ROG STRIX SCAR 18  -  REVERT / UNDO
::  Restores Windows defaults for every change made by the Ultra Optimizer.
::  (For a full rollback you can also use System Restore -> "ROG-Optimizer-PreTweak".)
:: ============================================================================

setlocal EnableExtensions
title ROG Strix Scar 18 - Revert Optimizations
color 0C

net session >nul 2>&1
if %errorLevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

cls
echo ============================================================================
echo   REVERTING ROG STRIX SCAR 18 OPTIMIZATIONS TO WINDOWS DEFAULTS
echo ============================================================================
echo.
echo   Press ENTER to continue, or close this window to cancel.
pause >nul
echo.

echo [*] Restoring Balanced power plan...
powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e >nul 2>&1

echo [*] Re-enabling CPU power throttling...
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff /f >nul 2>&1

echo [*] Restoring default scheduler / MMCSS values...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 20 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 10 /f >nul 2>&1

echo [*] Restoring default HAGS (driver-controlled)...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 1 /f >nul 2>&1

echo [*] Re-enabling background recording (GameDVR)...
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 1 /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /f >nul 2>&1

echo [*] Re-enabling Nagle's algorithm on all adapters...
powershell -NoProfile -Command "Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces' | ForEach-Object { Remove-ItemProperty -Path $_.PSPath -Name 'TcpAckFrequency' -ErrorAction SilentlyContinue; Remove-ItemProperty -Path $_.PSPath -Name 'TCPNoDelay' -ErrorAction SilentlyContinue }"

echo [*] Restoring default TCP global settings...
netsh int tcp set global autotuninglevel=normal >nul 2>&1
netsh int tcp set heuristics enabled >nul 2>&1
netsh int tcp set global ecncapability=default >nul 2>&1
netsh int tcp set global timestamps=default >nul 2>&1

echo [*] Restoring automatic (DHCP) DNS on active adapters...
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' } | ForEach-Object { try { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses -ErrorAction Stop } catch {} }"
ipconfig /flushdns >nul 2>&1

echo [*] Re-enabling mouse acceleration (Windows default)...
reg add "HKCU\Control Panel\Mouse" /v MouseSpeed      /t REG_SZ /d 1 /f >nul 2>&1
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold1 /t REG_SZ /d 6 /f >nul 2>&1
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold2 /t REG_SZ /d 10 /f >nul 2>&1

echo [*] Re-enabling background services (DiagTrack, SysMain)...
sc config DiagTrack start= auto >nul 2>&1
sc start  DiagTrack >nul 2>&1
sc config SysMain start= auto >nul 2>&1
sc start  SysMain >nul 2>&1

echo [*] Removing frame-pacing override...
bcdedit /deletevalue disabledynamictick >nul 2>&1

echo [*] Restoring startup delay default...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v StartupDelayInMSec /f >nul 2>&1

echo.
echo ============================================================================
echo   REVERT COMPLETE - reboot to finish restoring defaults.
echo ============================================================================
echo.
set /p REBOOT="   Reboot now? (Y/N): "
if /i "%REBOOT%"=="Y" shutdown /r /t 5
echo.
pause
endlocal
exit /b
