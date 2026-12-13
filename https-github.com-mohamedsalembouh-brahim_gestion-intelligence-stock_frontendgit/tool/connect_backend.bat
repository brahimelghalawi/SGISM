@echo off
REM ============================================================
REM  Inventiq - Connexion de l'app au backend (stock-service)
REM ------------------------------------------------------------
REM  Ouvre un tunnel "adb reverse" sur CHAQUE appareil connecte
REM  (emulateur ET/OU telephone USB) : le 127.0.0.1:8080 de
REM  l'appareil est redirige vers le PC hote. Fonctionne meme si
REM  le reseau de l'appareil est indisponible.
REM
REM  Lance automatiquement par la tache VS Code "connect-backend"
REM  (preLaunchTask). Peut aussi etre double-clique manuellement.
REM ============================================================

set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
if not exist "%ADB%" set "ADB=adb"

echo [Inventiq] Configuration du tunnel backend sur les appareils connectes...
for /f "skip=1 tokens=1,2" %%a in ('"%ADB%" devices') do (
  if "%%b"=="device" (
    echo   - %%a
    "%ADB%" -s %%a reverse tcp:8080 tcp:8080 >nul 2>&1
    "%ADB%" -s %%a shell svc data enable >nul 2>&1
  )
)

echo [Inventiq] Pret.
REM On sort toujours en succes pour ne pas bloquer le lancement de l'app.
exit /b 0
