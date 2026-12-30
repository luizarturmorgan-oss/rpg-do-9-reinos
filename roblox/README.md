# Legends of Eternia no Roblox

- `LegendsOfEternia.rbxl`: o jogo pronto. Abra no Roblox Studio e use Arquivo > Publicar no Roblox.
- `src/`: os textos dos scripts (o arquivo acima é montado a partir deles).
- `musica/`: as músicas do site gravadas em arquivo (`teste/musica/grava.js`). `musicas.sh` envia para o Roblox quando existem o segredo `ROBLOX_CHAVE` e o `lugar.txt`, e guarda os números em `musica.json`, que o jogo lê do site.
- `teste/`: simulador para testar sem o Roblox e montar o arquivo:
  `npm i luau-web @rbxts/types three@0.160`, `python3 api.py`, `node t3a.mjs` e `node t3b.mjs 7 17` (história), `node t8.mjs raça classe` (técnicas), `t9` a `t11` (cavalo, forja, torres, portal), `node t12.mjs 0|1` (teclas e toque), `bash novos.sh` (masmorras, obra da torre, Bruxa, Paladino, final), `t18` (música e janelas),
  `node gera.mjs` (cria o `.rbxlx`) e o programa em `rust/`, que confere e grava o `.rbxl`.

O personagem é sempre o boneco clássico de 6 peças. As 33 roupas são feitas de blocos, sem precisar enviar nada ao Roblox.
