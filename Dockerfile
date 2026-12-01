FROM ghcr.io/astral-sh/uv:0.13.12-trixie-slim

RUN /usr/sbin/useradd --create-home --shell /bin/bash --user-group python
USER python

WORKDIR /app
COPY --chown=python:python .python-version pyproject.toml uv.lock ./
RUN uv sync --frozen

ENV PATH="/app/.venv/bin:${PATH}" \
    PYTHONDONTWRITEBYTECODE="1" \
    PYTHONUNBUFFERED="1" \
    TZ="Etc/UTC"

COPY --chown=python:python digicert-tls-rsa-sha256-2020-ca1.cer ./
RUN /bin/cat /app/digicert-tls-rsa-sha256-2020-ca1.cer >> /app/.venv/lib/python3.11/site-packages/certifi/cacert.pem

COPY --chown=python:python delete-obsolete-secrets.py list-secrets-to-data-lake.py sync-ops-web-passwords.py ./

ENTRYPOINT ["/bin/bash"]

LABEL org.opencontainers.image.authors="William Jackson <william@subtlecoolness.com>" \
      org.opencontainers.image.source="https://github.com/williamjacksn/thycotic-scripts"
