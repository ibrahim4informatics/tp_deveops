# Mini-projet DevOps – Annuaire de contacts (Flask + CSV)

## Équipe
- NOM Prénom
- NOM Prénom

## Dépôt
https://github.com/<utilisateur>/<depot>

## Structure du projet
```
.
├── app.py                      # Application Flask (/, /ajouter, /supprimer)
├── contacts.csv                # Données initiales
├── requirements.txt            # Dépendances (Flask, pytest)
├── test_app.py                 # 4 tests pytest
├── Dockerfile                  # Construction de l'image Docker
├── .dockerignore               # Fichiers exclus de l'image
└── .github/workflows/ci-cd.yml # Pipeline GitHub Actions (Build -> Test -> Deploy)
```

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

## Pipeline CI/CD (GitHub Actions)
À chaque `git push` sur `main` :
1. **Build** : construction de l'image et publication sur GHCR (`ghcr.io/<utilisateur>/<depot>`).
2. **Test** : exécution de `pytest` dans l'image publiée.
3. **Deploy** : `docker pull`, démarrage du conteneur avec le volume `contacts-data`, vérification du port 5000 et de la persistance des données.

## Captures d'écran
- Pipeline (3 étapes en vert) : _à ajouter_
- Image publiée dans GHCR (onglet Packages) : _à ajouter_

## Difficultés rencontrées et solutions
| Difficulté | Solution |
|---|---|
| Le nom d'image GHCR doit être en minuscules | Conversion avec `${GITHUB_REPOSITORY,,}` |
| Monter un seul fichier CSV en volume est fragile (Docker crée un dossier si le fichier n'existe pas) | Chemin du CSV rendu configurable (`CSV_FILE`) et volume monté sur le dossier `/app/data` |
| L'application met quelques secondes à démarrer dans le job Deploy | Boucle de vérification avec `curl` (10 tentatives) |
| Droits d'écriture sur GHCR | `permissions: packages: write` dans le workflow |
| Push vers GHCR refusé (`error from registry: denied`) alors que la connexion réussissait : le package existait déjà sans être lié au dépôt | Paramètres du package → *Manage Actions access* → ajout du dépôt avec le rôle *Write* |
| Job Deploy : `invalid reference format` sur `docker pull` (nom d'image vide) | Un job ne peut lire les `outputs` que des jobs listés dans son `needs` : `needs: [build, test]` au lieu de `needs: test` |
