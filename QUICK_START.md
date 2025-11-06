# 🎯 Quick Start Guide - เริ่มต้นใช้งาน Trantech API

## 📦 การติดตั้งด่วน (5 นาที)

### สำหรับ Development

```bash
# 1. Clone project
git clone https://github.com/poramettong128/trantech_api.git
cd trantech_api

# 2. เริ่มระบบ
./deploy.sh start

# 3. ทดสอบ API
curl http://localhost:8000/health
```

### สำหรับ Production

```bash
# 1. ตั้งค่า domain
./scripts/setup-dns.sh setup yourdomain.com

# 2. ติดตั้ง SSL
./scripts/setup-ssl.sh install yourdomain.com

# 3. Deploy
./deploy.sh start production
```

## 🔑 การเข้าสู่ระบบ

### ข้อมูลเริ่มต้น
- **Username**: `admin`
- **Password**: `Admin@2025`
- **API URL**: `http://localhost:8000`

### ตัวอย่างการ Login

```bash
# ส่ง login request
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"Admin@2025"}'

# จะได้ accessToken กลับมา
{
  "success": true,
  "accessToken": "eyJhbGciOiJIUzI1NiIs...",
  "user": {"id": 1, "username": "admin"}
}
```

## 📝 การใช้งาน API พื้นฐาน

### 1. ดูข้อมูลทั้งหมด

```bash
curl -H "Authorization: Bearer YOUR_TOKEN" \
  http://localhost:8000/api/bill-adv-send
```

### 2. เพิ่มข้อมูลใหม่

```bash
curl -X POST http://localhost:8000/api/bill-adv-send \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "dpe_bill_no": "ADV20251107001",
    "box_sn": "BOX001", 
    "status": "PENDING",
    "remark": "ทดสอบเพิ่มข้อมูล"
  }'
```

### 3. อัปเดตสถานะ

```bash
curl -X PATCH http://localhost:8000/api/bill-adv-send/update-by-billno \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "dpe_bill_no": "ADV20251107001",
    "status": "COMPLETED",
    "res": "ดำเนินการเสร็จสิ้น"
  }'
```

## 📊 การดู Monitoring

### Dashboard URLs
- **API Docs**: `http://localhost:8000/api-docs`
- **Grafana**: `http://localhost:3001` (admin/grafana_admin_2025)
- **Traefik**: `http://localhost:8080/dashboard/`

### ติดตั้ง Grafana Dashboard

```bash
./scripts/setup-grafana.sh install
```

## 🛠️ คำสั่งที่ใช้บ่อย

### การจัดการระบบ

```bash
# ดูสถานะ
./deploy.sh status

# ดู logs
./deploy.sh logs

# Restart service
./deploy.sh restart api

# Stop ระบบ
./deploy.sh stop

# Backup ข้อมูล
./scripts/backup-system.sh backup
```

### การทดสอบ

```bash
# ทดสอบ API ทั้งหมด
./scripts/test-api.sh all

# ทดสอบเฉพาะ authentication
./scripts/test-api.sh auth

# ทดสอบ performance
./scripts/test-api.sh performance
```

## 🔧 การแก้ไขปัญหาเบื้องต้น

### ถ้า API ไม่ตอบสนอง

```bash
# ตรวจสอบ containers
docker ps

# ดู logs
./deploy.sh logs api

# Restart
./deploy.sh restart
```

### ถ้าต่อ Database ไม่ได้

```bash
# ตรวจสอบ MySQL
./deploy.sh logs db

# เข้า MySQL shell
./deploy.sh db-shell
```

### ถ้า SSL ไม่ทำงาน

```bash
# ตรวจสอบ SSL status
./scripts/setup-ssl.sh status yourdomain.com

# ต่ออายุ certificate
./scripts/setup-ssl.sh renew yourdomain.com
```

## 📱 การใช้งานผ่าน Postman

### 1. Import Collection

สร้างไฟล์ `postman_collection.json`:

```json
{
  "info": {
    "name": "Trantech API",
    "description": "API Collection for Trantech Bill Adv Send"
  },
  "variable": [
    {
      "key": "base_url",
      "value": "http://localhost:8000"
    },
    {
      "key": "token",
      "value": ""
    }
  ],
  "item": [
    {
      "name": "Login",
      "request": {
        "method": "POST",
        "url": "{{base_url}}/api/auth/login",
        "body": {
          "mode": "raw",
          "raw": "{\"username\":\"admin\",\"password\":\"Admin@2025\"}"
        }
      }
    },
    {
      "name": "Get All Records",
      "request": {
        "method": "GET",
        "url": "{{base_url}}/api/bill-adv-send",
        "header": [
          {
            "key": "Authorization",
            "value": "Bearer {{token}}"
          }
        ]
      }
    }
  ]
}
```

### 2. การใช้งาน

1. Import collection ไปใน Postman
2. ส่ง Login request ก่อน
3. Copy `accessToken` ไปใส่ในตัวแปร `token`
4. ทดสอบ API อื่นๆ

## 📋 Checklist การใช้งาน

### สำหรับ Development
- [ ] Clone repository
- [ ] ตั้งค่า .env
- [ ] รัน `./deploy.sh start`
- [ ] ทดสอบ login
- [ ] ทดสอบ API endpoints
- [ ] ตรวจสอบ logs

### สำหรับ Production
- [ ] ตั้งค่า domain และ DNS
- [ ] ติดตั้ง SSL certificates
- [ ] Deploy ด้วย production config
- [ ] ติดตั้ง monitoring
- [ ] ตั้งค่า backup
- [ ] ทดสอบ full functionality
- [ ] ตั้งค่า alerts

## 📞 ขอความช่วยเหลือ

### หากมีปัญหา
1. ตรวจสอบ logs: `./deploy.sh logs`
2. ทดสอบ API: `./scripts/test-api.sh all`
3. ดู documentation: `USER_MANUAL.md`
4. สร้าง GitHub Issue

### ข้อมูลที่ควรรวมเมื่อรายงานปัญหา
- Error messages จาก logs
- ผลลัพธ์จาก `./deploy.sh status`
- ขั้นตอนที่ทำก่อนเกิดปัญหา
- Environment (development/production)

---

**เริ่มต้นใช้งานได้เลย! 🚀**

*สำหรับข้อมูลเพิ่มเติม อ่าน [USER_MANUAL.md](USER_MANUAL.md)*