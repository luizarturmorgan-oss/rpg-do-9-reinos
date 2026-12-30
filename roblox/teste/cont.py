# Lê o desenho do mapa do site e gera roblox/src/Continente.lua (retângulos de chão, serras, rios, estradas e matas)
import numpy as np, math, random, sys
from PIL import Image, ImageDraw
from scipy import ndimage as N
random.seed(5)
S=4.5; C=24.0; CX,CY=333,550
im=Image.open(sys.argv[1]).convert('RGB').resize((1147,860)); a=np.asarray(im).astype(float)
R,G,B=a[...,0],a[...,1],a[...,2]
hsv=np.asarray(im.convert('HSV')).astype(float); H,Sx,V=hsv[...,0]*360/255,hsv[...,1],hsv[...,2]
mar=((H>150)&(H<215)&(Sx>45)&(V<175))
mar=N.binary_opening(mar,iterations=2); lab,n=N.label(mar)
tam=N.sum(mar,lab,range(1,n+1)); mar=np.isin(lab,[i+1 for i,t in enumerate(tam) if t>9000])
terra=N.binary_opening(N.binary_fill_holes(~mar),iterations=4)
L={1:(470,535),2:(800,505),3:(462,238),4:(345,338),5:(515,362),6:(985,522),7:(690,262),8:(832,262),9:(772,640),10:(235,218),11:(74,772)}
COV=(515,455)
# grade em mundo; margem de 60 unidades em volta do desenho
def mun(p): return ((p[0]-CX)*S,(p[1]-CY)*S)
x0,z0=mun((-60,-40)); x1,z1=mun((1207,910))
x0=math.floor(x0/C)*C; z0=math.floor(z0/C)*C; W=int((x1-x0)//C)+1; D=int((z1-z0)//C)+1
gx=x0+C*(np.arange(W)+.5); gz=z0+C*(np.arange(D)+.5)
XX,ZZ=np.meshgrid(gx,gz); UX,UY=XX/S+CX,ZZ/S+CY
ix=np.clip(UX.astype(int),0,1146); iy=np.clip(UY.astype(int),0,859)
suave=N.gaussian_filter(terra.astype(float),2.5)
g=suave[iy,ix]>.5
g&=(UX>-14)&(UX<1165)&(UY>-14)&(UY<874)
ruido=N.gaussian_filter(np.random.RandomState(3).rand(D,W),2.2); ruido=(ruido-ruido.mean())/ruido.std()
def dist(p): return np.hypot(XX-mun(p)[0],ZZ-mun(p)[1])
# biomas pintados por cima do desenho (unidades do mapa)
P=Image.new('P',(1147,860),0); d=ImageDraw.Draw(P)
BI='.gonsbaylvdtjfekimAc'  # índice -> letra
def pol(ch,*p): d.polygon([tuple(q) for q in p],fill=BI.index(ch))
d.rectangle([0,0,1147,860],fill=BI.index('g'))
pol('n',(110,120),(395,120),(392,200),(345,240),(335,262),(110,262)); pol('k',(110,258),(345,250),(330,300),(110,306))
pol('o',(110,300),(235,300),(236,430),(250,490),(262,530),(280,610),(100,610))
pol('s',(385,150),(630,150),(628,250),(585,315),(380,308),(372,250)); pol('a',(400,305),(585,312),(620,345),(606,400),(580,470),(540,430),(420,372))
pol('b',(345,235),(372,262),(405,315),(420,372),(490,385),(560,430),(592,500),(570,535),(530,500),(400,455),(330,415),(280,385),(300,300))
pol('l',(628,150),(782,150),(782,345),(690,362),(600,345),(585,312),(628,250)); pol('v',(782,150),(885,150),(885,400),(772,370),(782,345))
pol('y',(620,345),(690,362),(690,420),(706,560),(690,585),(570,560),(592,500),(580,470),(606,400)); pol('r' if 'r' in BI else 'e',(690,355),(775,355),(780,430),(915,455),(915,590),(720,585),(706,560),(690,420))
pol('t',(690,560),(720,540),(900,590),(900,720),(670,720)); pol('d',(905,400),(1100,400),(1100,650),(905,650))
pol('f',(890,140),(1100,140),(1100,370),(890,370)); pol('e',(890,150),(990,155),(975,240),(985,270),(960,345),(890,350))
pol('c',(400,585),(560,560),(610,600),(610,730),(400,730)); pol('m',(430,740),(910,740),(910,860),(430,860)); pol('m',(580,0),(760,0),(760,70),(580,70)); pol('i',(0,0),(200,0),(200,115),(0,115)); pol('j',(0,660),(170,660),(170,860),(0,860))
bi=np.asarray(P)
jx=np.clip((UX+ruido*3).astype(int),0,1146); jy=np.clip((UY-ruido*3).astype(int),0,859)
b=bi[jy,jx].copy()
RE={1:'g',2:'e',3:'s',4:'b',5:'A',6:'d',7:'l',8:'v',9:'t',10:'n',11:'j'}
for i,p in L.items():
    q=dist(p); m=q<300+ruido*9
    g|=q<312+ruido*8
    b[m]=BI.index(RE[i])
q=dist(COV); b[q<150+ruido*8]=BI.index('l'); g|=q<150
q=dist((CX,CY)); g|=q<270; g&=~((q>188)&(q<236)); b[q<270]=BI.index('g')
g&=~((UX>930)&(UY>668)&(UY<745)); g&=~((UX>901)&(UX<913)&(UY<400))
# sem pedacinhos soltos
lab,n=N.label(g); t=N.sum(g,lab,range(1,n+1)); g&=np.isin(lab,[i+1 for i,v in enumerate(t) if v>25])
lago=(~g)&N.binary_fill_holes(g); lab,n=N.label(lago)
for i in range(1,n+1):
    if (lab==i).sum()<12: g[lab==i]=1
M=np.where(g,b,0)
# praia: a fila de fora vira areia nos biomas verdes
borda=g&~N.binary_erosion(g,np.ones((3,3)))
fora=N.binary_dilation(np.isin(lab*0+(~g)*1,[1]),np.ones((3,3)))
PR=BI.index('t')
longe=dist((CX,CY))>280
for ch in 'goskyfecaA' .replace('y','y'): M[borda&longe&(M==BI.index(ch))]=PR
# estradas (unidades do mapa)
def ent(i,k=30):
    p=L[i]; h=math.hypot(CX-p[0],CY-p[1]); return (p[0]+(CX-p[0])/h*k,p[1]+(CY-p[1])/h*k)
def sai(q):
    h=math.hypot(q[0]-CX,q[1]-CY); return (CX+(q[0]-CX)/h*29,CY+(q[1]-CY)/h*29)
E=[[sai(ent(1)),ent(1)],[sai((338,455)),(338,455),ent(4)],[(338,455),(285,400),(266,330),(256,282),ent(10)],
 [(338,455),(376,436),(424,424),(434,370),(440,300),ent(3)],[(434,372),(462,392),ent(5)],[(440,297),(484,306),(560,302),(610,326),ent(7)],
 [(610,326),(690,342),(757,332),ent(8)],[(410,541),(425,600),(480,615),(548,590),(600,520),(700,508),ent(2)],
 [(728,508),(735,585),ent(9)],[(735,585),(800,586),(880,560),ent(6)],[(424,424),(466,432),(515,440)]]
RIO=[[(363,170),(342,249),(318,270),(228,298),(130,296)],[(112,438),(192,443),(228,425),(254,430),(267,371)],[(254,430),(257,480),(284,520)],
 [(412,372),(416,410),(402,446),(397,500),(397,560),(410,612),(400,650)],[(530,218),(538,262),(560,285),(596,312)],[(687,399),(721,415),(726,456),(740,468),(752,448),(749,428)],[(1019,283),(964,311),(949,370)]]
LAG=[(652,402,16),(486,648,24),(417,329,8),(1019,283,13),(179,360,10),(272,441,10),(528,212,8)]
def seg(p,q,X,Y):
    dx,dy=q[0]-p[0],q[1]-p[1]; l=dx*dx+dy*dy or 1
    t=np.clip(((X-p[0])*dx+(Y-p[1])*dy)/l,0,1); return np.hypot(X-p[0]-t*dx,Y-p[1]-t*dy)
def perto(LL,x,y): return min(float(seg(p,q,x,y)) for l in LL for p,q in zip(l,l[1:]))
def ch(x,y):
    X,Z=mun((x,y)); i,j=int((X-x0)//C),int((Z-z0)//C)
    return BI[M[j,i]] if 0<=i<W and 0<=j<D and M[j,i] else '.'
def livre(x,y,r,praia=False):   # r em unidades
    if any(math.hypot(x-p[0],y-p[1])<65+r for p in L.values()): return False
    if math.hypot(x-CX,y-CY)<53+r or math.hypot(x-COV[0],y-COV[1])<30+r: return False
    if perto(E,x,y)<2.6+r or perto(RIO,x,y)<3+r or any(math.hypot(x-l[0],y-l[1])<l[2]+r+1 for l in LAG): return False
    return all(ch(x+cx*r,y+cy*r)!='.' for cx,cy in((0,0),(1,0),(-1,0),(0,1),(0,-1)))
# serras: linhas de picos (tipo: 0 marrom, 1 cinza com neve, 2 dourada, 3 escura)
def anel(p,r,a=0,b=360,n=14): return [(p[0]+r*math.cos(math.radians(a+(b-a)*i/n)),p[1]+r*math.sin(math.radians(a+(b-a)*i/n))) for i in range(n+1)]
SER=[(1,1.1,[(130,250),(140,190),(165,150),(230,134),(300,152)]),(1,1,[(392,238),(394,180),(430,164),(500,162),(565,166)]),(0,1,[(350,250),(300,300),(284,350),(272,390),(320,418)]),
 (0,1.15,[(362,418),(400,404)]),(0,1.15,[(440,410),(470,412),(500,428)]),(0,1.15,[(545,430),(570,470),(575,520),(556,545)]),(0,1.1,[(446,452),(480,464)]),(0,1,anel((CX,CY),63)),
 (0,1,[(575,556),(610,548),(650,560),(685,570)]),(3,.9,[(585,322),(620,345),(680,356),(745,350)]),(3,.7,[(761,180),(761,320)]),(3,1,[(800,185),(850,176),(880,215)]),
 (2,1.1,[(1035,180),(1062,220),(1072,270),(1052,315)]),(2,1.2,anel((985,522),80,0,360,24)),(1,1.4,anel((74,772),80,0,360,24)),(1,1.3,[(20,690),(60,680),(110,700)]),
 (3,1.2,[(600,20),(640,40),(690,42),(740,16)]),(0,1.2,[(450,840),(520,800),(580,815),(640,835),(720,815),(790,780),(850,815),(890,845)]),(1,1,[(30,40),(60,22),(90,45),(95,80)])]
pic=[]
for tp,f,l in SER:
    for p,q in zip(l,l[1:]):
        h=math.hypot(q[0]-p[0],q[1]-p[1]); n=max(1,int(h/13))
        for i in range(n):
            t=(i+.5)/n
            for r in(13*f,10*f,7*f):
                r*=random.uniform(.85,1.12); x=p[0]+(q[0]-p[0])*t+random.uniform(-2,2); y=p[1]+(q[1]-p[1])*t+random.uniform(-2,2)
                if livre(x,y,r*.75) or (tp in(1,3) and r<9*f and ch(x,y)!='.' and livre(x,y,0) and all(math.hypot(x-p_[0],y-p_[1])>66+r*.45 for p_ in L.values())) or (y>745 and x>400 and ch(x,y)!='.') and all(math.hypot(x-k[0],y-k[1])>(r+k[2])*.5 for k in pic): pic.append((x,y,r,tp)); break
# matas: letra do bioma -> (tipo, quantas por área)
MA={'k':('p',.95),'o':('m',.6),'g':('c',.3),'s':('v',.8),'c':('m',.85),'e':('l',.42),'y':('d',.16),'f':('c',.35),'v':('x',.3),'l':('x',.18),'n':('n',.42),'i':('n',.8),'t':('q',.3),'b':('p',.16),'d':('x',.16),'j':('n',.2)}
arv=[]; gr={}
for _ in range(30000):
    x,y=random.uniform(0,1147),random.uniform(0,860); c=ch(x,y)
    if c not in MA or random.random()>MA[c][1]: continue
    if c=='t' and not(680<x<900 and 555<y<725): continue
    k=(int(x/12),int(y/12))
    if any(math.hypot(x-q[0],y-q[1])<11.5 for i in(-1,0,1) for j in(-1,0,1) for q in gr.get((k[0]+i,k[1]+j),[])): continue
    if not livre(x,y,1.5) or any(math.hypot(x-q[0],y-q[1])<q[2]*.72 for q in pic): continue
    arv.append((x,y,MA[c][0])); gr.setdefault(k,[]).append((x,y))
VIL=[(205,412),(222,478),(376,474),(325,618),(676,384),(756,398),(845,570),(604,222),(1000,175),(560,560),(300,420),(262,362)]
VIL=[v for v in VIL if livre(*v,4)]
arv=[q for q in arv if all(math.hypot(q[0]-v[0],q[1]-v[1])>10 for v in VIL)]
# retângulos gulosos
usado=M==0; ret=[]
for j in range(D):
    i=0
    while i<W:
        if usado[j,i]: i+=1; continue
        c=M[j,i]; w=1
        while i+w<W and not usado[j,i+w] and M[j,i+w]==c and w<40: w+=1
        h=1
        while j+h<D and h<40 and not usado[j+h,i:i+w].any() and (M[j+h,i:i+w]==c).all(): h+=1
        usado[j:j+h,i:i+w]=1; ret.append((BI[c],i,j,w,h)); i+=w
# cantinhos: onde dois vizinhos em L são de outro chão, um triângulo arredonda a borda
can=[]
for j in range(1,D-1):
    for i in range(1,W-1):
        c=M[j,i]
        for dx in(-1,1):
            for dz in(-1,1):
                p,q=M[j,i+dx],M[j+dz,i]
                if p and p==q and p!=c and M[j,i-dx]==c and M[j-dz,i]==c and (c==0 or p<c): can.append((BI[p],i,j,dx,dz))
o=lambda v:('%.0f'%v)
def pts(l): return ' '.join(','.join(o(v) for v in mun(p)) for p in l)
s=open(sys.argv[2],'w')
s.write('-- Feito por teste/cont.py a partir do mapa ilustrado do site. Não mexer à mão.\nlocal C = {}\n')
s.write(f'C.X0, C.Z0, C.LADO, C.NX, C.NZ = {x0:.0f}, {z0:.0f}, {C:.0f}, {W}, {D}\n')
s.write('C.LUGAR = { '+', '.join('{ %s, %s }'%tuple(o(v) for v in mun(L[i])) for i in range(1,12))+' }\n')
s.write('C.COVIL = { %s, %s }\n'%tuple(o(v) for v in mun(COV)))
def tx(n,L_):
    s.write(f'C.{n} = table.concat({{\n'); 
    ln=''
    for q in L_:
        if len(ln)+len(q)>180: s.write(f'\t"{ln} ",\n'); ln=''
        ln+=(' ' if ln else '')+q
    s.write(f'\t"{ln}",\n}})\n')
# pontes: trechos de estrada em cima de água
PON=[]
for l in E:
    for p,q in zip(l,l[1:]):
        h=math.hypot(q[0]-p[0],q[1]-p[1]); n=int(h*S/6); ini=None
        for i in range(n+1):
            x,y=p[0]+(q[0]-p[0])*i/n,p[1]+(q[1]-p[1])*i/n
            m=ch(x,y)=='.' or perto(RIO,x,y)<3.4 or any(math.hypot(x-k[0],y-k[1])<k[2]+1 for k in LAG)
            if m and ini is None: ini=i
            if ini is not None and (not m or i==n):
                A_=mun((p[0]+(q[0]-p[0])*ini/n,p[1]+(q[1]-p[1])*ini/n)); B_=mun((x,y)); PON.append((*A_,*B_)); ini=None
print('pontes',len(PON))
tx('PONTE',[','.join(o(v) for v in q) for q in PON])
tx('CHAO',[f'{r[0]}{r[1]},{r[2]},{r[3]},{r[4]}' for r in ret])
tx('CANTO',[f'{r[0]}{r[1]},{r[2]},{r[3]},{r[4]}' for r in can])
tx('PICO',[f'{q[3]},'+','.join(o(v) for v in mun(q))+','+o(q[2]*S) for q in pic])
tx('MATA',[q[2]+','.join(o(v) for v in mun(q)) for q in arv])
for n,l in(('ESTRADA',E),('RIO',RIO)): s.write(f'C.{n} = {{\n'+''.join(f'\t"{pts(q)}",\n' for q in l)+'}\n')
s.write('C.LAGO = "'+' '.join(','.join(o(v) for v in mun(q))+','+o(q[2]*S) for q in LAG)+'"\n')
s.write('C.VILA = "'+' '.join(','.join(o(v) for v in mun(q)) for q in VIL)+'"\nreturn C\n'); s.close()
print('grade',W,D,'ret',len(ret),'cantos',len(can),'picos',len(pic),'arvores',len(arv),'vilas',len(VIL))
# prévia
K={'g':(103,169,75),'o':(120,140,60),'n':(235,243,250),'s':(44,117,67),'b':(142,100,74),'a':(226,200,140),'y':(206,180,84),'l':(74,46,42),'v':(74,68,96),'d':(120,84,64),'t':(228,208,156),'j':(138,128,112),'f':(120,170,80),'e':(190,116,56),'k':(50,100,64),'i':(225,235,245),'m':(110,100,90),'A':(236,230,205),'c':(96,120,50)}
z=6; I=Image.new('RGB',(W*z,D*z),(42,122,160)); d=ImageDraw.Draw(I)
for c,i,j,w,h in ret: d.rectangle([i*z,j*z,(i+w)*z-1,(j+h)*z-1],fill=K[c])
for c,i,j,dx,dz in can:
    a_=((i+(dx>0))*z,(j+(dz>0))*z); d.polygon([a_,((i+(dx<0))*z,a_[1]),(a_[0],(j+(dz<0))*z)],fill=K[c])
t=lambda p:((mun(p)[0]-x0)/C*z,(mun(p)[1]-z0)/C*z)
for l in RIO: d.line([t(p) for p in l],fill=(70,170,210),width=6)
for l in LAG: x,y=t(l);r=l[2]*S/C*z; d.ellipse([x-r,y-r,x+r,y+r],fill=(70,170,210))
for l in E: d.line([t(p) for p in l],fill=(160,120,80),width=4)
for q in arv: x,y=t(q); d.ellipse([x-2,y-2,x+2,y+2],fill=(30,70,30))
for q in pic:
    x,y=t(q); r=q[2]*S/C*z; d.polygon([(x-r,y+r*.6),(x+r,y+r*.6),(x,y-r)],fill=[(120,76,54),(160,165,175),(196,170,96),(60,54,64)][q[3]],outline=(30,20,20))
for i,p in L.items(): x,y=t(p); r=290/C*z; d.ellipse([x-r,y-r,x+r,y+r],outline=(255,255,255)); d.text((x,y),str(i),fill=(255,0,0))
for v in VIL: x,y=t(v); d.rectangle([x-4,y-4,x+4,y+4],fill=(255,220,120))
I.save('cont.png')
