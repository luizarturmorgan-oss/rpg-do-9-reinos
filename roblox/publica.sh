#!/usr/bin/env bash
# Publica LegendsOfEternia.rbxl por cima do jogo no Roblox.
# Usa ROBLOX_CHAVE (segredo do GitHub, nunca escrita aqui) e o número em roblox/lugar.txt.
set -euo pipefail
cd "$(dirname "$0")"
API="${API:-https://apis.roblox.com}"
LUGAR="$(cat lugar.txt 2>/dev/null | tr -dc 0-9 || true)"
if [ -z "${ROBLOX_CHAVE:-}" ] || [ -z "$LUGAR" ]; then
  echo "::notice::Falta a chave ou o número do jogo. Nada foi publicado no Roblox."
  exit 0
fi
# a chave vai por arquivo de configuração, para não aparecer na lista de processos
cab() { printf 'header = "x-api-key: %s"\n' "$ROBLOX_CHAVE"; }
R="$(cab | curl -sS --fail-with-body --max-time 120 -K - -X PATCH "$API/assets/v1/assets/$LUGAR" \
  --form-string "request={\"assetType\":\"Place\",\"assetId\":\"$LUGAR\",\"published\":true}" \
  -F "fileContent=@LegendsOfEternia.rbxl;type=application/octet-stream")" || { echo "::error::O Roblox recusou o envio: $R"; exit 1; }
OP="$(jq -r '.path // empty' <<<"$R")"
[ -n "$OP" ] || { echo "::error::Resposta inesperada: $R"; exit 1; }
for _ in $(seq 1 "${VEZES:-40}"); do
  R="$(cab | curl -sS --fail-with-body --max-time 30 -K - "$API/assets/v1/$OP")" || { echo "::error::Falha ao conferir: $R"; exit 1; }
  if [ "$(jq -r '.done // false' <<<"$R")" = true ]; then
    [ "$(jq -r '.error // empty' <<<"$R")" = "" ] || { echo "::error::O Roblox não publicou: $R"; exit 1; }
    echo "::notice::Jogo publicado no Roblox."
    exit 0
  fi
  sleep "${PAUSA:-3}"
done
echo "::error::O Roblox não confirmou a tempo."
exit 1
