#!/usr/bin/env bash
set -u

if [[ $# -ne 3 && $# -ne 4 ]]; then
    printf 'Usage : bash %s INVENTAIRE JOURNAL ENVIRONNEMENT [RESTAURATIONS]\n' "$0" >&2
    exit 2
fi

inventaire=$1
journal=$2
environnement=$3
restaurations=${4:-}
if [[ ! -r "$inventaire" || ! -r "$journal" ]]; then
    printf 'Inventaire ou journal illisible.\n' >&2
    exit 2
fi
if [[ -n "$restaurations" && ! -r "$restaurations" ]]; then
    printf 'Journal des restaurations illisible.\n' >&2
    exit 2
fi

source "$(dirname "${BASH_SOURCE[0]}")/afficher-preuve.sh"

fichiers=("$inventaire" "$journal")
if [[ -n "$restaurations" ]]; then
    fichiers+=("$restaurations")
fi

sortie=$(awk -F '\t' -v environnement="$environnement" '
    BEGIN {
        # Services dont la sauvegarde doit aussi avoir été restaurée avec succès.
        restauration_requise["inscriptions"] = 1
    }

    FILENAME == ARGV[1] {
        if ($0 != "" && !($0 in attendu)) {
            attendu[$0] = 1
            ordre[++nombre] = $0
        }
        next
    }

    FILENAME == ARGV[2] {
        if ($3 in attendu && $2 == environnement) {
            if (!($3 in heure) || $1 >= heure[$3]) {
                heure[$3] = $1
                statut[$3] = $4
                identifiant[$3] = $5
            }
        }
        next
    }

    # Journal des restaurations : heure, environnement, service, identifiant, statut.
    $3 in restauration_requise && $2 == environnement {
        cle = $3 SUBSEP $4
        if (!(cle in heure_restau) || $1 >= heure_restau[cle]) {
            heure_restau[cle] = $1
            statut_restau[cle] = $5
        }
    }

    END {
        if (nombre == 0) {
            print "Inventaire vide." > "/dev/stderr"
            exit 2
        }
        restaurations_ok = 1
        for (i = 1; i <= nombre; i++) {
            service = ordre[i]
            if (service in statut) {
                printf "%s : %s (%s)\n", service, statut[service], heure[service]
                if (statut[service] == "OK") {
                    succes++
                }
            } else {
                printf "%s : ABSENT\n", service
            }

            if (!(service in restauration_requise)) {
                continue
            }
            # Chaque ligne PREUVE transmet au rapport : verdict, environnement, identifiant, raison.
            if (!(service in statut)) {
                printf "%s : restauration non vérifiable, aucune sauvegarde\n", service
                printf "PREUVE\tSTOP\t%s\t-\taucune sauvegarde de %s\n", environnement, service
                restaurations_ok = 0
                continue
            }
            id = identifiant[service]
            cle = service SUBSEP id
            if (!(cle in statut_restau)) {
                printf "%s : restauration ABSENTE pour %s\n", service, id
                printf "PREUVE\tSTOP\t%s\t%s\taucune restauration\n", environnement, id
                restaurations_ok = 0
            } else if (statut_restau[cle] != "OK") {
                printf "%s : restauration %s pour %s (%s)\n", service, statut_restau[cle], id, heure_restau[cle]
                printf "PREUVE\tSTOP\t%s\t%s\trestauration %s (%s)\n", environnement, id, statut_restau[cle], heure_restau[cle]
                restaurations_ok = 0
            } else {
                printf "%s : restauration OK pour %s (%s)\n", service, id, heure_restau[cle]
                printf "PREUVE\tGO\t%s\t%s\trestauration OK (%s)\n", environnement, id, heure_restau[cle]
            }
        }
        go = (succes == nombre && restaurations_ok)
        printf "%s : %d/%d sauvegardes OK (%s)\n",
            go ? "GO" : "STOP", succes, nombre, environnement
        exit (go ? 0 : 1)
    }
' "${fichiers[@]}")
code=$?

# Les lignes PREUVE sont confiées à afficher_preuve, les autres sont recopiées.
if [[ -n "$sortie" ]]; then
    while IFS= read -r ligne; do
        if [[ "$ligne" == PREUVE$'\t'* ]]; then
            IFS=$'\t' read -r _ verdict env_preuve id_preuve raison <<< "$ligne"
            afficher_preuve "$verdict" "$env_preuve" "$id_preuve" "$raison"
        else
            printf '%s\n' "$ligne"
        fi
    done <<< "$sortie"
fi
exit "$code"
