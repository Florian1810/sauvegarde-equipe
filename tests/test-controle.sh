#!/usr/bin/env bash
set -eu

controle=scripts/verifier-sauvegardes.sh
inventaire=tests/fixtures/services-initial.txt

resultat=$(bash "$controle" "$inventaire" tests/fixtures/production-ok.tsv production)
printf '%s\n' "$resultat" | grep -Fxq 'GO : 2/2 sauvegardes OK (production)'
printf 'OK : les deux sauvegardes attendues sont présentes.\n'

code=0
resultat=$(bash "$controle" "$inventaire" tests/fixtures/production-incomplete.tsv production) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'connexion : ABSENT'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 1/2 sauvegardes OK (production)'
printf 'OK : un service absent déclenche STOP.\n'

code=0
resultat=$(bash "$controle" "$inventaire" tests/fixtures/production-echec.tsv production) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'connexion : ECHEC (01:07)'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 1/2 sauvegardes OK (production)'
printf 'OK : le dernier échec du service déclenche STOP.\n'

inventaire_prod=config/services-production.txt

# Cas 1 : restauration OK -> GO
code=0
resultat=$(bash "$controle" "$inventaire_prod" journaux/nuit.tsv production journaux/restaurations-ok.tsv) || code=$?
[[ "$code" -eq 0 ]]
printf '%s\n' "$resultat" | grep -Fxq 'GO : 3/3 sauvegardes OK (production)'
printf 'OK : une restauration réussie du bon identifiant donne GO.\n'

# Cas 2 : restauration absente -> STOP
code=0
resultat=$(bash "$controle" "$inventaire_prod" journaux/nuit.tsv production journaux/restaurations-absentes.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : restauration ABSENTE pour INS-20261209-001'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 3/3 sauvegardes OK (production)'
printf 'OK : une restauration absente donne STOP.\n'

# Cas 3 : restauration en échec -> STOP
code=0
resultat=$(bash "$controle" "$inventaire_prod" journaux/nuit.tsv production journaux/restaurations-echec.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : restauration ECHEC pour INS-20261209-001 (03:06)'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 3/3 sauvegardes OK (production)'
printf 'OK : une restauration en échec donne STOP.\n'

# Ticket : échec en production (03:00), réussite en recette (03:25) -> STOP.
# La preuve de recette ne doit pas compter pour la production.
code=0
resultat=$(bash "$controle" "$inventaire_prod" journaux/nuit.tsv production journaux/restaurations-ticket.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : restauration ECHEC pour INS-20261209-001 (03:00)'
printf '%s\n' "$resultat" | grep -Fxq 'Preuve manquante : production · INS-20261209-001 · restauration ECHEC (03:00)'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 3/3 sauvegardes OK (production)'
printf 'OK : une restauration réussie en recette ne prouve rien en production.\n'

# Témoin : restauration réussie en production -> GO.
code=0
resultat=$(bash "$controle" "$inventaire_prod" journaux/nuit.tsv production journaux/restaurations-temoin.tsv) || code=$?
[[ "$code" -eq 0 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : restauration OK pour INS-20261209-001 (03:00)'
printf '%s\n' "$resultat" | grep -Fxq 'Preuve retenue : production · INS-20261209-001 · restauration OK (03:00)'
printf '%s\n' "$resultat" | grep -Fxq 'GO : 3/3 sauvegardes OK (production)'
printf 'OK : le témoin sain donne GO.\n'
