# 📖 คู่มือการใช้งาน Trantech Bill Adv Send API

## 📋 สารบัญ

1. [ภาพรวมระบบ](#ภาพรวมระบบ)
2. [การติดตั้งระบบ](#การติดตั้งระบบ)
3. [การใช้งาน API](#การใช้งาน-api)
4. [การจัดการผู้ใช้](#การจัดการผู้ใช้)
5. [การติดตามและวิเคราะห์](#การติดตามและวิเคราะห์)
6. [การแก้ไขปัญหา](#การแก้ไขปัญหา)
7. [คำถามที่พบบ่อย](#คำถามที่พบบ่อย)

---

## 🎯 ภาพรวมระบบ

### ระบบ Trantech Bill Adv Send API คืออะไร?

ระบบ API สำหรับการจัดการข้อมูลใบกำกับสินค้า (Bill Adv Send) ที่ออกแบบมาเพื่อ:

- **จัดเก็บข้อมูล**: บันทึกและจัดการข้อมูลใบกำกับสินค้า
- **ติดตามสถานะ**: ตรวจสอบสถานะการส่งสินค้า
- **รายงาน**: สร้างรายงานและสถิติการใช้งาน
- **ความปลอดภัย**: ระบบรักษาความปลอดภัยระดับ Enterprise

### สถาปัตยกรรมระบบ

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Frontend  │───▶│  API Gateway │───▶│   Backend   │
│   (Client)  │    │   (Kong)     │    │  (Node.js)  │
└─────────────┘    └─────────────┘    └─────────────┘
                                             │
                                             ▼
                                    ┌─────────────┐
                                    │   Database  │
                                    │   (MySQL)   │
                                    └─────────────┘
```

---

## 🚀 การติดตั้งระบบ

### สำหรับผู้ดูแลระบบ (Administrator)

#### 1. ความต้องการของระบบ

**ฮาร์ดแวร์ขั้นต่ำ:**
- CPU: 2 cores
- RAM: 4 GB
- Storage: 20 GB
- Network: 100 Mbps

**ซอฟต์แวร์ที่ต้องการ:**
- Docker 20.10+
- Docker Compose 2.0+
- Git
- Node.js 18+ (สำหรับ development)

#### 2. การติดตั้งแบบ Development

```bash
# 1. Clone repository
git clone https://github.com/poramettong128/trantech_api.git
cd trantech_api

# 2. สร้างไฟล์ environment
cp .env.example .env

# 3. แก้ไขการตั้งค่าใน .env
nano .env

# 4. เริ่มต้นระบบ
./deploy.sh start

# 5. ทดสอบระบบ
./scripts/test-api.sh all
```

#### 3. การติดตั้งแบบ Production

```bash
# 1. เตรียม domain และ SSL
./scripts/setup-dns.sh setup yourdomain.com
./scripts/setup-ssl.sh install yourdomain.com admin@yourdomain.com

# 2. Deploy ระบบ
./deploy.sh start production

# 3. ติดตั้ง monitoring
./scripts/setup-grafana.sh install

# 4. ตั้งค่า backup อัตโนมัติ
./scripts/backup-system.sh setup-cron
```

### สำหรับผู้ใช้งาน (End User)

#### การเข้าถึงระบบ

1. **API Endpoint**: `https://api.yourdomain.com`
2. **API Documentation**: `https://api.yourdomain.com/api-docs`
3. **Monitoring Dashboard**: `https://grafana.yourdomain.com`

---

## 🔌 การใช้งาน API

### การยืนยันตัวตน (Authentication)

#### 1. เข้าสู่ระบบ

```http
POST /api/auth/login
Content-Type: application/json

{
  "username": "your_username",
  "password": "your_password"
}
```

**ตัวอย่างการตอบกลับ:**
```json
{
  "success": true,
  "message": "Login successful",
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "username": "admin",
    "role": "ADMIN"
  }
}
```

#### 2. การใช้ Access Token

```http
GET /api/bill-adv-send
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### การจัดการข้อมูล Bill Adv Send

#### 1. ดึงข้อมูลทั้งหมด

```http
GET /api/bill-adv-send
Authorization: Bearer {your_token}
```

**Query Parameters:**
- `page`: หน้าที่ต้องการ (default: 1)
- `limit`: จำนวนรายการต่อหน้า (default: 10)
- `status`: กรองตามสถานะ
- `search`: ค้นหาข้อมูล

**ตัวอย่าง:**
```http
GET /api/bill-adv-send?page=1&limit=20&status=PENDING&search=ADV2025
```

#### 2. ดึงข้อมูลตาม ID

```http
GET /api/bill-adv-send/{id}
Authorization: Bearer {your_token}
```

#### 3. ดึงข้อมูลตามเลขที่ใบกำกับ

```http
GET /api/bill-adv-send/by-billno/{bill_no}
Authorization: Bearer {your_token}
```

#### 4. เพิ่มข้อมูลใหม่

```http
POST /api/bill-adv-send
Authorization: Bearer {your_token}
Content-Type: application/json

{
  "dpe_bill_no": "ADV20251107001",
  "box_sn": "BOX001",
  "status": "PENDING",
  "remark": "รายการใหม่"
}
```

#### 5. แก้ไขข้อมูลตาม ID

```http
PUT /api/bill-adv-send/{id}
Authorization: Bearer {your_token}
Content-Type: application/json

{
  "status": "PROCESSING",
  "remark": "กำลังดำเนินการ",
  "res": "อัปเดตสถานะ"
}
```

#### 6. แก้ไขข้อมูลตามเลขที่ใบกำกับ

```http
PATCH /api/bill-adv-send/update-by-billno
Authorization: Bearer {your_token}
Content-Type: application/json

{
  "dpe_bill_no": "ADV20251107001",
  "status": "COMPLETED",
  "res": "ดำเนินการเสร็จสิ้น"
}
```

#### 7. ลบข้อมูล

```http
DELETE /api/bill-adv-send/{id}
Authorization: Bearer {your_token}
```

### สถานะที่ใช้ในระบบ

| สถานะ | ความหมาย | คำอธิบาย |
|-------|----------|----------|
| `PENDING` | รอดำเนินการ | รายการที่ยังไม่ได้ประมวลผล |
| `PROCESSING` | กำลังดำเนินการ | รายการที่อยู่ระหว่างประมวลผล |
| `COMPLETED` | เสร็จสิ้น | รายการที่ดำเนินการเสร็จแล้ว |
| `FAILED` | ล้มเหลว | รายการที่ประมวลผลไม่สำเร็จ |
| `CANCELLED` | ยกเลิก | รายการที่ถูกยกเลิก |

---

## 👥 การจัดการผู้ใช้

### สิทธิ์การใช้งาน

#### ADMIN
- ✅ ดู, เพิ่ม, แก้ไข, ลบข้อมูลทั้งหมด
- ✅ จัดการผู้ใช้อื่น
- ✅ เข้าถึง monitoring และ logs
- ✅ ตั้งค่าระบบ

#### USER
- ✅ ดูข้อมูลที่ตนเองสร้าง
- ✅ เพิ่มข้อมูลใหม่
- ✅ แก้ไขข้อมูลที่ตนเองสร้าง
- ❌ ลบข้อมูล
- ❌ เข้าถึงข้อมูลของผู้อื่น

#### VIEWER
- ✅ ดูข้อมูลเท่านั้น
- ❌ เพิ่ม, แก้ไข, ลบข้อมูล

### การสร้างผู้ใช้ใหม่

```bash
# ใช้ผ่าน Database หรือ Admin API
# (ฟีเจอร์นี้จะเพิ่มในเวอร์ชันถัดไป)
```

---

## 📊 การติดตามและวิเคราะห์

### Grafana Dashboard

#### 1. API Overview Dashboard
- **Request Rate**: จำนวน requests ต่อวินาที
- **Response Time**: เวลาตอบสนองเฉลี่ย
- **Error Rate**: อัตราข้อผิดพลาด
- **Active Connections**: การเชื่อมต่อที่ใช้งานอยู่

#### 2. Infrastructure Dashboard
- **CPU Usage**: การใช้งาน CPU
- **Memory Usage**: การใช้งาน Memory
- **Disk Usage**: การใช้งาน Disk
- **Database Connections**: การเชื่อมต่อฐานข้อมูล

### การเข้าถึง Monitoring

```bash
# URL: https://grafana.yourdomain.com
# Username: admin
# Password: grafana_admin_2025
```

### การตั้งค่า Alerts

1. เข้าสู่ Grafana
2. ไปที่ Alerting > Notification channels
3. เพิ่ม email หรือ Slack webhook
4. กำหนดเงื่อนไขการแจ้งเตือน

---

## 🔧 การแก้ไขปัญหา

### ปัญหาที่พบบ่อย

#### 1. ไม่สามารถเข้าสู่ระบบได้

**อาการ**: ได้รับ error 401 Unauthorized

**วิธีแก้ไข**:
```bash
# ตรวจสอบ username และ password
# ตรวจสอบการตั้งค่า database
./deploy.sh logs api

# Reset password (สำหรับ admin)
docker exec -it trantech-api-db mysql -u admin -p
USE trantech_billadvsendsystem;
UPDATE users SET password = SHA2('NewPassword123!', 256) WHERE username = 'admin';
```

#### 2. API ตอบสนองช้า

**อาการ**: Response time > 2 วินาที

**วิธีแก้ไข**:
```bash
# ตรวจสอบ system resources
./deploy.sh status

# ตรวจสอบ database performance
./scripts/test-api.sh performance

# ตรวจสอบ logs
./deploy.sh logs api
```

#### 3. ข้อมูลไม่ได้รับการอัปเดต

**อาการ**: PUT/PATCH requests ไม่ทำงาน

**วิธีแก้ไข**:
```bash
# ตรวจสอบ database connection
./deploy.sh logs db

# ตรวจสอบ API logs
./deploy.sh logs api

# ทดสอบ database manually
docker exec -it trantech-api-db mysql -u admin -p
```

#### 4. SSL Certificate หมดอายุ

**อาการ**: HTTPS ไม่ทำงาน

**วิธีแก้ไข**:
```bash
# ต่ออายุ certificate
./scripts/setup-ssl.sh renew yourdomain.com

# ตรวจสอบสถานะ
./scripts/setup-ssl.sh status yourdomain.com
```

### การตรวจสอบสถานะระบบ

```bash
# ตรวจสอบสถานะ services ทั้งหมด
./deploy.sh status

# ตรวจสอบ logs
./deploy.sh logs

# ทดสอบ API
./scripts/test-api.sh all

# ตรวจสอบ database
./deploy.sh db-status
```

### การ Backup และ Restore

```bash
# สำรองข้อมูล
./scripts/backup-system.sh backup

# ดูรายการ backups
./scripts/backup-system.sh list

# Restore database
./scripts/backup-system.sh restore-db /path/to/backup.sql.gz
```

---

## ❓ คำถามที่พบบ่อย

### Q1: จะเปลี่ยนรหัสผ่าน admin ได้อย่างไร?

**A**: แก้ไขในไฟล์ `.env` หรือใช้ SQL command:
```sql
UPDATE users SET password = SHA2('NewPassword123!', 256) WHERE username = 'admin';
```

### Q2: จะเพิ่ม API endpoint ใหม่ได้อย่างไร?

**A**: แก้ไขไฟล์ใน `src/routes/` และ restart service:
```bash
./deploy.sh restart api
```

### Q3: จะขยายฐานข้อมูลได้อย่างไร?

**A**: เพิ่ม migration files ใน `sql/migrations/` และรัน:
```bash
./deploy.sh migrate
```

### Q4: จะตั้งค่า CORS ได้อย่างไร?

**A**: แก้ไขในไฟล์ `src/middleware/cors.js` และ restart:
```bash
./deploy.sh restart api
```

### Q5: จะเพิ่ม rate limiting ได้อย่างไร?

**A**: แก้ไขการตั้งค่าใน Kong หรือในไฟล์ `src/middleware/rateLimit.js`

### Q6: จะ scale ระบบได้อย่างไร?

**A**: ใช้ Docker Swarm หรือ Kubernetes:
```bash
# Docker Swarm
docker swarm init
docker stack deploy -c docker-compose.yml trantech-api

# Kubernetes
kubectl apply -f k8s/
```

### Q7: จะ monitor performance ได้อย่างไร?

**A**: ใช้ Grafana dashboard ที่ `https://grafana.yourdomain.com`

### Q8: จะ setup development environment ได้อย่างไร?

**A**: 
```bash
# Development mode
./deploy.sh start development

# หรือรันแยกส่วน
npm install
npm run dev
```

### Q9: จะทำ load testing ได้อย่างไร?

**A**: ใช้เครื่องมือเช่น Apache Bench หรือ k6:
```bash
# Apache Bench
ab -n 1000 -c 10 https://api.yourdomain.com/health

# k6
k6 run loadtest.js
```

### Q10: จะ update ระบบได้อย่างไร?

**A**: 
```bash
# Pull latest code
git pull origin main

# Update และ restart
./deploy.sh update

# ทดสอบหลัง update
./scripts/test-api.sh all
```

---

## 📞 การติดต่อและสนับสนุน

### ทีมพัฒนา
- **Email**: dev@trantech.com
- **Slack**: #trantech-api-support
- **GitHub Issues**: https://github.com/poramettong128/trantech_api/issues

### เอกสารเพิ่มเติม
- [API Documentation](API_DOCUMENTATION.md)
- [SRS Document](SRS_DOCUMENT.md)
- [Production Deployment](PRODUCTION_DEPLOYMENT.md)
- [Project Structure](PROJECT_STRUCTURE.md)

---

## 📚 ภาคผนวก

### A. รายการ API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/login` | เข้าสู่ระบบ |
| GET | `/api/bill-adv-send` | ดึงข้อมูลทั้งหมด |
| GET | `/api/bill-adv-send/:id` | ดึงข้อมูลตาม ID |
| GET | `/api/bill-adv-send/by-billno/:billno` | ดึงข้อมูลตามเลขใบกำกับ |
| POST | `/api/bill-adv-send` | เพิ่มข้อมูลใหม่ |
| PUT | `/api/bill-adv-send/:id` | แก้ไขข้อมูลตาม ID |
| PATCH | `/api/bill-adv-send/update-by-billno` | แก้ไขตามเลขใบกำกับ |
| DELETE | `/api/bill-adv-send/:id` | ลบข้อมูล |

### B. Environment Variables

```bash
# Database
DB_HOST=localhost
DB_PORT=3306
DB_USER=admin
DB_PASSWORD=AdminPass2025!
DB_NAME=trantech_billadvsendsystem

# JWT
JWT_SECRET=your-super-secret-jwt-key-2025
JWT_REFRESH_SECRET=your-super-secret-refresh-key-2025

# API
PORT=3000
NODE_ENV=production

# Kong
KONG_ADMIN_URL=http://kong:8001
KONG_PROXY_URL=http://kong:8000
```

### C. Database Schema

```sql
-- Bill Adv Send Table
CREATE TABLE bill_adv_send (
    id INT PRIMARY KEY AUTO_INCREMENT,
    dpe_bill_no VARCHAR(255) NOT NULL UNIQUE,
    box_sn VARCHAR(255),
    status ENUM('PENDING','PROCESSING','COMPLETED','FAILED','CANCELLED'),
    remark TEXT,
    res TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

---

*เอกสารฉบับนี้ปรับปรุงล่าสุด: 7 พฤศจิกายน 2568*