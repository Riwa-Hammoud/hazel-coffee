FROM node:22-alpine
ENV NODE_ENV=production
WORKDIR /app

# Install dependencies first so this layer is cached until package files change.
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY src ./src
COPY public ./public

# Run as the unprivileged user that ships with the node image.
USER node
EXPOSE 3000
CMD ["node", "src/server.js"]
