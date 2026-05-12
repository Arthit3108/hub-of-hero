FROM node:20-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev

FROM node:20-alpine
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY src/ ./src/

ARG APP_VERSION=dev
ENV NODE_ENV=production \
    PORT=3000 \
    LOG_LEVEL=info \
    APP_VERSION=${APP_VERSION} \
    SIMULATE_FAILURE=false

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -qO- http://localhost:3000/health || exit 1

USER node

CMD ["node", "src/index.js"]
