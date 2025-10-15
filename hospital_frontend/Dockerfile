# Frontend multi-stage Dockerfile: build with Node and serve with nginx
FROM node:18-alpine AS build
WORKDIR /app

# Install dependencies and build
COPY package.json package-lock.json* ./
RUN npm ci --silent
COPY . .
RUN npm run build

# Run stage: use a lightweight Node-based static server so we avoid nginx/apache
FROM node:18-alpine
WORKDIR /app
# Install a tiny static server (serve)
RUN npm install -g serve
COPY --from=build /app/dist ./dist
EXPOSE 5173
CMD ["serve", "-s", "dist", "-l", "5173"]

# Frontend Deployment via Docker without nginx/apache server