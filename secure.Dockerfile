# syntax=docker/dockerfile:1
# Hardened Dockerfile for https://github.com/tsadimasteaching/fastapi-intro
# (compare with no-rules.Dockerfile). Copy it into fastapi-intro/ and build:
#   docker build -t fastapi-secure -f secure.Dockerfile .
# Use it with a .dockerignore that excludes .git, .env and test files,
# and give API_KEY at run time as a secret, never in the image.

### Stage 1: install dependencies into a virtual environment ###
FROM python:3.12-slim AS builder
WORKDIR /build
RUN python -m venv /venv
COPY requirements.txt .
RUN /venv/bin/pip install --no-cache-dir -r requirements.txt

### Stage 2: minimal runtime ###
FROM python:3.12-slim
# (pin by digest in production: python:3.12-slim@sha256:...)
RUN groupadd --system --gid 10001 app \
 && useradd --system --uid 10001 --gid app --no-create-home app
COPY --from=builder /venv /venv
COPY --chown=root:root --chmod=755 app/ /app/
WORKDIR /app
USER 10001:10001
EXPOSE 8000
CMD ["/venv/bin/uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
