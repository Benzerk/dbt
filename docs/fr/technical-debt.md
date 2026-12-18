# Mémo de dette technique

[English version](../en/technical-debt.md)

## Périmètre

Ce mémo recense les risques de maintenance connus des scripts locaux d'aide à dbt et de l'installation des dépendances. Il décrit des faits et des améliorations actionnables ; il n'indique pas que ces sujets ont déjà été planifiés ou corrigés.

Date de documentation : 18-Dec-2026.

## Priorité haute

### Conserver la sélection dbt dans un tableau d'arguments

- Emplacement : [make.sh](../../scripts/make.sh)
- Problème : la valeur de `--select` est stockée dans la chaîne `selection`, puis développée sans guillemets.
- Risque : les espaces dans une sélection de modèles peuvent séparer la valeur en arguments involontaires.
- Action : construire `selection_args=(--select "$2")` et développer avec `"${selection_args[@]}"`.

### Protéger la réinstallation du virtualenv

- Emplacement : [install.sh](../../scripts/install.sh)
- Problème : l'installation utilise `rm -rf` sur le virtualenv configuré avant de le recréer.
- Risque : une réinstallation pendant l'activation laisse l'état du shell et le virtualenv incohérents.
- Action : détecter un virtualenv actif correspondant à la cible configurée et arrêter avec une instruction explicite de désactivation.

### Rendre la désactivation autonome lors du sourcing

- Emplacement : [deactivate.sh](../../scripts/deactivate.sh)
- Problème : le script suppose que `local_logs_dir` a été chargé précédemment et ne charge pas lui-même la configuration partagée.
- Risque : sourcer le script sans activation préalable peut produire un chemin de nettoyage invalide ou involontaire.
- Action : charger et valider `config.sh`, puis protéger le nettoyage par une vérification explicite du répertoire.

## Priorité moyenne

### Vérifier l'activation du virtualenv

- Emplacement : [activate.sh](../../scripts/activate.sh)
- Problème : la commande `source Scripts/activate` n'est pas vérifiée avant de poursuivre.
- Risque : le script peut continuer avec un environnement Python inutilisable ou incorrect.
- Action : vérifier le script d'activation et les chemins résultants `VIRTUAL_ENV`, Python et dbt.

### Durcir la configuration de l'agent SSH

- Emplacement : [activate.sh](../../scripts/activate.sh)
- Problème : `ssh-agent`, `ssh-add` et le test SSH vers GitHub sont appelés avec une gestion optimiste des erreurs.
- Risque : l'installation SSH peut échouer tandis que l'activation se poursuit.
- Action : contrôler chaque code de retour et afficher une erreur précise en cas d'échec.

### Améliorer l'unicité et la gestion des logs

- Emplacement : [dbt_operations.sh](../../scripts/dbt_operations.sh)
- Problème : les noms de logs utilisent un horodatage à la seconde près et le script suppose que le répertoire existe déjà.
- Risque : plusieurs opérations dans la même seconde peuvent écraser leurs logs ; un répertoire absent ou non inscriptible peut provoquer un échec partiel.
- Action : inclure l'opération ou un suffixe résistant aux collisions dans le nom, créer et valider le répertoire, puis tester l'écriture avant l'exécution dbt.

### Ajouter des tests shell automatisés

- Périmètre : tous les scripts
- Problème : le dépôt ne contient ni suite de tests ni workflow CI.
- Risque : le parsing des arguments, les contrats d'exécution et le comportement des scripts sourcés peuvent régresser sans détection.
- Action : ajouter des tests Bash ciblés sur les modes, `--select`, `--vars`, le mode strict, les virtualenv actifs et les contrats sourcé/exécuté.

## Maintenance et architecture

### Réévaluer les verrouillages temporaires des dépendances

- Emplacement : [requirements.txt](../../config/requirements.txt)
- Problème : dbt et les dépendances du connecteur sont explicitement épinglés, notamment pour les contournements temporaires de `chardet` et `snowflake-connector-python`.
- Risque : les versions deviennent obsolètes sans processus imposant leur réévaluation périodique.
- Action : réinstaller périodiquement et vérifier les warnings, puis retirer ou mettre à jour chaque contournement après un contrôle d'implémentation et de compatibilité.

### Séparer les valeurs par défaut du poste des surcharges locales

- Emplacement : [config.sh](../../config/config.sh)
- Problème : les paramètres propres au poste sont présents dans la configuration suivie.
- Risque : les variables shell existantes sont écrasées et les autres environnements doivent modifier des fichiers suivis.
- Action : conserver dans Git des valeurs sûres et un modèle, tout en chargeant les surcharges locales depuis un fichier ignoré ou des variables d'environnement documentées.

### Réduire la dérive de la documentation bilingue

- Périmètre : [README.md](../../README.md), [architecture anglaise](../en/architecture.md) et [architecture française](architecture.md)
- Problème : une documentation équivalente est maintenue dans des fichiers anglais et français séparés.
- Risque : une évolution fonctionnelle peut mettre à jour une seule langue ou laisser des exemples incohérents.
- Action : mettre à jour les deux versions dans le même changement et utiliser une vérification qui compare les sections obligatoires et les liens.
