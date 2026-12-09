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

### Q2 · Commits et pull request

- Pour chaque membre : identifiant GitHub, SHA personnel, changement précis dans le diff et raison de ce découpage 
- Lien de notre pull request
- Retour reçu ou contrôle réellement rejoué en revue

### Q3 · Décision de livraison

- SHA du code testé avant la rédaction de cette réponse
- Commandes, journaux, verdicts et codes de sortie
- Décision GO ou STOP et preuve éventuellement manquante
