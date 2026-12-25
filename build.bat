@echo off
setlocal EnableExtensions

cd /d "%~dp0"
set "BUILD_DIR=build"
set "OUT_EXE=VisorJuego\PlayM 3D Studio.exe"
set "SPECS_FILE=%BUILD_DIR%\no-default-manifest.specs"
set "RC_OBJ=%BUILD_DIR%\visor_rc.o"

where gcc >nul 2>nul || (echo [ERROR] gcc MinGW-w64 no encontrado en PATH. & exit /b 1)
where windres >nul 2>nul || (echo [ERROR] windres no encontrado en PATH. & exit /b 1)

if not exist "%BUILD_DIR%" mkdir "%BUILD_DIR%"
if not exist "VisorJuego" mkdir "VisorJuego"

echo [1/4] Generando specs sin manifiesto duplicado...
powershell -NoProfile -Command "$s = (gcc -dumpspecs) -join [char]10; $s = $s -replace '%%\{!shared:%%:if-exists\(default-manifest\.o%%s\)\}', ''; [System.IO.File]::WriteAllText('%SPECS_FILE%', $s, [System.Text.Encoding]::ASCII)"
if errorlevel 1 exit /b 1

echo [2/4] Compilando recursos (icono, version, manifiesto PerMonitorV2)...
windres -I win win\visor.rc -O coff -o "%RC_OBJ%"
if errorlevel 1 exit /b 1

set "CFLAGS=-std=c11 -O2 -Wall -Wextra -Isrc"
echo [3/4] Compilando modulos nativos (src\*.c)...
for %%F in (diagnostics com_bridge perf window webview_host main) do (
    gcc %CFLAGS% -c "src\%%F.c" -o "%BUILD_DIR%\%%F.o"
    if errorlevel 1 exit /b 1
)

echo [4/4] Enlazando "%OUT_EXE%"...
gcc -specs="%SPECS_FILE%" -mwindows -municode -O2 -s -static-libgcc ^
    "%BUILD_DIR%\diagnostics.o" ^
    "%BUILD_DIR%\com_bridge.o" ^
    "%BUILD_DIR%\perf.o" ^
    "%BUILD_DIR%\window.o" ^
    "%BUILD_DIR%\webview_host.o" ^
    "%BUILD_DIR%\main.o" ^
    "%RC_OBJ%" ^
    -o "%OUT_EXE%" ^
    -luser32 -lgdi32 -lole32 -lshell32 -ldwmapi
if errorlevel 1 exit /b 1

echo Listo: %OUT_EXE%
dir "%OUT_EXE%" | findstr /i "PlayM"
endlocal
