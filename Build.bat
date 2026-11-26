color 02
cd /d "%~dp0"

if not defined LAZBUILD set LAZBUILD=C:\lazarus\lazbuild.exe
if not exist "%LAZBUILD%" set LAZBUILD=lazbuild

if not exist .\bin mkdir .\bin

"%LAZBUILD%" --build-all --build-mode=Release ".\KBShortcutsSS\KBShortcuts.lpi"
if errorlevel 1 (
   echo.
   echo *** Build FAILED ***
   pause
   exit /b 1
)

copy *.md .\bin\ /Y
copy *.txt .\bin\ /Y
copy .\Utilities\*.* .\bin\ /Y

@timeout 7
