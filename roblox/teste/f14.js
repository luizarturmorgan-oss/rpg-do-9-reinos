// fotos do continente inteiro e de alguns lugares
const L=JSON.parse(require('fs').readFileSync('lug.json')),k=2;const v={width:1280,height:800};
const c=(de,pa,o)=>p=>p.evaluate(async a=>{const j=await(await fetch('/m.json')).json();cena2(j.p.filter(q=>q.t<.9),1280,800,...a)},[de,pa,Object.assign({ceu:0x4f8fd8,nev:0xc4dcf4,cs:0xffeccc,sol:[-.5,.7,.5],nuv:0xffffff,fora:0xcfe0f4,am:0x6a6654,br:2.6,ex:1,f0:500,f1:3500,bl:.1,lp:0},o||{})]);
const T={topo:{o:'k_topo.png',k,v,f:c([1080,4900,60],[1080,0,-400],{f0:9000,f1:20000,fov:52})},obl:{o:'k_obl.png',k,v,f:c([900,1500,2300],[950,0,-500],{f0:3000,f1:9000})},
serra:{o:'k_serra.png',k,v,f:c([420,60,330],[-40,30,-120])},norte:{o:'k_norte.png',k,v,f:c([250,150,-900],[900,20,-1500])},rio:{o:'k_rio.png',k,v,f:c([330,34,-250],[330,8,-420])}};
require('./foto')((process.argv[2]||Object.keys(T).join()).split(',').map(q=>T[q])).then(()=>process.exit());
