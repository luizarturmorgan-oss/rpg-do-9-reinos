import re,json
s=open('node_modules/@rbxts/types/include/generated/None.d.ts').read()
s=re.sub(r'/\*.*?\*/','',s,flags=re.S)
cl={}
for m in re.finditer(r'^interface (\w+)(?:<[^\n]*?>)?(?: extends ([\w, <>]+?))? \{\n(.*?)^\}',s,flags=re.S|re.M):
    n,b,body=m.groups()
    pr={};me=[]
    for l in body.split('\n'):
        q=re.match(r'^    (readonly )?(\w+)(\?)?: (.*);$',l)
        f=re.match(r'^    (\w+)(<.*?>)?\(',l)
        if q and not q[2].startswith('_nominal'):
            t=q[4].strip()
            pr[q[2]]=('r' if q[1] else 'w')+t
        elif f: me.append(f[1])
        else:
            f=re.match(r'^    (\w+)(\?)?\s*:.*=>',l)
            if f: me.append(f[1])
    if n in cl: cl[n][1].update(pr);cl[n][2]+=me;continue
    cl[n]=[(b or '').split(',')[0].split('<')[0].strip(),pr,me]
e=open('node_modules/@rbxts/types/include/generated/enums.d.ts').read()
e=re.sub(r'/\*.*?\*/','',e,flags=re.S)
en={}
for m in re.finditer(r'^    export namespace (\w+) \{\n(.*?)^    \}',e,flags=re.S|re.M):
    en[m[1]]={x[1]:int(x[2]) for x in re.finditer(r'Name: "(\w+)";\s*Value: (-?\d+);',m[2])}
print(len(cl),len(en),cl['Weld'],cl['Part'][:2],list(cl['BasePart'][1].items())[:8],cl['Humanoid'][2][:20],en['Font'].get('Merriweather'))
json.dump({'c':cl,'e':en},open('api.json','w'))
def L(v):
    if isinstance(v,dict): return '{'+','.join('["%s"]=%s'%(k,L(x)) for k,x in v.items())+'}'
    if isinstance(v,list): return '{'+','.join(L(x) for x in v)+'}'
    if isinstance(v,int): return str(v)
    return json.dumps(v)
open('api.luau','w').write('return '+L({'c':cl,'e':en}))
