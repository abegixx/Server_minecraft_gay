#!/bin/bash

# Sposta la directory di lavoro nella cartella in cui si trova questo script
cd "$(dirname "$(readlink -f "$0")")" || exit 1

echo -ne "\033]0;Horrorland 2 Server - Sync Automatico\007"

echo "==================================================="
echo "  1. AGGIORNAMENTO MONDO DA GITHUB"
echo "==================================================="

if ! command -v git &> /dev/null; then
    echo "[ERRORE] Git non risulta installato su questo PC!"
    echo "Installalo con: sudo apt install git git-lfs (o equivalente)"
    read -rp "Premi Invio per uscire..."
    exit 1
fi

git lfs install > /dev/null 2>&1

echo "Scaricamento ultimi salvataggi in corso..."
if ! git pull origin main; then
    echo ""
    echo "[ATTENZIONE] Errore durante il download da GitHub!"
    echo "Controlla la connessione o avvisa Alessandro prima di avviare."
    read -rp "Premi Invio per uscire..."
    exit 1
fi

git lfs pull

echo ""
echo "==================================================="
echo "  2. AVVIO TUNNEL PLAYIT.GG E SERVER HORRORLAND 2"
echo "  Indirizzo server fisso: lr-persian.tun.ply.gg"
echo "  IMPORTANTE: Per chiudere, scrivi \"stop\" qui sotto!"
echo "  NON chiudere il terminale con la X."
echo "==================================================="
echo ""

PLAYIT_PID=""
if [ -f "./playit" ]; then
    chmod +x ./playit
    ./playit --secret_path playit.toml > playit.log 2>&1 &
    PLAYIT_PID=$!
    echo "[OK] Playit avviato in background (PID: $PLAYIT_PID, log in playit.log)"
elif command -v playit &> /dev/null; then
    playit --secret_path playit.toml > playit.log 2>&1 &
    PLAYIT_PID=$!
    echo "[OK] Playit di sistema avviato in background (PID: $PLAYIT_PID)"
else
    echo "[AVVISO] Eseguibile 'playit' per Linux non trovato. Avvio solo in locale."
fi

# Avvia lo script start.sh del server NeoForge
if [ -f "./start.sh" ]; then
    chmod +x ./start.sh
    ./start.sh
else
    echo "[ERRORE] File start.sh non trovato nella cartella del server!"
fi

# Chiude il tunnel Playit al termine del server
if [ -n "$PLAYIT_PID" ]; then
    kill "$PLAYIT_PID" > /dev/null 2>&1
    wait "$PLAYIT_PID" 2>/dev/null
fi

echo ""
echo "==================================================="
echo "  3. SALVATAGGIO E INVIO SU GITHUB IN CORSO..."
echo "  NON CHIUDERE QUESTA FINESTRA FINCHE' NON FINISCE!"
echo "==================================================="
echo ""

git add .
if ! git diff --cached --quiet; then
    git commit -m "Salvataggio automatico di $(whoami) - $(date '+%d/%m/%Y %H:%M:%S')"
    if ! git push origin main; then
        echo ""
        echo "[ERRORE] Il caricamento su GitHub e' fallito!"
        echo "NON cancellare la cartella e avvisa subito Alessandro."
        read -rp "Premi Invio per uscire..."
        exit 1
    fi
else
    echo "Nessuna nuova modifica da caricare."
fi

echo ""
echo "[OK] Mondo salvato e caricato su GitHub! Ora puoi chiudere."
read -rp "Premi Invio per chiudere..."