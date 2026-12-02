FROM node:22-alpine
# Upgrade Alpine OS packages to patched versions
RUN apk update && apk upgrade --no-cache
WORKDIR /app

# Install production dependencies
COPY package*.json ./
RUN npm ci --omit=dev \
    && npm cache clean --force \
    && rm -rf /usr/local/lib/node_modules/npm \
    && rm -f /usr/local/bin/npm /usr/local/bin/npx

# Copy application source
COPY --chown=node:node src ./src

# Run as non-root user
USER node

EXPOSE 5000

# Start Node.js directly without npm
CMD ["node", "src/server.js"]
