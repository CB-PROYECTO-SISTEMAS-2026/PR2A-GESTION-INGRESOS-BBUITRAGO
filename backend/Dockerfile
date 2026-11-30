# API de EvenTix (NestJS + Prisma). Lo construye docker-compose.yml desde la raíz del repo.

# 1) Compilación: dependencias completas, cliente Prisma y build de NestJS
FROM node:22-bookworm-slim AS build
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends openssl \
  && rm -rf /var/lib/apt/lists/*
COPY package.json package-lock.json ./
# npm ci ejecuta "postinstall: prisma generate", que necesita el schema
COPY prisma/schema.prisma prisma/schema.prisma
RUN npm ci
COPY . .
RUN npm run build && npm prune --omit=dev

# 2) Ejecución: solo lo necesario para correr la API
FROM node:22-bookworm-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends openssl \
  && rm -rf /var/lib/apt/lists/*
ENV NODE_ENV=production
COPY --from=build /app/package.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY --from=build /app/prisma/schema.prisma ./prisma/schema.prisma
USER node
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=5 \
  CMD node -e "fetch('http://127.0.0.1:3000/api/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
CMD ["node", "dist/main.js"]
