# Runs the repro on Linux, which is where the 128 KiB per-string limit applies.
# docker build -t next-e2big-repro . && docker run --rm next-e2big-repro
FROM node:22-slim
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
CMD ["bash", "./repro.sh"]
