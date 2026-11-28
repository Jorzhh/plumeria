@echo off
setlocal
title BioLab 3D - Proyecto Final
set "PROJECT_DIR=%~dp0"
set "PHP_BIN=C:\xampp\php\php.exe"

if not exist "%PROJECT_DIR%package.json" goto project_missing
if not exist "%PROJECT_DIR%node_modules\vite\bin\vite.js" goto dependencies_missing
if exist "%PHP_BIN%" goto php_ready
where.exe php >nul 2>&1
if errorlevel 1 goto php_missing
set "PHP_BIN=php"

:php_ready
echo Iniciando API PHP en 127.0.0.1:8086 ...
start "BioLab API - puerto 8086" /min "%PHP_BIN%" -S 127.0.0.1:8086 -t "%PROJECT_DIR%api" "%PROJECT_DIR%api\index.php"
echo Iniciando frontend Vite en 127.0.0.1:5173 ...
start "BioLab Frontend - puerto 5173" /min cmd.exe /d /c "cd /d ""%PROJECT_DIR%"" && npm run dev"
timeout /t 4 /nobreak >nul
start "" "http://localhost:5173"
echo.
echo Aplicacion: http://localhost:5173
echo API: http://127.0.0.1:8086/health
echo Deja XAMPP con MySQL encendido para activar datos en vivo.
echo Si MySQL o la API faltan, la interfaz entra en modo demo.
echo Cierra las ventanas de servidor para detenerlos.
echo.
pause
exit /b 0

:dependencies_missing
echo [ERROR] Faltan dependencias del frontend.
echo Abre PowerShell en esta carpeta y ejecuta: npm install
pause
exit /b 1

:php_missing
echo [AVISO] No se encontro PHP. La interfaz abrira en modo demo si el navegador recibe el servidor Vite.
echo Agrega PHP al PATH o instala XAMPP para activar la API.
pause
exit /b 1

:project_missing
echo [ERROR] No se encontro package.json. Ejecuta este archivo desde Proyecto Final.
pause
exit /b 1
