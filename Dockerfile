# syntax=docker/dockerfile:1.5

FROM node:20-slim AS base
WORKDIR /app

RUN apt-get update \
  && apt-get install -y --no-install-recommends openssl ca-certificates \
  && rm -rf /var/lib/apt/lists/*

FROM base AS deps
COPY package*.json ./
RUN if [ -f package-lock.json ]; then npm ci; else npm install; fi

FROM base AS builder
ARG FINANCE_DATABASE_URL="postgresql://postgres:password@postgres:5432/postgres?schema=public"
ENV FINANCE_DATABASE_URL=${FINANCE_DATABASE_URL}
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN npm run prisma:prepare
RUN npm run build
RUN npm prune --omit=dev

FROM base AS runner
ENV NODE_ENV="production"
ENV NEXT_TELEMETRY_DISABLED="1"
ENV PORT="3000"
COPY --from=builder /app/next.config.mjs ./next.config.mjs
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/public ./public
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/node_modules ./node_modules
EXPOSE 3000
CMD ["npm", "run", "start:prod"]
