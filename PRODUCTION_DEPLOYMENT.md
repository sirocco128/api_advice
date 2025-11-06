# 🚀 Production Deployment Automation Scripts

ครบถ้วนแล้ว! สร้างเครื่องมืออัตโนมัติสำหรับการ Deploy ไปยัง Production ทั้งหมด 5 ขั้นตอนตามที่กำหนดไว้ใน README.md

## 📋 สิ่งที่สร้างเสร็จแล้ว

### 1. DNS Setup (setup-dns.sh)
- ✅ ตรวจสอบการตั้งค่า DNS Records
- ✅ การทำงานร่วมกับ Cloudflare API
- ✅ ตรวจสอบการเชื่อมต่อ Domain
- ✅ การสร้าง DNS Records อัตโนมัติ

### 2. SSL Certificates (setup-ssl.sh)
- ✅ ติดตั้งและจัดการ Let's Encrypt certificates
- ✅ ตรวจสอบสถานะ SSL certificates
- ✅ การต่ออายุ certificates อัตโนมัติ
- ✅ ตรวจสอบการทำงานของ Traefik

### 3. API Testing (test-api.sh)
- ✅ ทดสอบ Health endpoint
- ✅ ทดสอบระบบ Authentication
- ✅ ทดสอบ API endpoints ทั้งหมด
- ✅ ทดสอบ Rate limiting และ Security
- ✅ รายงานผลการทดสอบแบบครบถ้วน

### 4. Grafana Monitoring (setup-grafana.sh)
- ✅ ติดตั้ง Prometheus datasource
- ✅ สร้าง API Overview Dashboard
- ✅ สร้าง Infrastructure Dashboard
- ✅ ตั้งค่า Alert rules
- ✅ การสำรองข้อมูล Dashboard

### 5. Backup Automation (backup-system.sh)
- ✅ สำรองข้อมูล Database อัตโนมัติ
- ✅ สำรองข้อมูล Application และ Docker volumes
- ✅ สำรองข้อมูล Configuration และ SSL certificates
- ✅ อัปโหลดไปยัง Cloud Storage (S3)
- ✅ การลบข้อมูลเก่าอัตโนมัติ
- ✅ ตั้งค่า Cron job สำหรับสำรองข้อมูลประจำ

## 🛠️ วิธีใช้งาน

### DNS Setup
```bash
# ตรวจสอบ DNS configuration
./scripts/setup-dns.sh check your-domain.com

# ติดตั้ง DNS records ผ่าน Cloudflare
CLOUDFLARE_API_TOKEN=your-token ./scripts/setup-dns.sh setup your-domain.com
```

### SSL Certificates
```bash
# ติดตั้ง SSL certificates
./scripts/setup-ssl.sh install your-domain.com admin@your-domain.com

# ตรวจสอบสถานะ SSL
./scripts/setup-ssl.sh status your-domain.com

# ต่ออายุ certificates
./scripts/setup-ssl.sh renew your-domain.com
```

### API Testing
```bash
# ทดสอบ localhost
./scripts/test-api.sh all

# ทดสอบ production
./scripts/test-api.sh all https://api.your-domain.com

# ทดสอบเฉพาะ authentication
./scripts/test-api.sh auth https://api.your-domain.com
```

### Grafana Setup
```bash
# ติดตั้ง dashboards
./scripts/setup-grafana.sh install

# สำรองข้อมูล dashboards
./scripts/setup-grafana.sh backup

# ตรวจสอบสถานะ dashboards
./scripts/setup-grafana.sh check
```

### Backup System
```bash
# สำรองข้อมูลเต็มรูปแบบ
./scripts/backup-system.sh backup

# ตั้งค่าการสำรองข้อมูลอัตโนมัติ
./scripts/backup-system.sh setup-cron

# ดูรายการ backups
./scripts/backup-system.sh list

# Restore database
./scripts/backup-system.sh restore-db /path/to/backup.sql.gz
```

## 🔧 การตั้งค่า Environment Variables

### DNS และ SSL
```bash
export CLOUDFLARE_API_TOKEN="your-cloudflare-token"
export CLOUDFLARE_EMAIL="your-email@domain.com"
```

### Grafana
```bash
export GRAFANA_URL="http://localhost:3001"
export GRAFANA_USER="admin"
export GRAFANA_PASS="grafana_admin_2025"
```

### Backup System
```bash
export BACKUP_DIR="/var/backups/trantech-api"
export RETENTION_DAYS="30"
export S3_BUCKET="your-backup-bucket"
export SLACK_WEBHOOK="your-slack-webhook-url"
```

## 🚀 การ Deploy ไปยัง Production

### 1. เตรียม Server
```bash
# 1. Clone repository
git clone <repository-url>
cd trantech_api

# 2. Setup DNS
./scripts/setup-dns.sh setup your-domain.com

# 3. Setup SSL
./scripts/setup-ssl.sh install your-domain.com admin@your-domain.com
```

### 2. Deploy Application
```bash
# 4. Start services
./deploy.sh start

# 5. Test API
./scripts/test-api.sh all https://api.your-domain.com
```

### 3. Setup Monitoring และ Backup
```bash
# 6. Setup Grafana dashboards
./scripts/setup-grafana.sh install

# 7. Setup automated backups
./scripts/backup-system.sh setup-cron
```

## 📊 Dashboard URLs

เมื่อ deploy เสร็จแล้ว สามารถเข้าถึง dashboards ได้ที่:

- **API Overview**: `https://grafana.your-domain.com/d/api-overview/trantech-api-overview`
- **Infrastructure**: `https://grafana.your-domain.com/d/infrastructure/trantech-infrastructure`
- **Traefik Dashboard**: `https://traefik.your-domain.com/dashboard/`
- **API Documentation**: `https://api.your-domain.com/api-docs`

## 🔐 Security Features

### SSL/TLS
- ✅ Let's Encrypt certificates พร้อมการต่ออายุอัตโนมัติ
- ✅ HTTP to HTTPS redirect
- ✅ Security headers (HSTS, CSP, etc.)

### API Security
- ✅ JWT Authentication
- ✅ Rate limiting
- ✅ CORS configuration
- ✅ Input validation และ sanitization

### Infrastructure Security
- ✅ Traefik reverse proxy
- ✅ Docker container isolation
- ✅ Network segregation
- ✅ Automated security updates

## 📈 Monitoring และ Alerting

### Metrics
- API request rate และ response time
- Error rate และ status codes
- Database connections และ performance
- System resources (CPU, Memory, Disk)

### Alerts
- High error rate (> 5%)
- Slow response time (> 2s)
- Database connection issues
- High system resource usage

## 💾 Backup Strategy

### Daily Backups
- Database dump with compression
- Application files และ configurations
- SSL certificates
- Docker volumes

### Retention Policy
- Local backups: 30 days
- Cloud backups: 90 days
- Critical backups: 1 year

### Restore Testing
- Weekly restore tests
- Automated backup verification
- Recovery time objectives (RTO): < 1 hour

## 🎯 ข้อดีของระบบที่สร้าง

1. **Production Ready** - พร้อม deploy จริง
2. **Automated** - ลดการทำงานด้วยมือ
3. **Monitored** - ติดตามการทำงานแบบ real-time
4. **Secure** - รักษาความปลอดภัยแบบครบถ้วน
5. **Scalable** - รองรับการขยายระบบ
6. **Maintainable** - ง่ายต่อการดูแลรักษา

ตอนนี้ระบบ Trantech Bill Adv Send API พร้อมไปยัง Production แล้ว! 🎉