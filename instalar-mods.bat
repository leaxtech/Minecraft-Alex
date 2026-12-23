@echo off
chcp 65001 >nul
setlocal

set "MODS_URL=https://github.com/leaxtech/Minecraft-Alex/releases/download/Fun/mods-cliente.zip"
set "LOCAL_ZIP=%~dp0mods-cliente.zip"
set "MC_DIR=%APPDATA%\.minecraft"

echo === Instalador de Mods (mc.alxtech.space) ===
echo Ruta detectada: %MC_DIR%
set "CUSTOM="
set /p "CUSTOM=ENTER para usar esa ruta (o pega otra carpeta .minecraft): "
if defined CUSTOM set "MC_DIR=%CUSTOM:"=%"

if "%MC_DIR:~-1%"=="\" set "MC_DIR=%MC_DIR:~0,-1%"
if /i "%MC_DIR:~-5%"=="\mods" (
    set "MODS_DIR=%MC_DIR%"
    set "MC_DIR=%MC_DIR:~0,-5%"
) else (
    set "MODS_DIR=%MC_DIR%\mods"
)

set "CLEANUP=0"

if exist "%LOCAL_ZIP%" (
    set "ZIP_FILE=%LOCAL_ZIP%"
) else (
    if "%MODS_URL%"=="PEGA_AQUI_EL_LINK_DIRECTO" (
        echo [ERROR] Falta mods-cliente.zip junto al script o configurar MODS_URL.
        pause
        exit /b 1
    )
    echo Descargando mods...
    set "ZIP_FILE=%TEMP%\mods-cliente.zip"
    set "CLEANUP=1"
    curl.exe -L -f --progress-bar "%MODS_URL%" -o "%TEMP%\mods-cliente.zip"
    if errorlevel 1 (
        echo [ERROR] Fallo la descarga. Revisa el link o el internet.
        pause
        exit /b 1
    )
)

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "TS=%%i"
if exist "%MODS_DIR%" (
    echo Respaldando mods viejos en mods_backup_%TS%...
    move "%MODS_DIR%" "%MC_DIR%\mods_backup_%TS%" >nul
)

mkdir "%MODS_DIR%" >nul 2>&1
echo Instalando mods en %MODS_DIR%...
powershell -NoProfile -Command "Expand-Archive -LiteralPath $env:ZIP_FILE -DestinationPath $env:MODS_DIR -Force"
if errorlevel 1 (
    echo [ERROR] No se pudo descomprimir el zip.
    pause
    exit /b 1
)

if "%CLEANUP%"=="1" del /f /q "%ZIP_FILE%" >nul 2>&1

echo.
echo Listo. Abre Forge 1.12.2 y entra a mc.alxtech.space
pause
