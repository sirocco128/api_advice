f# Trantech Bill Adv Send API - Production Deployment Guide

## 🚀 Quick Deployment

### Prerequisites
- Ubuntu 22.04+ server
- Docker 24.0+
- Docker Compose 2.20+
- Domain name pointing to your server
- Ports 80, 443, 3306, 8000, 8001 available

### 1. Clone and Setup
```bash
git clone https://github.com/poramettong128/trantech_api.git
cd trantech_api
cp .env.example .env
```

### 2. Configure Environment
Edit `.env` file with your settings:
```bash
nano .env
```

**Critical settings to change:**
```bash
DB_PASS=YourStrongDatabasePassword
JWT_SECRET=YourSecretKey32CharactersMinimum
KONG_PG_PASSWORD=YourKongPassword
DOMAIN_PRODUCTION=your-domain.com
TRAEFIK_EMAIL=your-email@domain.com
```

### 3. Deploy
```bash
./deploy.sh
```

### 4. Verify Deployment
```bash
# Check health
curl http://localhost:8000/health

# Check services
docker-compose ps
```

## 📋 Available Services

| Service | Port | URL | Description |
|---------|------|-----|-------------|
| API Gateway | 8000 | http://localhost:8000 | Main API access |
| Kong Admin | 8001 | http://localhost:8001 | Kong management |
| Konga UI | 1337 | http://localhost:1337 | Kong web interface |
| Grafana | 3001 | http://localhost:3001 | Monitoring dashboard |
| Prometheus | 9090 | http://localhost:9090 | Metrics collection |
| MySQL | 3306 | localhost:3306 | Database |

## 🔧 Management Commands

```bash
# Deploy application
./deploy.sh deploy

# Create database backup
./deploy.sh backup

# Show service logs
./deploy.sh logs api

# Restart services
./deploy.sh restart

# Stop all services
./deploy.sh stop

# Check status
./deploy.sh status
```

## 🔒 Default Credentials

### MySQL
- **Host**: localhost:3306
- **Username**: root
- **Password**: (from .env DB_PASS)

### API Users
- **Admin**: admin / Admin@2025
- **Operator**: operator1 / Operator@2025
- **Viewer**: viewer1 / Viewer@2025

### Grafana
- **Username**: admin
- **Password**: (from .env GRAFANA_ADMIN_PASSWORD)

## 🛠️ Development Mode

```bash
# Start development environment
docker-compose -f docker-compose.dev.yml up -d

# API will be available at http://localhost:3000
# Hot reload enabled for development
```

## 📊 Monitoring

### Access Grafana Dashboard
1. Open http://localhost:3001
2. Login with admin credentials
3. Import dashboards from `/docker/grafana/dashboards/`

### Key Metrics to Monitor
- API response time (< 500ms)
- Error rate (< 1%)
- Request volume
- Database connections
- System resources

## 🔐 Security Considerations

### SSL/TLS
- Traefik automatically obtains Let's Encrypt certificates
- All HTTP traffic redirected to HTTPS
- Certificates auto-renewed

### API Security
- JWT authentication required
- Rate limiting: 100 req/min per user
- CORS configured
- Input validation on all endpoints

### Database Security
- Root password required
- No remote root access
- Binary logging enabled for replication

## 🚨 Troubleshooting

### Service Not Starting
```bash
# Check logs
docker-compose logs [service-name]

# Restart specific service
docker-compose restart [service-name]
```

### Database Connection Issues
```bash
# Test MySQL connection
docker-compose exec mysql mysql -u root -p

# Check MySQL logs
docker-compose logs mysql
```

### Kong Issues
```bash
# Reinitialize Kong
docker-compose exec kong sh -c "/etc/kong/init-services.sh"

# Check Kong configuration
curl http://localhost:8001/services
```

### SSL Certificate Issues
```bash
# Check Traefik logs
docker-compose logs traefik

# Force certificate renewal
docker-compose restart traefik
```

## 📦 Backup and Recovery

### Automated Backup
```bash
# Create backup
./deploy.sh backup

# Backups stored in ./backups/ directory
```

### Manual Database Backup
```bash
docker-compose exec mysql mysqldump \
  -u root -p[password] \
  --all-databases > backup.sql
```

### Restore Database
```bash
docker-compose exec -T mysql mysql \
  -u root -p[password] < backup.sql
```

## 🔄 Updates and Maintenance

### Update Application
```bash
# Pull latest code
git pull origin main

# Rebuild and deploy
./deploy.sh
```

### Clean Up Resources
```bash
# Remove unused containers and images
docker system prune -f

# Remove old log files
find ./logs -name "*.log" -mtime +30 -delete
```

## 📞 Support

### Log Locations
- Application logs: `./logs/`
- Database logs: `docker-compose logs mysql`
- Kong logs: `docker-compose logs kong`
- Traefik logs: `docker-compose logs traefik`

### Performance Tuning
- Monitor Grafana dashboards
- Adjust MySQL configuration in `docker/mysql/my.cnf`
- Scale services using `docker-compose up --scale api=3`

## 📋 เอกสารประกอบ

- [📖 คู่มือการใช้งาน (User Manual)](USER_MANUAL.md) - คู่มือครบถ้วนสำหรับผู้ใช้งาน
- [🚀 Quick Start Guide](QUICK_START.md) - เริ่มต้นใช้งานใน 5 นาที
- [📋 Software Requirements Specification (SRS)](SRS_DOCUMENT.md) - ข้อกำหนดระบบ
- [🏗️ Project Structure Documentation](PROJECT_STRUCTURE.md) - โครงสร้างโปรเจค
- [🔌 API Documentation](API_DOCUMENTATION.md) - เอกสาร API
- [🚀 Production Deployment Guide](PRODUCTION_DEPLOYMENT.md) - คู่มือ deploy สำหรับ production

### Contact
- Email: poramet@trantech.co.th
- Documentation: Internal wiki
- Emergency: Check runbook procedures

---

## 🎉 You're Ready!

Your Trantech Bill Adv Send API is now running in production with:
- ✅ SSL/TLS encryption
- ✅ API Gateway with rate limiting
- ✅ Real-time monitoring
- ✅ Automated backups
- ✅ High availability setup

Monitor your application and enjoy your new enterprise API! 🚀
