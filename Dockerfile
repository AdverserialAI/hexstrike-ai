# syntax=docker/dockerfile:1.7
FROM python:3.12-slim-bookworm
ARG ARTIFACT_VERSION=dev
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl dnsutils git iproute2 nmap procps tini \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /opt/hexstrike
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
COPY hexstrike_server.py hexstrike_mcp.py LICENSE README.md ./
RUN groupadd --gid 10001 hexstrike \
    && useradd --uid 10001 --gid 10001 --create-home hexstrike \
    && mkdir -p /workspace \
    && chown -R hexstrike:hexstrike /opt/hexstrike /workspace
USER hexstrike
WORKDIR /workspace
ENV HEXSTRIKE_HOST=0.0.0.0 HEXSTRIKE_PORT=8888 PYTHONUNBUFFERED=1
EXPOSE 8888
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 CMD curl -fsS http://127.0.0.1:8888/health || exit 1
LABEL org.opencontainers.image.title="HexStrike AI" \
      org.opencontainers.image.version="${ARTIFACT_VERSION}" \
      org.opencontainers.image.licenses="MIT"
ENTRYPOINT ["/usr/bin/tini", "--", "python", "/opt/hexstrike/hexstrike_server.py"]
