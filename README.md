# Mini-projet DevOps – Annuaire de contacts (Flask + CSV)

## Équipe
- Benyahia ibrahim elkhalil
- Belabed Abdelaziz ibrahim

## Dépôt
- Code source : https://github.com/ibrahim4informatics/tp_deveops
- Image Docker (GHCR) : `ghcr.io/ibrahim4informatics/tp_deveops` (tags `latest` et SHA du commit)
- Pipeline : https://github.com/ibrahim4informatics/tp_deveops/actions

## Description
Application web Flask de gestion d'un annuaire de contacts. Les contacts (id, nom, prénom, téléphone, email)
sont stockés dans un fichier CSV. Le projet met en place une chaîne DevOps complète : tests automatisés,
conteneurisation Docker avec volume persistant, et pipeline CI/CD GitHub Actions qui publie l'image sur
GitHub Container Registry (GHCR).

### Technologies
| Outil | Rôle |
|---|---|
| Python 3.12 / Flask | Application web |
| pytest | Tests unitaires |
| Docker | Conteneurisation (image `python:3.12-slim`) + volume pour les données |
| GitHub Actions | Pipeline CI/CD (Build → Test → Deploy) |
| GHCR | Registre où est publiée l'image |

### Routes de l'application
| Méthode | Route | Description |
|---|---|---|
| GET | `/` | Affiche la liste des contacts et le formulaire d'ajout |
| POST | `/ajouter` | Ajoute un contact (tous les champs obligatoires, sinon erreur 400) |
| POST | `/supprimer/<id>` | Supprime le contact correspondant |

Le chemin du fichier CSV est configurable via la variable d'environnement `CSV_FILE`
(par défaut `contacts.csv` ; dans Docker : `/app/data/contacts.csv`).

## Structure du projet
```
.
├── app.py                      # Application Flask (/, /ajouter, /supprimer)
├── contacts.csv                # Données initiales
├── requirements.txt            # Dépendances (Flask, pytest)
├── test_app.py                 # 4 tests pytest
├── Dockerfile                  # Construction de l'image Docker
├── .dockerignore               # Fichiers exclus de l'image
├── .gitignore                  # Fichiers non suivis par Git
├── .github/workflows/ci-cd.yml # Pipeline GitHub Actions (Build -> Test -> Deploy)
└── docs/                       # Captures d'écran du rapport
```

## Tests
`test_app.py` contient 4 tests ; chacun utilise un fichier CSV temporaire (`tmp_path`) pour ne pas modifier les vraies données :

| Test | Vérifie |
|---|---|
| `test_page_accueil_lit_csv` | La page d'accueil affiche les contacts lus dans le CSV |
| `test_ajouter_contact_persiste_dans_csv` | Un contact ajouté apparaît sur la page et est écrit dans le CSV |
| `test_ajouter_contact_incomplet` | Un formulaire incomplet renvoie une erreur 400 |
| `test_supprimer_contact_met_a_jour_csv` | Un contact supprimé disparaît de la page |

## Lancer en local (sans Docker)
```bash
pip install -r requirements.txt
pytest -v
python app.py          # http://localhost:5000
```

## Lancer avec Docker
```bash
docker build -t annuaire .
docker volume create contacts-data
docker run -d --name annuaire -p 5000:5000 -v contacts-data:/app/data annuaire
# http://localhost:5000

# Test de persistance
docker stop annuaire && docker rm annuaire
docker run -d --name annuaire -p 5000:5000 -v contacts-data:/app/data annuaire
# les contacts ajoutés sont toujours présents
```

## Utiliser l'image publiée sur GHCR
```bash
docker pull ghcr.io/ibrahim4informatics/tp_deveops:latest
docker run -d --name annuaire -p 5000:5000 -v contacts-data:/app/data ghcr.io/ibrahim4informatics/tp_deveops:latest
```
> Le package est public : aucune connexion n'est nécessaire pour faire le `docker pull`.

## Pipeline CI/CD (GitHub Actions)
À chaque `git push` sur `main` :
1. **Build** : construction de l'image et publication sur GHCR (`ghcr.io/ibrahim4informatics/tp_deveops`), avec le tag SHA du commit.
2. **Test** : exécution de `pytest` dans l'image publiée.
3. **Deploy** : `docker pull`, démarrage du conteneur avec le volume `contacts-data`, vérification du port 5000 et de la persistance des données, puis publication du tag `latest` (seulement si tout a réussi).

## Captures d'écran
### Pipeline : Build → Test → Deploy (3 étapes en vert)
[Voir l'exécution](https://github.com/ibrahim4informatics/tp_deveops/actions/runs/48973024493)

![Pipeline CI/CD réussi](docs/pipeline.jpg)

### Image publiée dans GHCR (tags `latest` + SHA du commit)
[Voir le package](https://github.com/ibrahim4informatics/tp_deveops/pkgs/container/tp_deveops)

![Image publiée sur GHCR](docs/ghcr-package.jpg)

## Difficultés rencontrées et solutions
| Difficulté | Solution |
|---|---|
| Le nom d'image GHCR doit être en minuscules | Conversion avec `${GITHUB_REPOSITORY,,}` |
| Monter un seul fichier CSV en volume est fragile (Docker crée un dossier si le fichier n'existe pas) | Chemin du CSV rendu configurable (`CSV_FILE`) et volume monté sur le dossier `/app/data` |
| L'application met quelques secondes à démarrer dans le job Deploy | Vérification avec `curl --retry` (10 nouvelles tentatives) |
| Droits d'écriture sur GHCR | `permissions: packages: write` dans le workflow |
| Push vers GHCR refusé (`error from registry: denied`) alors que la connexion réussissait : le package existait déjà sans être lié au dépôt | Paramètres du package → *Manage Actions access* → ajout du dépôt avec le rôle *Write* |
| Premier pipeline en échec : le workflow a été poussé avant le `Dockerfile` | Ajout du `Dockerfile` et du `.dockerignore` dans un commit suivant |
| Job Deploy : `invalid reference format` sur `docker pull` (nom d'image vide) | Un job ne peut lire les `outputs` que des jobs listés dans son `needs` : `needs: [build, test]` au lieu de `needs: test` |
