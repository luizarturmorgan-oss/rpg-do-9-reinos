from PIL import Image
import os
V='/tmp/claude-0/s/686220964592/scratchpad/vis/cmp/'
for n,L in (('T1',range(0,4)),('T2',range(4,8)),('T3',range(8,12))):
    O=Image.new('RGB',(480*4,300*4))
    for r,i in enumerate(L):
        for k in (0,1):
            s=V+'l_%d_%d.jpg'%(i,k)
            if os.path.exists(s): O.paste(Image.open(s).convert('RGB').resize((480,300)),(960*k,300*r))
            O.paste(Image.open('r_%d_%d.png'%(i,k)).convert('RGB').resize((480,300)),(960*k+480,300*r))
    O.save(n+'.jpg',quality=88)
