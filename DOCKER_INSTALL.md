# 🐳 Docker Installation Guide

## 📋 คำแนะนำการติดตั้งและใช้งาน Docker

### 🚀 วิธีใช้งานสคริปต์ติดตั้ง

สคริปต์ `docker-install.sh` จะช่วยติดตั้งและจัดการ Docker containers สำหรับโปรเจค Trantech API

## 📥 การติดตั้งครั้งแรก

### ขั้นตอนที่ 1: ติดตั้ง Docker

```bash
# ติดตั้ง Docker และ Docker Compose
./docker-install.sh install

# หรือติดตั้งและ setup ทั้งหมดในคำสั่งเดียว
./docker-install.sh setup
```

### ขั้นตอนที่ 2: ตรวจสอบการติดตั้ง

```bash
# ตรวจสอบสถานะบริการทั้งหมด
./docker-install.sh status

# ทำ health check
./docker-install.sh health
```

## 🛠️ การใช้งานประจำ

### เริ่มต้นระบบ

```bash
# เริ่มในโหมด Production
./docker-install.sh start

# เริ่มในโหมด Development (hot reload)
./docker-install.sh start-dev
```

### หยุดและรีสตาร์ทระบบ

```bash
# หยุดบริการทั้งหมด
./docker-install.sh stop

# รีสตาร์ทระบบ
./docker-install.sh restart
```

### ดู Logs

```bash
# ดู logs ทั้งหมด
./docker-install.sh logs

# ดู logs เฉพาะ service
./docker-install.sh logs api
./docker-install.sh logs mysql
./docker-install.sh logs kong
```

## 🔧 การจัดการข้อมูล

### Backup ข้อมูล

```bash
# สำรองข้อมูลอัตโนมัติ
./docker-install.sh backup

# ข้อมูลจะเก็บใน ./backups/ พร้อมวันที่และเวลา
```

### Restore ข้อมูล

```bash
# กู้คืนข้อมูลจาก backup
./docker-install.sh restore ./backups/20251107_123000
```

## 🧹 การทำความสะอาด

```bash
# ลบ containers, images, volumes ที่ไม่ใช้
./docker-install.sh cleanup
```

## 📊 URL Services หลังติดตั้ง

เมื่อระบบทำงานแล้ว สามารถเข้าถึงบริการต่างๆ ได้ที่:

- **🔌 API Endpoint**: `http://localhost:8000`
- **📖 API Documentation**: `http://localhost:8000/api-docs`
- **📊 Grafana Dashboard**: `http://localhost:3001`
- **🚦 Traefik Dashboard**: `http://localhost:8080`

## 🔐 ข้อมูล Login เริ่มต้น

### API Users
- **Admin**: `admin` / `Admin@2025`
- **Operator**: `operator1` / `Operator@2025`
- **Viewer**: `viewer1` / `Viewer@2025`

### Grafana
- **Username**: `admin`
- **Password**: `grafana_admin_2025`

## 🐛 การแก้ไขปัญหา

### ปัญหา Docker ไม่ทำงาน

```bash
# ตรวจสอบ Docker service
sudo systemctl status docker  # Linux
# หรือเปิด Docker Desktop    # macOS/Windows

# Restart Docker service
sudo systemctl restart docker  # Linux
```

### ปัญหา Port ถูกใช้งานแล้ว

```bash
# ตรวจสอบ port ที่ใช้งานอยู่
lsof -i :8000  # API port
lsof -i :3001  # Grafana port
lsof -i :3306  # MySQL port

# ปิด process ที่ใช้ port
kill -9 <PID>
```

### ปัญหา Permission

```bash
# เพิ่ม user เข้า docker group (Linux)
sudo usermod -aG docker $USER
# จากนั้น logout และ login ใหม่
```

### ปัญหา Memory หรือ Disk Space

```bash
# ตรวจสอบ disk space
df -h

# ทำความสะอาด Docker
./docker-install.sh cleanup

# Remove unused Docker objects
docker system prune -a --volumes
```

## 📝 ไฟล์ที่สำคัญ

### Configuration Files
- **docker-compose.yml** - การตั้งค่า services หลัก
- **docker-compose.dev.yml** - การตั้งค่าสำหรับ development
- **.env** - ตัวแปร environment
- **Dockerfile** - การ build API image

### Scripts
- **docker-install.sh** - สคริปต์ติดตั้งและจัดการหลัก
- **deploy.sh** - สคริปต์ deployment แบบง่าย

## 🔄 การ Update โปรเจค

```bash
# Pull โค้ดใหม่
git pull origin main

# Build images ใหม่
./docker-install.sh build

# Restart บริการ
./docker-install.sh restart
```

## 🎯 Quick Commands

```bash
# Setup ครั้งแรก
./docker-install.sh setup

# เริ่มระบบ
./docker-install.sh start

# ดูสถานะ
./docker-install.sh status

# ดู logs
./docker-install.sh logs

# ทำ backup
./docker-install.sh backup

# หยุดระบบ
./docker-install.sh stop
```

## 🆘 ขอความช่วยเหลือ

```bash
# ดูคำแนะนำการใช้งาน
./docker-install.sh help

# หรืออ่านเอกสารเพิ่มเติม
# - USER_MANUAL.md
# - QUICK_START.md
# - README.md
```

---

**เริ่มต้นใช้งานได้เลย! 🐳**

*สำหรับรายละเอียดเพิ่มเติม กรุณาอ่าน [USER_MANUAL.md](USER_MANUAL.md)*