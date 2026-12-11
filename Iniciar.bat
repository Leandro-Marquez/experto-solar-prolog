@rem Compila el frontend, comprueba o inicia el servidor Prolog y abre la aplicacion.


@echo off
setlocal
cd /d "%~dp0"

title Iniciar Experto Solar

echo.
echo ========================================
echo        EXPERTO SOLAR PROLOG
echo ========================================
echo.

where swipl >nul 2>&1
if errorlevel 1 (
    echo ERROR: No se encontro SWI-Prolog.
    echo Comprueba que esta instalado y agregado al PATH.
    pause
    exit /b 1
)

where npm.cmd >nul 2>&1
if errorlevel 1 (
    echo ERROR: No se encontro npm.
    echo Comprueba que Node.js esta instalado.
    pause
    exit /b 1
)

echo [1/3] Compilando frontend para produccion...
pushd "%~dp0frontend"
call npm.cmd run build
if errorlevel 1 (
    popd
    echo.
    echo ERROR: No se pudo compilar el frontend.
    pause
    exit /b 1
)
popd

echo.
echo [2/3] Comprobando servidor...

powershell -NoProfile -Command "try { $r = Invoke-WebRequest -Uri 'http://127.0.0.1:8080/api/health' -UseBasicParsing -TimeoutSec 2; if ($r.StatusCode -eq 200) { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>&1

if errorlevel 1 (
    echo Iniciando servidor Prolog...
    start "Experto Solar - Servidor" cmd /k "cd /d ""%~dp0"" && swipl -s servidor.pl"
) else (
    echo El servidor ya esta funcionando.
)

echo.
echo [3/3] Esperando respuesta de la aplicacion...

for /L %%i in (1,1,30) do (
    powershell -NoProfile -Command "try { $r = Invoke-WebRequest -Uri 'http://127.0.0.1:8080/api/health' -UseBasicParsing -TimeoutSec 1; if ($r.StatusCode -eq 200) { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>&1
    if not errorlevel 1 goto abrir
    timeout /t 1 /nobreak >nul
)

echo.
echo ERROR: El servidor no respondio.
echo Comprueba la ventana del servidor Prolog.
pause
exit /b 1

:abrir
echo Aplicacion lista.
start "" "http://localhost:8080"
exit /b 0
