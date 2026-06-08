# MT4 Prometheus Exporter - Docker image
# Node.js side of the MTExporter (receives data from MT4 EA via POST /mt4data and serves /metrics)

FROM node:20-alpine

WORKDIR /app

# Install dependencies first (better layer caching)
COPY package*.json ./
RUN npm install --omit=dev && npm cache clean --force

# Copy application code
COPY index.js ./

# (Optional) Include auxiliary files if you want them inside the image
# COPY MT4NodeExporter.mq4 ./
# COPY grafana*.json ./

# Default port (can be overridden with PORT env var)
# Note: Original default was 80 for compatibility with some MT4 bridges.
# In Docker we recommend publishing a host port and updating your EA endpoint.
EXPOSE 80

# Run as root by default (simplest for port 80 inside container).
# If you map a high port (e.g. 8080:80) you can switch to the node user:
# USER node

CMD ["node", "index.js"]
