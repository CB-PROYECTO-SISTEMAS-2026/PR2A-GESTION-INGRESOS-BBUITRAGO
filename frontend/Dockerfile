# Frontend de EvenTix (React + Vite) servido con Nginx. Lo construye docker-compose.yml.

# 1) Build estático. VITE_API_URL se fija al compilar (el navegador llama a esa URL).
FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
ARG VITE_API_URL=http://localhost:3000/api
ENV VITE_API_URL=$VITE_API_URL
RUN npm run build

# 2) Nginx sirve dist/ y devuelve index.html en cualquier ruta (SPA)
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
