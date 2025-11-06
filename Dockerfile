# Multi-stage build for Node.js API
FROM node:20-alpine AS base

# Set working directory
WORKDIR /app

# Install security updates and required packages
RUN apk update && apk upgrade && \
    apk add --no-cache \
    curl \
    tzdata && \
    rm -rf /var/cache/apk/*

# Set timezone to Bangkok
ENV TZ=Asia/Bangkok

# Create non-root user for security
RUN addgroup -g 1001 -S nodejs && \
    adduser -S apiuser -u 1001

# ==================================================================
# Dependencies stage
# ==================================================================
FROM base AS dependencies

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci --only=production && npm cache clean --force

# ==================================================================
# Development stage
# ==================================================================
FROM base AS development

# Copy package files
COPY package*.json ./

# Install all dependencies (including dev dependencies)
RUN npm ci && npm cache clean --force

# Copy source code
COPY . .

# Change ownership to non-root user
RUN chown -R apiuser:nodejs /app
USER apiuser

# Expose port
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3000/health || exit 1

# Start development server
CMD ["npm", "run", "dev"]

# ==================================================================
# Production build stage
# ==================================================================
FROM dependencies AS build

# Copy source code
COPY . .

# Build application (if needed - for TypeScript projects)
# RUN npm run build

# ==================================================================
# Production stage
# ==================================================================
FROM base AS production

# Copy dependencies from dependencies stage
COPY --from=dependencies --chown=apiuser:nodejs /app/node_modules ./node_modules

# Copy application code
COPY --chown=apiuser:nodejs . .

# Remove development files
RUN rm -rf \
    tests/ \
    docs/ \
    .git/ \
    .github/ \
    *.md \
    .env.example \
    docker-compose*.yml \
    Dockerfile* \
    .dockerignore

# Switch to non-root user
USER apiuser

# Expose port
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3000/health || exit 1

# Start production server
CMD ["npm", "start"]