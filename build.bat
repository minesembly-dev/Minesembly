@echo off
where ml64 >nul 2>nul
if not errorlevel 1 goto build
set "PF=%ProgramFiles(x86)%"
set "VC="
for %%V in (2022 2019 2017) do for %%E in (BuildTools Community Professional Enterprise) do call :try %%V %%E
if not defined VC goto novc
call "%VC%" >nul
:build
rc /nologo /fo minesembly.res minesembly.rc
if errorlevel 1 exit /b 1
ml64 /nologo /c /Zi /Fo minesembly.obj minesembly.asm
if errorlevel 1 exit /b 1
link /nologo /subsystem:windows /entry:WinMain /out:Minesembly.exe minesembly.obj minesembly.res kernel32.lib user32.lib gdi32.lib shell32.lib msimg32.lib urlmon.lib
if errorlevel 1 exit /b 1
echo Build OK: Minesembly.exe
exit /b 0
:novc
echo Khong tim thay vcvars64.bat. Hay chay lenh vcvars64 thu cong.
exit /b 1
:try
if defined VC exit /b 0
if exist "%PF%\Microsoft Visual Studio\%1\%2\VC\Auxiliary\Build\vcvars64.bat" set "VC=%PF%\Microsoft Visual Studio\%1\%2\VC\Auxiliary\Build\vcvars64.bat"
exit /b 0
