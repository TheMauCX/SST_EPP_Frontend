# ============================================================
# Dockerfile — SST EPP Frontend (Flutter Web)
# Multi-stage build:
#   Stage 1: Compila Flutter Web con flutter build web
#   Stage 2: Sirve los assets estáticos con Nginx Alpine
#
# Build para Azure:
#   docker build \
#     --build-arg API_BASE_URL=https://sst-epp-backend.purpledesert-0394e699.brazilsouth.azurecontainerapps.io/api/v1 \
#     -t <acr>.azurecr.io/sst-epp-frontend:latest .
# ============================================================

# ── Stage 1: Build Flutter Web ──────────────────────────────
FROM --platform=linux/amd64 ghcr.io/cirruslabs/flutter:stable AS builder

WORKDIR /app

# ARG que se convierte en --dart-define para el build
# Valor por defecto: localhost (dev local sin --build-arg)
ARG API_BASE_URL=http://localhost:8080/api/v1

# Convertir ARG → ENV para que el shell lo expanda correctamente
# (en Alpine Linux los ARG no siempre se expanden en comandos RUN)
ENV API_BASE_URL=${API_BASE_URL}

# Copiar el descriptor de dependencias primero (mejor cache de capas)
COPY pubspec.yaml pubspec.lock ./

# Descargar dependencias (cacheado si pubspec no cambia)
RUN flutter pub get

# Copiar el resto del código fuente
COPY . .

# Verificar que la URL llegó correctamente (visible en los logs del docker build)
RUN echo ">>> Building with API_BASE_URL=${API_BASE_URL}"

# Compilar Flutter Web en modo release
# --dart-define inyecta API_BASE_URL como constante compilada en el JS
# --web-renderer canvaskit: mejor fidelidad visual (recomendado para apps de escritorio)
RUN flutter build web --release \
     --dart-define=API_BASE_URL=${API_BASE_URL}

# ── Stage 2: Serve con Nginx Alpine ─────────────────────────
FROM --platform=linux/amd64 nginx:alpine AS production

# Eliminar la config default de Nginx
RUN rm /etc/nginx/nginx.conf

# Copiar nuestra config personalizada (SPA routing + gzip + security headers)
COPY nginx.conf /etc/nginx/nginx.conf

# Copiar los assets compilados de Flutter al directorio de Nginx
COPY --from=builder /app/build/web /usr/share/nginx/html

# Puerto 80 (Azure Container Apps espera HTTP en el puerto configurado)
EXPOSE 80

# Health check para Azure Container Apps
HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
    CMD wget -qO- http://localhost/health || exit 1

CMD ["nginx", "-g", "daemon off;"]
