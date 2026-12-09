FROM node:22-bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    NODE_ENV=production \
    PORT=7860 \
    YT_DLP_PATH=/usr/local/bin/yt-dlp \
    CHROME_PATH=/usr/bin/chromium \
    JR_LINK_TTL=3600 \
    JR_CONVERT_PER_MIN=20 \
    JR_PRO_PER_MIN=120 \
    JR_PRO_DAYS=30 \
    MP_PRO_PRICE=9.9 \
    PUBLIC_URL=https://www.jovemrio.dev.br \
    JR_POT=1

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl ffmpeg python3 python3-pip chromium fonts-liberation git build-essential \
    && rm -rf /var/lib/apt/lists/*
RUN pip3 install --no-cache-dir --break-system-packages -U yt-dlp bgutil-ytdlp-pot-provider==2.0.2

WORKDIR /app
COPY jr-api.tar.gz.b64 /tmp/jr-api.tar.gz.b64
RUN base64 -d /tmp/jr-api.tar.gz.b64 > /tmp/jr-api.tar.gz && \
    tar -xzf /tmp/jr-api.tar.gz -C /app && \
    rm -f /tmp/jr-api.tar.gz.b64 /tmp/jr-api.tar.gz
RUN npm ci --omit=dev && \
    git clone --single-branch --branch 2.0.2 --depth 1 https://github.com/Brainicism/bgutil-ytdlp-pot-provider.git /opt/bgutil-pot && \
    cd /opt/bgutil-pot/server && npm ci --include=dev && npx tsc

EXPOSE 7860
CMD node /opt/bgutil-pot/server/build/main.js --port 4416 --host 127.0.0.1 & sleep 3 && exec node dist/server/index.js
