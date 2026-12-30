(timeout 110 node t6b.mjs 844 350 1 ncel.json & timeout 110 node t6b.mjs 1280 662 0 npc.json; wait)
python3 - <<'P'
import json
for f in("ncel","npc"):
    L=json.load(open(f+'.json')); print(f,len(L),*[x['n'] for x in L])
    m=(len(L)+1)//2
    json.dump(L[:m],open(f+'1.json','w')); json.dump(L[m:],open(f+'2.json','w'))
P
(node ui.js ncel1.json 844 350 2 1 & node ui.js ncel2.json 844 350 2 1 & node ui.js npc1.json 1280 662 2 & node ui.js npc2.json 1280 662 2 & wait)
python3 - <<'P'
from PIL import Image
for f in('ncel1','ncel2','npc1','npc2'):
    i=Image.open(f+'.png').convert('RGB'); print(f,i.size)
    if 'pc' in f: i=i.resize((i.width*3//5,i.height*3//5))
    i.save('u_'+f+'.jpg',quality=88)
P
