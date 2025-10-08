# Use Node.js base image
FROM node:18-alpine

# Install curl for healthcheck
RUN apk --no-cache add curl

# Create app directory and set permissions
WORKDIR /usr/src/app

# First copy only package files to leverage Docker cache
COPY package*.json ./

# Generate package-lock.json and install dependencies
RUN npm install \
    && npm cache clean --force

# Set environment variables
ENV NODE_ENV=production \
    PORT=3000

# Copy application source with proper permissions
COPY . .

# Expose port
EXPOSE 3000

# Health check (using curl since we installed it)
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:3000/health || exit 1

# Start the application
CMD ["node", "server.js"]
