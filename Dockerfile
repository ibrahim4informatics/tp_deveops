# 1. Image de base : Python 3.12 version "slim" (légère)
FROM python:3.12-slim

# 2. Dossier de travail dans le conteneur
WORKDIR /app

# 3. Copier d'abord requirements.txt puis installer les dépendances
#    (Docker garde cette couche en cache tant que requirements.txt ne change pas)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 4. Copier le reste du code source
COPY . .

# 5. Le fichier CSV sera stocké dans /app/data (c'est ce dossier qu'on monte en volume)
ENV CSV_FILE=/app/data/contacts.csv
RUN mkdir -p /app/data && cp contacts.csv /app/data/contacts.csv

# 6. Déclarer le dossier de données comme volume
VOLUME ["/app/data"]

# 7. L'application écoute sur le port 5000
EXPOSE 5000

# 8. Commande lancée au démarrage du conteneur
CMD ["python", "app.py"]
