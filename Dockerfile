FROM node:20-alpine AS client-build
WORKDIR /src
COPY reconstruction/client/package.json ./package.json
RUN npm install
COPY reconstruction/client/ ./
RUN npm run build

FROM node:20-alpine AS api
WORKDIR /app/reconstruction/server
COPY reconstruction/server/package.json ./package.json
RUN npm install --omit=dev
COPY reconstruction/server/ ./
COPY reconstruction/core/ /app/reconstruction/core/
COPY reconstruction/content/ /app/reconstruction/content/
ENV NODE_ENV=production
ENV PORT=3000
EXPOSE 3000
CMD ["npm","start"]

FROM caddy:2-alpine AS web
COPY --from=client-build /src/dist/ /srv/
COPY deploy/Caddyfile /etc/caddy/Caddyfile
