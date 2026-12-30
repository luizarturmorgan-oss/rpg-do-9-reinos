(timeout 110 node t6.mjs 844 350 1 cel.json & timeout 110 node t6.mjs 1280 662 0 pc.json; wait)
python3 - <<'P'
import json
for f in('cel','pc'):
    L=json.load(open(f+'.json')); print(f,len(L),*[x['n'] for x in L])
    m=(len(L)+1)//2
    json.dump(L[:m],open(f+'1.json','w')); json.dump(L[m:],open(f+'2.json','w'))
P
(node ui.js cel1.json 844 350 2 1 & node ui.js cel2.json 844 350 2 1 & node ui.js pc1.json 1280 662 2 & node ui.js pc2.json 1280 662 2 & wait)
python3 - <<'P'
from PIL import Image
for f in('cel1','cel2','pc1','pc2'):
    i=Image.open(f+'.png').convert('RGB'); print(f,i.size)
    if f[0]=='p': i=i.resize((i.width*3//5,i.height*3//5))
    i.save('u_'+f+'.jpg',quality=88)
P
