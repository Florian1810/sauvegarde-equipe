#!/usr/bin/env bash
# Affiche la preuve de restauration qui justifie la décision.
# Usage : afficher_preuve VERDICT ENVIRONNEMENT IDENTIFIANT RAISON
#   GO   -> la preuve retenue
#   STOP -> la preuve manquante
afficher_preuve() {
    if [[ $# -ne 4 ]]; then
        printf 'Usage : afficher_preuve VERDICT ENVIRONNEMENT IDENTIFIANT RAISON\n' >&2
        return 2
    fi
    local verdict=$1 environnement=$2 identifiant=$3 raison=$4
    case "$verdict" in
        GO)   printf 'Preuve retenue : %s · %s · %s\n' "$environnement" "$identifiant" "$raison" ;;
        STOP) printf 'Preuve manquante : %s · %s · %s\n' "$environnement" "$identifiant" "$raison" ;;
        *)
            printf 'Verdict inconnu : %s\n' "$verdict" >&2
            return 2
            ;;
    esac
}
