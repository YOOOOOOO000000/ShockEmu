@echo off
:: ============================================================================
::  ROG STRIX SCAR 18  -  ULTRA GAMING OPTIMIZER
::  Target games: Rainbow Six Siege, Fortnite, Valorant, CS2, Roblox
::
::  What this does: applies every SAFE, reversible Windows-level tweak that
::  reduces input/network latency, frees CPU from background work, and lets the
::  CPU/GPU run at full clocks. It creates a System Restore point first so you
::  can roll everything back.
::
::  What a .bat CANNOT do (see README.md for the manual steps):
::    - Change or "unlock" BIOS/UEFI settings (XMP/EXPO, C-states, etc.)
::    - Overclock the GPU (use MSI Afterburner / NVIDIA panel)
::    - Set Armoury Crate GPU Mode / performance profile
::
::  Nothing here disables Windows Defender, Windows Update, or the firewall.
:: ============================================================================

setlocal EnableExtensions EnableDelayedExpansion
title ROG Strix Scar 18 - Ultra Gaming Optimizer
color 0A

:: ----------------------------------------------------------------------------
:: 1. Elevate to Administrator
:: ----------------------------------------------------------------------------
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting Administrator privileges...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

cls
echo ============================================================================
echo   ROG STRIX SCAR 18 - ULTRA GAMING OPTIMIZER
echo ============================================================================
echo.
echo   This will apply latency, CPU, network and Wi-Fi optimizations.
echo   A System Restore point is created first so you can undo everything.
echo.
echo   RECOMMENDATION: plug in the AC adapter before running (some tweaks favor
echo   maximum performance and are intended for gaming on wall power).
echo.
echo   Press ENTER to continue, or close this window / press CTRL+C to cancel.
echo ============================================================================
pause >nul

:: ----------------------------------------------------------------------------
:: 2. Create a System Restore point (safety net)
:: ----------------------------------------------------------------------------
echo.
echo [ 1/12 ] Creating System Restore point...
powershell -NoProfile -Command "try { Enable-ComputerRestore -Drive 'C:\' -ErrorAction SilentlyContinue; Checkpoint-Computer -Description 'ROG-Optimizer-PreTweak' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop; Write-Host '   Restore point created.' } catch { Write-Host '   (Could not create a restore point - System Protection may be off. Continuing.)' }"

:: ----------------------------------------------------------------------------
:: 3. Power plan: Ultimate Performance + max CPU/PCIe/USB/Wi-Fi
:: ----------------------------------------------------------------------------
echo.
echo [ 2/12 ] Activating Ultimate Performance power plan...
powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1
powercfg /setactive e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1

echo [ 3/12 ] Tuning power plan for latency (CPU, PCIe, USB, Wi-Fi)...
:: Processor min state 100%% on AC = no down-clocking under load
powercfg /setacvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 893dee8e-2bef-41e0-89c6-b55d0929964c 100 >nul 2>&1
:: Disable core parking (min cores 100%% on AC)
powercfg /setacvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 0cc5b647-c1df-4637-891a-dec35c318583 100 >nul 2>&1
:: PCI Express ASPM off (lowest latency link state)
powercfg /setacvalueindex SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0 >nul 2>&1
:: USB selective suspend off
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 >nul 2>&1
:: Wireless adapter = Maximum Performance (AC), medium saving on battery
powercfg /setacvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0 >nul 2>&1
powercfg /setdcvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 1 >nul 2>&1
powercfg /setactive SCHEME_CURRENT >nul 2>&1

:: ----------------------------------------------------------------------------
:: 4. Disable CPU power throttling (keeps foreground/game at full clocks)
:: ----------------------------------------------------------------------------
echo.
echo [ 4/12 ] Disabling CPU power throttling...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff /t REG_DWORD /d 1 /f >nul 2>&1

:: ----------------------------------------------------------------------------
:: 5. Scheduler tuning: foreground priority + multimedia (MMCSS) for games
:: ----------------------------------------------------------------------------
echo.
echo [ 5/12 ] Prioritizing foreground apps and the multimedia game profile...
:: Win32PrioritySeparation 0x26 = short quantum, strong foreground boost
reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v Win32PrioritySeparation /t REG_DWORD /d 38 /f >nul 2>&1
:: MMCSS system profile: give games maximum share
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 4294967295 /f >nul 2>&1
:: MMCSS "Games" task tuning
set "GAMES=HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
reg add "%GAMES%" /v "GPU Priority"        /t REG_DWORD /d 8    /f >nul 2>&1
reg add "%GAMES%" /v "Priority"            /t REG_DWORD /d 6    /f >nul 2>&1
reg add "%GAMES%" /v "Scheduling Category" /t REG_SZ    /d High /f >nul 2>&1
reg add "%GAMES%" /v "SFIO Priority"       /t REG_SZ    /d High /f >nul 2>&1

:: ----------------------------------------------------------------------------
:: 6. GPU: Hardware-Accelerated GPU Scheduling (reboot required)
:: ----------------------------------------------------------------------------
echo.
echo [ 6/12 ] Enabling Hardware-Accelerated GPU Scheduling (HAGS)...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f >nul 2>&1

