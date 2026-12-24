FROM node:22-alpine
# npm is not needed at runtime
RUN apk upgrade --no-cache && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
WORKDIR /app
COPY server.js package.json ./
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION
EXPOSE 80
CMD ["node", "server.js"]
