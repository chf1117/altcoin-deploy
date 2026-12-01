FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends bash curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY deploy/container/requirements-docker.txt /tmp/requirements-docker.txt
RUN pip install --no-cache-dir -r /tmp/requirements-docker.txt

COPY . /app
RUN cp -a /app/rules /opt/default-rules

COPY deploy/container/stack-entrypoint.sh /usr/local/bin/stack-entrypoint.sh
COPY deploy/container/admin-entrypoint.sh /usr/local/bin/admin-entrypoint.sh
RUN chmod +x /usr/local/bin/stack-entrypoint.sh /usr/local/bin/admin-entrypoint.sh
