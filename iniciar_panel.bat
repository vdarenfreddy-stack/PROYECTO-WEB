@echo off
setlocal
cd /d "%~dp0"
set PORT=8000

set "PY="
where python >nul 2>nul
if %errorlevel%==0 set "PY=python"
if not defined PY (
  where py >nul 2>nul
  if %errorlevel%==0 set "PY=py -3"
)
if not defined PY (
  for /d %%d in ("%LOCALAPPDATA%\Programs\Python\Python3*") do if not defined PY if exist "%%~d\python.exe" set PY="%%~d\python.exe"
)
if not defined PY (
  for /d %%d in ("%ProgramFiles%\Python3*") do if not defined PY if exist "%%~d\python.exe" set PY="%%~d\python.exe"
)
if not defined PY (
  echo No se encontro Python 3 en este equipo.
  echo Instala Python desde https://www.python.org/downloads/ y vuelve a ejecutar este archivo.
  pause
  exit /b 1
)

for /f "delims=" %%i in ('powershell -NoProfile -Command "((Get-NetIPAddress -AddressFamily IPv4).Where({$_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' -and $_.PrefixOrigin -ne 'WellKnown'}).ForEach({$_.IPAddress + ' (' + $_.InterfaceAlias + ')'})) -join ', '"') do set "LOCALIPS=%%i"

echo.
echo SmartClean listo.
echo En esta PC:      http://localhost:%PORT%/SmartClean_Construccion_Realista.html
if defined LOCALIPS echo Desde otra PC:  http://^<IP-de-esta-PC^>:%PORT%/SmartClean_Construccion_Realista.html
if defined LOCALIPS echo IPs de esta PC:  %LOCALIPS%
echo.
echo Deja esta ventana abierta mientras uses el panel. Ctrl+C para detener.
echo.

netstat -ano | findstr "LISTENING" | findstr ":%PORT%" >nul
if %errorlevel%==0 (
  echo El servidor ya estaba corriendo en el puerto %PORT%.
  start "" "http://localhost:%PORT%/SmartClean_Construccion_Realista.html"
  timeout /t 3 >nul
  exit /b 0
)

start "" "http://localhost:%PORT%/SmartClean_Construccion_Realista.html"
%PY% -m http.server %PORT%
