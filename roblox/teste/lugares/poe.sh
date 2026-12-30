cp out/Relevo*.lua out/Lugares.lua /home/user/rpg-do-9-reinos/roblox/src/
node -e "const P=JSON.parse(require('fs').readFileSync('out/pecas.json'));require('fs').writeFileSync('../../rx/pecas.luau','return {'+Object.keys(P).map(i=>'['+i+']={'+P[i].map(p=>'{\"'+p[0]+'\",'+p.slice(1,17).join(',')+',\"'+p[17]+'\",'+p[18]+','+p[19]+'}').join(',')+'}').join(',')+'}')"
