#!/usr/bin/env bash
# Envia as músicas de roblox/musica para a conta de quem é dono do jogo no Roblox e guarda os números em musica.json.
# Só envia as que ainda faltam. Usa ROBLOX_CHAVE (segredo do GitHub, nunca escrita aqui) e roblox/lugar.txt.
set -euo pipefail
cd "$(dirname "$0")"
API="${API:-https://apis.roblox.com}"
JOGOS="${JOGOS:-https://games.roblox.com}"
LUGAR="$(cat lugar.txt 2>/dev/null | tr -dc 0-9 || true)"
[ -s musica.json ] || echo '{}' > musica.json
if [ -z "${ROBLOX_CHAVE:-}" ] || [ -z "$LUGAR" ]; then
  echo "::notice::Falta a chave ou o número do jogo. Nenhuma música foi enviada."
  exit 0
fi
# de quem é o jogo: a música precisa ser da mesma pessoa (ou grupo) para tocar nele
MUNDO="$(curl -sS --fail --max-time 30 "$API/universes/v1/places/$LUGAR/universe" | jq -r '.universeId // empty')"
DONO="$(curl -sS --fail --max-time 30 "$JOGOS/v1/games?universeIds=$MUNDO" | jq -c '.data[0].creator | if .type=="Group" then {groupId:(.id|tostring)} else {userId:(.id|tostring)} end')"
[ -n "$MUNDO" ] && [[ "$DONO" =~ [0-9] ]] || { echo "::warning::Não achei de quem é o jogo. As músicas ficam para depois."; exit 0; }
cab() { printf 'header = "x-api-key: %s"\n' "$ROBLOX_CHAVE"; }
for n in manha aco chefe vagalumes estrada furia sombra neblina vila forja vale; do
  [ -f "musica/$n.ogg" ] || continue
  [ "$(jq -r --arg n "$n" '.[$n] // empty' musica.json)" = "" ] || continue
  PED="$(jq -nc --arg n "Eternia $n" --argjson d "$DONO" '{assetType:"Audio",displayName:$n,description:"Música de Legends of Eternia",creationContext:{creator:$d}}')"
  if ! R="$(cab | curl -sS --fail-with-body --max-time 120 -K - -X POST "$API/assets/v1/assets" --form-string "request=$PED" -F "fileContent=@musica/$n.ogg;type=audio/ogg")"; then
    # limite do mês ou chave sem permissão: o jogo segue sem as que faltam
    echo "::warning::O Roblox não aceitou a música $n: $(head -c 300 <<<"$R")"
    break
  fi
  OP="$(jq -r '.path // empty' <<<"$R")"
  ID=""
  for _ in $(seq 1 "${VEZES:-20}"); do
    [ -n "$OP" ] || break
    R="$(cab | curl -sS --max-time 30 -K - "$API/assets/v1/$OP" || true)"
    if [ "$(jq -r '.done // false' <<<"$R" 2>/dev/null)" = true ]; then
      ID="$(jq -r '.response.assetId // empty' <<<"$R")"
      break
    fi
    sleep "${PAUSA:-3}"
  done
  if [[ "$ID" =~ ^[0-9]+$ ]]; then
    jq -c --arg n "$n" --argjson i "$ID" '.[$n]=$i' musica.json > musica.tmp && mv musica.tmp musica.json
    echo "Música $n enviada."
  else
    echo "::warning::A música $n não foi confirmada."
  fi
done
