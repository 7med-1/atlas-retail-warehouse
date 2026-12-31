FROM python:3.12-slim
WORKDIR /app
ENV DBT_SEND_ANONYMOUS_USAGE_STATS=false PYTHONUNBUFFERED=1
COPY requirements.txt .
COPY etl/requirements.txt etl/
RUN pip install --no-cache-dir -r requirements.txt
COPY etl/main.py etl/
COPY warehouse/ warehouse/
WORKDIR /app/warehouse
CMD ["sh", "-ec", "python ../etl/main.py && dbt build --profiles-dir . && dbt docs generate --profiles-dir ."]