:: ----------------------------------------------------------------------------
:: 7. Game Mode ON, Game Bar / background recording (GameDVR) OFF
:: ----------------------------------------------------------------------------
echo.
echo [ 7/12 ] Enabling Game Mode and disabling background recording (GameDVR)...
reg add "HKCU\SOFTWARE\Microsoft\GameBar" /v AutoGameModeEnabled  /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\GameBar" /v AllowAutoGameMode    /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f >nul 2>&1

:: ----------------------------------------------------------------------------
:: 8. Network stack: kill Nagle's algorithm + TCP latency tuning
:: ----------------------------------------------------------------------------
echo.
echo [ 8/12 ] Disabling Nagle's algorithm on all network adapters...
powershell -NoProfile -Command "Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces' | ForEach-Object { New-ItemProperty -Path $_.PSPath -Name 'TcpAckFrequency' -Value 1 -PropertyType DWord -Force | Out-Null; New-ItemProperty -Path $_.PSPath -Name 'TCPNoDelay' -Value 1 -PropertyType DWord -Force | Out-Null }"

echo [ 9/12 ] Applying TCP global latency settings...
netsh int tcp set global autotuninglevel=normal >nul 2>&1
netsh int tcp set heuristics disabled >nul 2>&1
netsh int tcp set global rss=enabled >nul 2>&1
netsh int tcp set global ecncapability=disabled >nul 2>&1
netsh int tcp set global timestamps=disabled >nul 2>&1

:: ----------------------------------------------------------------------------
:: 9. DNS: fast resolver (Cloudflare) + flush cache
:: ----------------------------------------------------------------------------
echo.
echo [ 10/12 ] Setting fast DNS (Cloudflare 1.1.1.1) on active adapters...
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' } | ForEach-Object { try { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ('1.1.1.1','1.0.0.1') -ErrorAction Stop } catch {} }"
ipconfig /flushdns >nul 2>&1

:: ----------------------------------------------------------------------------
:: 10. Input: disable mouse acceleration (raw, 1:1 aim for FPS)
:: ----------------------------------------------------------------------------
echo.
echo [ 11/12 ] Disabling mouse acceleration (Enhance Pointer Precision)...
reg add "HKCU\Control Panel\Mouse" /v MouseSpeed       /t REG_SZ /d 0 /f >nul 2>&1
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold1  /t REG_SZ /d 0 /f >nul 2>&1
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold2  /t REG_SZ /d 0 /f >nul 2>&1

:: ----------------------------------------------------------------------------
:: 11. Trim background load: telemetry service + startup delay + temp files
:: ----------------------------------------------------------------------------
echo.
echo [ 12/12 ] Reducing background CPU load and clearing temp files...
:: Connected User Experiences and Telemetry (safe to disable)
sc stop  DiagTrack >nul 2>&1
sc config DiagTrack start= disabled >nul 2>&1
:: SysMain / Superfetch: unnecessary on NVMe SSD, can spike disk/CPU
sc stop  SysMain >nul 2>&1
sc config SysMain start= disabled >nul 2>&1
:: Remove desktop app startup delay
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v StartupDelayInMSec /t REG_DWORD /d 0 /f >nul 2>&1
:: Smoother frame pacing (fully reversible)
bcdedit /set disabledynamictick yes >nul 2>&1
:: Clear temp folders
del /q /f /s "%TEMP%\*"            >nul 2>&1
del /q /f /s "C:\Windows\Temp\*"   >nul 2>&1

:: ----------------------------------------------------------------------------
:: Done
:: ----------------------------------------------------------------------------
echo.
echo ============================================================================
echo   OPTIMIZATION COMPLETE
echo ============================================================================
echo.
echo   Applied: Ultimate Performance plan, no CPU parking/throttling, MMCSS game
echo   priority, HAGS, Game Mode on / GameDVR off, Nagle disabled, TCP + DNS
echo   latency tuning, Wi-Fi set to max performance, mouse accel off, lighter
echo   background load.
echo.
echo   MANUAL steps a .bat cannot do (see README.md) - do these for the full gain:
echo     * BIOS/UEFI: enable XMP/EXPO memory, set fan/perf, disable unneeded I/O
echo     * Armoury Crate: GPU Mode = Ultimate (MUX / dGPU only), profile = Turbo
echo     * NVIDIA Control Panel: Low Latency = Ultra, Power = Prefer Max Perf
echo     * Enable NVIDIA Reflex in R6 / Fortnite / Valorant / CS2 in-game
echo.
echo   A REBOOT is required for HAGS and frame-pacing changes to take effect.
echo.
set /p REBOOT="   Reboot now? (Y/N): "
if /i "%REBOOT%"=="Y" (
    echo   Rebooting in 5 seconds...
    shutdown /r /t 5
) else (
    echo   Please reboot manually when convenient.
)
echo.
echo   To undo everything: run ROG-Strix-Scar-18-Revert.bat, or use System
echo   Restore and pick the "ROG-Optimizer-PreTweak" point.
echo.
pause
endlocal
exit /b
