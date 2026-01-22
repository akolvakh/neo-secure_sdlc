# ============================================
# Stage 1: Builder
# ============================================
FROM python:3.10-slim as builder

# Встановлення build-залежностей
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Копіювання requirements з фіксованими версіями
COPY requirements.txt .

# Встановлення Python-пакетів в user directory
RUN pip install --no-cache-dir --user \
    -r requirements.txt

# ============================================
# Stage 2: Runtime (Distroless для безпеки)
# ============================================
FROM gcr.io/distroless/python3-debian11

LABEL maintainer="security@company.com"
LABEL description="Secure User API with minimal attack surface"
LABEL version="1.0.0"

# Metadata для аудиту
LABEL org.opencontainers.image.source="https://github.com/company/user-api"
LABEL org.opencontainers.image.description="User API - Secure Container"
LABEL org.opencontainers.image.licenses="MIT"

# Копіювання лише необхідних Python-пакетів
COPY --from=builder /root/.local /root/.local

# Копіювання application code
WORKDIR /app
COPY --chown=nonroot:nonroot app /app

# Налаштування PATH для Python packages
ENV PATH=/root/.local/bin:$PATH
ENV PYTHONPATH=/app
ENV PYTHONUNBUFFERED=1

# ============================================
# Security: Run as non-root user
# ============================================
USER nonroot:nonroot

# Expose port (informational)
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD ["/usr/bin/python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8000/health').read()"]

# Start application
CMD ["/usr/bin/python", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
