#!/usr/bin/env bash
set -eu

source scripts/afficher-preuve.sh

# Exemple GO (témoin) : la preuve retenue est affichée.
resultat=$(afficher_preuve GO production INS-20261209-001 "restauration OK (03:00)")
[[ "$resultat" == 'Preuve retenue : production · INS-20261209-001 · restauration OK (03:00)' ]]
printf 'OK : GO affiche la preuve retenue.\n'

# Exemple STOP (ticket) : la preuve manquante est affichée.
resultat=$(afficher_preuve STOP production INS-20261209-001 "restauration ECHEC (03:00)")
[[ "$resultat" == 'Preuve manquante : production · INS-20261209-001 · restauration ECHEC (03:00)' ]]
printf 'OK : STOP affiche la preuve manquante.\n'

# Un appel incomplet est refusé avec le code 2.
code=0
afficher_preuve GO production 2>/dev/null || code=$?
[[ "$code" -eq 2 ]]
printf 'OK : un appel incomplet est refusé.\n'
