# Stage 1: Build
FROM node:24-alpine AS build

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

# Binaries ko Linux executable permission dein
RUN chmod +x node_modules/.bin/*

RUN npm run build

# Stage 2: Production
FROM node:24-alpine

WORKDIR /app

COPY --from=build /app/package*.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist

ENV NODE_ENV=production
ENV PORT=3000

EXPOSE 3000

CMD ["sh", "-c", "if [ \"$RUN_MIGRATIONS\" = \"false\" ]; then node dist/main; else npm run migration:run:prod && node dist/database/seeds/run-seed.js && node dist/main; fi"]