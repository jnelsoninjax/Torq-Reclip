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
    apt-get install -y --no-install-recommends ffmpeg curl unzip && \
    curl -fsSL https://deno.land/install.sh | DENO_INSTALL=/usr/local sh && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --break-system-packages -r requirements.txt && \
    pip install --no-cache-dir --break-system-packages -U yt-dlp

COPY . .
COPY --from=frontend-build /app/dist /tmp/dist
RUN rm -rf /app/src /app/index.html && cp -r /tmp/dist/* /app/ && rm -rf /tmp/dist
RUN pip install --no-cache-dir --break-system-packages -r requirements.txt && \
    pip install --no-cache-dir --break-system-packages -U yt-dlp && \
    pip install --no-cache-dir --break-system-packages bgutil-ytdlp-pot-provider

EXPOSE 8899
CMD ["python3", "reclip.py"]
