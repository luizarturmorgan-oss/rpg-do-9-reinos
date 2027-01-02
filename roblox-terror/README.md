# Turno da Meia-Noite (Roblox, PC e celular)

Você e seus amigos são babás. Cuidem do bebê da meia-noite às 6h e não deixem as criaturas levarem ele. O boneco é molenga: balança andando e cai mole quando apanha.

- `TurnoDaMeiaNoite.rbxl`: o jogo pronto. Abra no Roblox Studio, aperte Play para testar e use Arquivo > Publicar no Roblox.
- `src/`: os scripts. As regras fáceis de mexer (tempo da noite, corações, hora em que cada criatura chega) ficam no começo de `Servidor.lua`.
- `teste/`: simulador para testar sem o Roblox. Usa o de `../roblox/teste`.

## Criaturas
- **Mordomo** (logo no começo): escuta barulho de corrida, choro e chat.
- **Bailarina** (1h45): só anda quando ninguém está olhando para ela.
- **Coelhão** (3h30): corre em linha reta e quebra porta de uma vez. Depois fica tonto.

## Testar e montar
Numa pasta vazia: `npm i luau-web @rbxts/types three@0.160`, rodar `../roblox/teste/api.py`, pôr um atalho de `node_modules` em `teste/`, e então:
`node casa.mjs` (caminhos e peças), `node noite.mjs tarefas|roubo|bailarina|coelhao|porta|visita|dupla|celular|bagunca|nenem|passe`, `node telas.mjs cel` ou `pc` (telas), `node foto.cjs` (fotos), `node gera.mjs` e o programa de `../roblox/teste/rust` para gravar o `.rbxl`.
