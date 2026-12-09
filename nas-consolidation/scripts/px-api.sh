#!/usr/bin/env bash
# Interroga Proxmox in sola lettura. Legge il token dal file .env privato, non lo stampa mai.
# Il percorso del file .env sta nella variabile PROXMOX_ENV_FILE oppure in _notes/proxmox-env.txt, privati.
ENVF="${PROXMOX_ENV_FILE:-$(head -1 "$(dirname "$0")/../../_notes/proxmox-env.txt" 2>/dev/null | tr -d '')}"
[ -f "$ENVF" ] || { echo "manca il file .env: impostare PROXMOX_ENV_FILE o _notes/proxmox-env.txt" >&2; exit 2; }
BASE=$(grep -E '^PROXMOX_URL=' "$ENVF" | head -1 | cut -d= -f2- | tr -d '"'"'"' \r' | sed 's|/api2/json/*$||' | sed 's|/*$||')
TN=$(grep -E '^PROXMOX_TOKEN_NAME=' "$ENVF" | head -1 | cut -d= -f2- | tr -d '"'"'"' \r')
TV=$(grep -E '^PROXMOX_TOKEN_VALUE=' "$ENVF" | head -1 | cut -d= -f2- | tr -d '"'"'"' \r')
AUTH="Authorization: PVEAPIToken=${TN}=${TV}"
api() { curl -sk -m 30 -H "$AUTH" "${BASE}/api2/json$1"; }
export -f api 2>/dev/null
echo "base: $BASE"
echo "=== /version ==="; api /version | head -c 600; echo
echo "=== /nodes ==="; api /nodes | head -c 1200; echo
