# roda tudo em lotes de 4 e mostra só o fim de cada um
r(){ n=$1; shift; timeout 110 node "$@" >o_$n 2>&1; }
r 3a t3a.mjs & r 9 t9.mjs & r 10 t10.mjs & r 11 t11.mjs & wait
r 12a t12.mjs 0 & r 12b t12.mjs 1 & r 14 t14.mjs & r ia ti.mjs 0 & wait
r 3b1 t3b.mjs 7 9 & r 3b2 t3b.mjs 10 12 & r 3b3 t3b.mjs 13 15 & r 3b4 t3b.mjs 16 17 & wait
r ib ti.mjs 1 & r 8a t8.mjs humano guerreiro & r 8b t8.mjs elfo arqueiro & r 8c t8.mjs vampiro mago & wait
for i in 3a 9 10 11 12a 12b 14 ia ib 3b1 3b2 3b3 3b4 8a 8b 8c; do echo "== $i $(grep -c . o_$i) $(grep -o 'ERROS.*\|^ERRO.*' o_$i | head -2 | cut -c1-300)"; done
