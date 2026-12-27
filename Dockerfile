# --- Stage 1: build the React/Vite frontend ---
FROM node:22-slim AS frontend-build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

# --- Stage 2: Python backend + ffmpeg, serving the built frontend ---
FROM python:3.14-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends ffmpeg curl unzip git && \
    curl -fsSL https://deno.land/install.sh | DENO_INSTALL=/usr/local sh && \
    git clone --single-branch --branch 2.0.2 https://github.com/Brainicism/bgutil-ytdlp-pot-provider.git /opt/bgutil && \
    cd /opt/bgutil/server && deno install --allow-scripts=npm:canvas --frozen && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --break-system-packages -r requirements.txt && \
    pip install --no-cache-dir --break-system-packages -U yt-dlp && \
    pip install --no-cache-dir --break-system-packages bgutil-ytdlp-pot-provider

COPY . .
COPY --from=frontend-build /app/dist /tmp/dist
RUN rm -rf /app/src /app/index.html && cp -r /tmp/dist/* /app/ && rm -rf /tmp/dist

COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh

EXPOSE 8899
CMD ["/app/start.sh"]
