FROM python:3.13-slim

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

COPY . /app

WORKDIR /app
RUN uv sync --frozen --no-cache

ENV PATH="/app/.venv/bin:$PATH"

ENV PORT=80

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:80/health || exit 1

CMD ["fastapi", "dev", "app/main.py", "--port", "80", "--host", "0.0.0.0"]