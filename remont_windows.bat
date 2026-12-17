@echo off
title Windows repair - unblock Task Manager, Chrome, Regedit
echo ============================================================
echo  Windows repair script
echo  Run as Administrator (right click - Run as administrator)
echo ============================================================
echo.

net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Asking for Administrator rights...
  echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\elev_remont.vbs"
  echo UAC.ShellExecute "%~f0", "", "", "runas", 1 >> "%temp%\elev_remont.vbs"
  cscript //nologo "%temp%\elev_remont.vbs"
  del "%temp%\elev_remont.vbs" >nul 2>&1
  exit /b
)
cd /d "%~dp0"

set BK=%USERPROFILE%\Desktop\registry_backup
mkdir "%BK%" >nul 2>&1
echo [1] Backup of registry keys to: %BK%
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies" "%BK%\hkcu_policies.reg" /y >nul 2>&1
reg export "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies" "%BK%\hklm_policies.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options" "%BK%\ifeo.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Policies\Google" "%BK%\chrome_policies.reg" /y >nul 2>&1
echo.

echo [2] Unblocking Task Manager, Regedit, CMD...
for %%K in (HKCU HKLM) do (
  reg delete "%%K\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableTaskMgr /f >nul 2>&1
  reg delete "%%K\Software\Microsoft\Windows\CurrentVersion\Policies\System" /v DisableRegistryTools /f >nul 2>&1
  reg delete "%%K\Software\Policies\Microsoft\Windows\System" /v DisableCMD /f >nul 2>&1
  reg delete "%%K\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v DisallowRun /f >nul 2>&1
  reg delete "%%K\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer\DisallowRun" /f >nul 2>&1
)
echo     done.
echo.

echo [3] Removing program launch hijacks (Image File Execution Options)...
for %%P in (taskmgr.exe chrome.exe regedit.exe msconfig.exe cmd.exe mmc.exe explorer.exe firefox.exe msedge.exe opera.exe procexp.exe procexp64.exe mbam.exe mbam2.exe msert.exe MpCmdRun.exe msseces.exe MSASCui.exe rstrui.exe) do (
  reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\%%P" /v Debugger /f >nul 2>&1
  reg delete "HKLM\SOFTWARE\Wow6432Node\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\%%P" /v Debugger /f >nul 2>&1
)
echo     done.
echo.

echo [4] Removing Chrome policies (often set by malware)...
reg delete "HKLM\SOFTWARE\Policies\Google\Chrome" /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Policies\Google\Chrome" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Wow6432Node\Policies\Google\Chrome" /f >nul 2>&1
echo     done.
echo.

echo [5] Resetting .exe file association (if broken)...
assoc .exe=exefile >nul 2>&1
ftype exefile="%%1" %%* >nul 2>&1
echo     done.
echo.

echo [6] Checking system files (sfc /scannow) - can take 10-30 min...
sfc /scannow
echo.

ver | findstr /c:" 6.1." >nul
if %errorlevel% neq 0 (
  echo [7] Repairing Windows image (DISM) - needs internet, can take long...
  DISM /Online /Cleanup-Image /RestoreHealth
) else (
  echo [7] Windows 7 detected - DISM step skipped.
)
echo.
echo ============================================================
echo  Finished. Restart the computer.
echo  Backup of changed keys is on Desktop: registry_backup
echo ============================================================
pause
