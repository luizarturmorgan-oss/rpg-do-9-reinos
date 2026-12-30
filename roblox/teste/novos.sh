r(){ timeout 110 node t$1.mjs $2 > n_$1_$2 2>&1; }
r 15 1 & r 15 2 & r 15 11 & r 16 0 & wait
r 16 1 & r 17 0 & r 17 1 & wait
for f in n_*; do echo "=== $f"; cut -c1-600 $f; done
