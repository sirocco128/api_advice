#!/bin/bash
# ===================================================================
# Kong API Gateway Initialization Script
# Purpose: Setup services, routes, and plugins for the API
# ===================================================================

set -e

echo "🚀 Initializing Kong API Gateway..."

# Wait for Kong to be ready
echo "⏳ Waiting for Kong to be ready..."
until curl -f http://localhost:8001/ > /dev/null 2>&1; do
  echo "Waiting for Kong Admin API..."
  sleep 5
done

echo "✅ Kong is ready!"

# ===================================================================
# CREATE UPSTREAM SERVICE
# ===================================================================
echo "📡 Creating upstream service..."

# Create or update the API service
curl -i -X POST http://localhost:8001/services/ \
  --data "name=bill-adv-send-api" \
  --data "url=http://api:3000" \
  --data "connect_timeout=60000" \
  --data "write_timeout=60000" \
  --data "read_timeout=60000" \
  || curl -i -X PATCH http://localhost:8001/services/bill-adv-send-api \
     --data "url=http://api:3000" \
     --data "connect_timeout=60000" \
     --data "write_timeout=60000" \
     --data "read_timeout=60000"

echo "✅ Service created/updated!"

# ===================================================================
# CREATE ROUTES
# ===================================================================
echo "🛣️ Creating routes..."

# Main API route
curl -i -X POST http://localhost:8001/services/bill-adv-send-api/routes \
  --data "name=api-route" \
  --data "paths[]=/api" \
  --data "strip_path=false" \
  || echo "Route already exists"

# Health check route
curl -i -X POST http://localhost:8001/services/bill-adv-send-api/routes \
  --data "name=health-route" \
  --data "paths[]=/health" \
  --data "strip_path=false" \
  || echo "Health route already exists"

# Metrics route
curl -i -X POST http://localhost:8001/services/bill-adv-send-api/routes \
  --data "name=metrics-route" \
  --data "paths[]=/metrics" \
  --data "strip_path=false" \
  || echo "Metrics route already exists"

echo "✅ Routes created!"

# ===================================================================
# CONFIGURE CORS PLUGIN
# ===================================================================
echo "🌐 Configuring CORS..."

curl -i -X POST http://localhost:8001/services/bill-adv-send-api/plugins \
  --data "name=cors" \
  --data "config.origins=*" \
  --data "config.methods=GET,POST,PUT,DELETE,PATCH,OPTIONS" \
  --data "config.headers=Accept,Accept-Version,Content-Length,Content-MD5,Content-Type,Date,Authorization,X-Auth-Token" \
  --data "config.exposed_headers=X-Auth-Token" \
  --data "config.credentials=true" \
  --data "config.max_age=3600" \
  || echo "CORS plugin already configured"

echo "✅ CORS configured!"

# ===================================================================
# CONFIGURE RATE LIMITING
# ===================================================================
echo "⚡ Configuring rate limiting..."

curl -i -X POST http://localhost:8001/services/bill-adv-send-api/plugins \
  --data "name=rate-limiting" \
  --data "config.minute=100" \
  --data "config.hour=5000" \
  --data "config.policy=local" \
  --data "config.fault_tolerant=true" \
  || echo "Rate limiting already configured"

echo "✅ Rate limiting configured!"

# ===================================================================
# CONFIGURE REQUEST/RESPONSE LOGGING
# ===================================================================
echo "📊 Configuring logging..."

curl -i -X POST http://localhost:8001/services/bill-adv-send-api/plugins \
  --data "name=file-log" \
  --data "config.path=/tmp/access.log" \
  || echo "Logging already configured"

echo "✅ Logging configured!"

# ===================================================================
# CONFIGURE PROMETHEUS METRICS
# ===================================================================
echo "📈 Configuring Prometheus metrics..."

curl -i -X POST http://localhost:8001/plugins \
  --data "name=prometheus" \
  || echo "Prometheus plugin already configured"

echo "✅ Prometheus metrics configured!"

# ===================================================================
# CONFIGURE REQUEST TRANSFORMER (Optional)
# ===================================================================
echo "🔄 Configuring request transformer..."

curl -i -X POST http://localhost:8001/services/bill-adv-send-api/plugins \
  --data "name=request-transformer" \
  --data "config.add.headers[]=X-API-Gateway:Kong" \
  --data "config.add.headers[]=X-Request-ID:\$(uuid)" \
  || echo "Request transformer already configured"

echo "✅ Request transformer configured!"

# ===================================================================
# VERIFY CONFIGURATION
# ===================================================================
echo "🔍 Verifying Kong configuration..."

echo "Services:"
curl -s http://localhost:8001/services | jq '.data[].name' || echo "Unable to fetch services"

echo "Routes:"
curl -s http://localhost:8001/routes | jq '.data[].name' || echo "Unable to fetch routes"

echo "Plugins:"
curl -s http://localhost:8001/plugins | jq '.data[].name' || echo "Unable to fetch plugins"

echo ""
echo "🎉 Kong initialization completed successfully!"
echo ""
echo "Kong Admin API: http://localhost:8001"
echo "Kong Proxy: http://localhost:8000"
echo ""
echo "Test the API:"
echo "curl http://localhost:8000/health"
echo ""