
FROM python:3.12-slim


WORKDIR /app


COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt


COPY . .

ENV CSV_FILE=/app/data/contacts.csv
RUN mkdir -p /app/data && cp contacts.csv /app/data/contacts.csv


VOLUME ["/app/data"]


EXPOSE 5000


CMD ["python", "app.py"]
