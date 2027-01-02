#!/usr/bin/env bash
# Sets up the Taglish server on this computer, with HTTPS through a Cloudflare Tunnel.
# Asks for the two secrets without showing them. Press Enter to keep a saved one.
set -euo pipefail
cd "$(dirname "$0")"
umask 077

command -v docker >/dev/null || { echo "Docker is not installed on this computer."; exit 1; }
docker=(docker)
docker info >/dev/null 2>&1 || docker=(sudo docker)
"${docker[@]}" compose version >/dev/null 2>&1 || { echo "Docker Compose is missing, or Docker is not running."; exit 1; }

saved() { [ -f .env ] && sed -n "s/^$1=//p" .env | tail -1 || true; }

# ask NAME PROMPT PATTERN: picks the secret out of whatever is pasted
ask() {
  local value input
  value=$(saved "$1")
  while true; do
    read -rsp "$2: " input; echo
    input=$(printf %s "$input" | grep -oE "$3" | head -1 || true)
    [ -n "$input" ] && value=$input
    [ -n "$value" ] && break
    echo "  That didn't look right, try again."
  done
  echo "  OK"
  printf -v "$1" %s "$value"
}

echo "Nothing will appear while you paste. Paste, then press Enter."
ask OPENAI_API_KEY "OpenAI key" 'sk-[A-Za-z0-9_-]{20,}'
ask TUNNEL_TOKEN "Cloudflare tunnel command" 'eyJ[A-Za-z0-9_=-]{20,}'
APP_TOKEN=$(saved APP_TOKEN)
[ -n "$APP_TOKEN" ] || APP_TOKEN=$(openssl rand -hex 32)

# Keep any other settings already in .env.
others=$([ -f .env ] && grep -vE '^(OPENAI_API_KEY|TUNNEL_TOKEN|APP_TOKEN)=' .env || true)
printf 'OPENAI_API_KEY=%s\nTUNNEL_TOKEN=%s\nAPP_TOKEN=%s\n%s\n' \
  "$OPENAI_API_KEY" "$TUNNEL_TOKEN" "$APP_TOKEN" "$others" > .env

"${docker[@]}" compose --profile tunnel up -d --build

for _ in $(seq 15); do
  if curl -fs http://127.0.0.1:8787/health >/dev/null; then
    echo
    echo "Taglish is running on this computer."
    echo "Last step: in Cloudflare, add the route taglish.playspades.online -> http://taglish:8787"
    exit 0
  fi
  sleep 2
done
echo "Taglish did not start. Recent messages:"
"${docker[@]}" compose logs --tail 20 taglish
exit 1
