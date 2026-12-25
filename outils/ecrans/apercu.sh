#!/bin/sh
# Aperçu hors jeu : sh outils/ecrans/apercu.sh <croisiere|approche|sol|froid|panne> <ECRAN…> puis http://localhost:3040/jeu/index.html?e=ECRAN_1
cd "$(dirname "$0")/../.."; e=$1; shift
mkdir -p efm/build/etats visionneuse/jeu/apercu
[ -f efm/build/etats/$e.txt ] || ./efm/build/banc.exe etat efm/build/etats/$e.txt $e >/dev/null
cat efm/build/etats/$e.txt outils/ecrans/nav_exemple.txt > efm/build/etats/x_$e.txt
for n in "$@"; do "/g/DCS World/bin/luae.exe" outils/ecrans/apercu_jeu.lua efm/build/etats/x_$e.txt visionneuse/jeu/apercu/$n.json $n $PLUS & done; wait
