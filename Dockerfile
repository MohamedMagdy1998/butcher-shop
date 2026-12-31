FROM node:24-bookworm-slim AS build
WORKDIR /home/node
USER node
COPY --chown=node:node . .
RUN npm ci && npm run build && npm ci --omit=dev --workspace=server --prefer-offline

FROM nginx:1.30-alpine AS web
ARG APP
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /home/node/${APP}/dist/ /usr/share/nginx/html/

FROM node:24-bookworm-slim AS api
WORKDIR /home/node
USER node
ENV NODE_ENV=production
COPY --from=build /home/node/node_modules ./node_modules
COPY --from=build /home/node/server/package.json ./server/
COPY --from=build /home/node/server/dist ./server/dist
CMD ["node", "server/dist/index.js"]
