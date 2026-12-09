# Git A3 · Contrôle des sauvegardes d’Inscriptions

- URL de notre dépôt GitHub public https://github.com/Florian1810/sauvegarde-equipe.git
- Participant 1 · Nom : Marquez · Prénom : Florian · Compte GitHub : Florian1810
- Participant 2 · Nom : Salfati · Prénom : Mattieu · Compte GitHub : mattieusalfati2314

## Partie 1 · Version figée à 11 h 50

### Q1 · Travail avec l’IA

- Consigne donnée : j'ai demandé à l'IA de modifier `scripts/verifier-sauvegardes.sh` pour ajouter Inscriptions et vérifier que la restauration a réussi pour l'identifiant exact de sa sauvegarde.

- Contraintes à préserver : garder les 3 arguments existants, les codes 0/1/2, le format de la ligne GO/STOP et le comportement de Portail et Connexion. Une restauration d'un autre identifiant ou en échec doit donner STOP avec une explication.

- Proposition retenue : j'ai gardé la proposition après avoir relu le diff. Elle retient l'identifiant (colonne 5 du journal) et compare service + identifiant dans le journal des restaurations. Je l'ai découpée en 2 commits

- **Vérification :**
  - `bash tests/test-controle.sh` → les 3 cas historiques restent OK ;
  - `restaurations-ok.tsv` → GO 3/3, code 0 ;
  - `restaurations-absentes.tsv` → STOP, code 1 (seule la sauvegarde de la veille INS-20261208-001 a été restaurée, pas INS-20261209-001) ;
  - `restaurations-echec.tsv` → STOP, code 1.
- **Point relevé :** sans 4e argument, le verdict est STOP, donc le job CI actuel (3 arguments) affichera STOP.

- **Partie de Mattieu (tests) :** j'ai demandé à l'IA d'écrire dans `tests/test-controle.sh` les 3 cas de restauration (ok, absente, échec) sur le modèle des tests existants, sans toucher au script. Contrainte : vérifier le code de sortie **et** les lignes exactes du rapport (`grep -Fxq`), garder les 3 tests historiques. Vérification : sur l'ancien script de `main`, les nouveaux tests échouent (3 OK puis arrêt, l'ancien script refuse le 4e argument) ; sur la branche de Florian, 6 OK et code 0.

### Q2 · Commits et pull request

- **Florian (Florian1810)** :
  - `2b12aec` · ajoute `inscriptions` à `config/services-production.txt` ;
  - `c969b77` · ajoute dans `scripts/verifier-sauvegardes.sh` le 4e argument (journal des restaurations) et la vérification de restauration pour l'identifiant exact.
  - Découpage : la liste des services d'un côté, la règle de contrôle de l'autre, pour relire et annuler chaque partie séparément.
- **Mattieu (mattieusalfati2314)** :
  - `d53bb04` · ajoute 3 cas à la fin de `tests/test-controle.sh` (restaurations-ok → GO code 0, restaurations-absentes → STOP code 1, restaurations-echec → STOP code 1).
  - Découpage : les tests sont dans un commit séparé du code, ce qui permet de montrer qu'ils échouent sur l'ancien script et passent sur le nouveau.
- Pull request : https://github.com/Florian1810/sauvegarde-equipe/pull/1
- Revue : Mattieu a rejoué `restaurations-echec.tsv` sur la branche → `inscriptions : restauration ECHEC pour INS-20261209-001 (03:06)`, `STOP : 3/3 sauvegardes OK (production)`, code 1. Comportement conforme. Suite complète : 6 OK, code 0.

### Q3 · Décision de livraison

- SHA testé : `d53bb04` (tête de la branche `inscriptions/controle-restauration`, contrôle + tests).
- Commande : `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/<journal>`
  - `restaurations-ok.tsv` → `GO : 3/3 sauvegardes OK (production)`, code 0 ;
  - `restaurations-absentes.tsv` → `inscriptions : restauration ABSENTE pour INS-20261209-001`, STOP, code 1 ;
  - `restaurations-echec.tsv` → `inscriptions : restauration ECHEC pour INS-20261209-001 (03:06)`, STOP, code 1.
- `bash tests/test-controle.sh` → 6 OK, code 0.
- Décision : **GO** pour livrer cette version du contrôle : les 3 journaux donnent le verdict attendu et les tests passent. Réserve : le job CI appelle encore le script avec 3 arguments, sans journal de restauration, donc il affichera STOP tant qu'il n'est pas mis à jour.

## Partie 2 · Incident Inscriptions

### Q4 · Hypothèse et reproduction

- Hypothèse : le GO vient d'une restauration réussie en **recette** (03:25) prise pour une preuve en **production**, alors que l'essai en production a échoué (03:00) pour le même identifiant `INS-20261209-001`.
- Vérification : rejouer le ticket sur la version du matin (`60ca050`) avec `production`.
- Résultat : `restauration ECHEC pour INS-20261209-001 (03:00)`, **STOP**, code 1. Le témoin donne GO, code 0. Notre contrôle filtre déjà par environnement, donc le verdict est fiable.

### Q5 · Reprise du contrôle

- Commit du matin repris : `60ca050` (branche `livraison-matin`), avec `git switch -c incident origin/livraison-matin`.
- Changement dans le contrôle : la sélection de la preuve était déjà correcte (seules les restaurations de l'environnement demandé comptent). Nous avons ajouté :
  - des tests ticket → STOP et témoin → GO (`6928a5b`, Florian) ;
  - la fonction `afficher_preuve` qui affiche l'environnement et l'identifiant de la preuve (`168a610`, Mattieu) ;
  - l'appel de cette fonction depuis le contrôle (`fd69eb9`, Florian).
- SHA du commit de reprise : `fd69eb9`.

### Q6 · Résultats et décision

- Ticket (`restaurations-ticket.tsv`) : `Preuve manquante : production · INS-20261209-001 · restauration ECHEC (03:00)`, **STOP**, code 1.
- Témoin (`restaurations-temoin.tsv`) : `Preuve retenue : production · INS-20261209-001 · restauration OK (03:00)`, **GO**, code 0.
- Tests : 11 OK (`test-controle.sh` + `test-affichage.sh`).
- Décision transmise : STOP. Ne pas lancer la restauration d'Inscriptions en production : l'essai en production a échoué. La réussite de 03:25 a eu lieu en recette et ne prouve rien pour la production.
- Prochaine action : refaire un essai de restauration de `INS-20261209-001` en production et ne restaurer que s'il réussit.