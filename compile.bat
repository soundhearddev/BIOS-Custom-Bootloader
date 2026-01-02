REM ganz simpler auto compiler
REM FÜR WINDOWS

@echo off
setlocal

REM === Pfade ===
set NASM=PATH-TO-NASM
set OSCDIMG=PATH-TO-Oscdimg


set WORKDIR=SET-YOUR-WOKRDIR-HERE 
set ISO_ROOT=%WORKDIR%\iso_root
set BOOTASM=%WORKDIR%\boot.asm
set BOOTBIN=%WORKDIR%\boot.bin
set BOOTISO=%WORKDIR%\boot.iso

REM === iso_root anlegen falls nicht vorhanden ===
if not exist "%ISO_ROOT%" (
    mkdir "%ISO_ROOT%"
)

REM === 1. boot.asm -> boot.bin ===
echo [1/3] Assemble boot.asm
"%NASM%" -f bin "%BOOTASM%" -o "%BOOTBIN%"
if errorlevel 1 goto error

REM === 2. boot.bin nach iso_root kopieren ===
echo [2/3] Copy boot.bin to iso_root
copy /Y "%BOOTBIN%" "%ISO_ROOT%\boot.bin" >nul

REM === 3. ISO erzeugen ===
echo [3/3] Create boot.iso
%OSCDIMG% -b"%BOOTBIN%" -n -o "%ISO_ROOT%" "%BOOTISO%"


echo coping iso to iso/

xcopy boot.iso iso\ /Y

if errorlevel 1 goto error




echo.
echo === FERTIG ===
echo ISO erstellt: %BOOTISO%
echo.

exit /b 0

:error
echo.
echo FEHLER beim Build!
pause
exit /b 1
