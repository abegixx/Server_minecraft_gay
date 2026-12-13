@echo off
chcp 65001 >nul
title Horrorland 2 Server - Sync Automatico

cd /d "%~dp0"

echo ===================================================
echo   1. AGGIORNAMENTO MONDO DA GITHUB
echo ===================================================

where git >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERRORE] Git non risulta installato su questo PC!
    echo Installa Git da https://git-scm.com/ e riprova.
    pause
    exit /b
)

git lfs install >nul 2>nul

echo Scaricamento ultimi salvataggi in corso...
git pull origin main
if %errorlevel% neq 0 (
    echo.
    echo [ATTENZIONE] Errore durante il download da GitHub!
    echo Controlla la connessione o avvisa Alessandro prima di avviare.
    pause
    exit /b
)

git lfs pull

echo.
echo ===================================================
echo   2. AVVIO TUNNEL PLAYIT.GG E SERVER HORRORLAND 2
echo   IMPORTANTE: Per chiudere, scrivi "stop" qui sotto!
echo   NON chiudere la finestra con la X in alto a destra.
echo ===================================================
echo.

:: Avvia Playit.gg in una finestra ridotta a icona
if exist "playit.exe" (
    start /min "Playit Tunnel" playit.exe
) else (
    echo [AVVISO] playit.exe non trovato nella cartella. Avvio solo in locale.
)

call start.bat

:: Chiude Playit.gg automaticamente quando il server viene stoppato
taskkill /IM playit.exe /F >nul 2>nul

echo.
echo ===================================================
echo   3. SALVATAGGIO E INVIO SU GITHUB IN CORSO...
echo   NON CHIUDERE QUESTA FINESTRA FINCHE' NON FINISCE!
echo ===================================================
echo.

git add .
git commit -m "Salvataggio automatico di %USERNAME% - %date% %time%"
git push origin main

if %errorlevel% neq 0 (
    echo.
    echo [ERRORE] Il caricamento su GitHub e' fallito!
    echo NON cancellare la cartella e avvisa subito Alessandro.
    pause
    exit /b
)

echo.
echo [OK] Mondo salvato e caricato su GitHub! Ora puoi chiudere.
pause