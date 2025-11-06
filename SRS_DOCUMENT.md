# Software Requirements Specification (SRS)
## Trantech Bill Adv Send API - Full Stack Enterprise System
### Version 3.0.1
### Date: November 4, 2025

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [System Overview](#2-system-overview)
3. [System Architecture](#3-system-architecture)
4. [Database Design](#4-database-design)
5. [API Specifications](#5-api-specifications)
6. [Security Requirements](#6-security-requirements)
7. [Installation Guide](#7-installation-guide)
8. [Deployment Guide](#8-deployment-guide)
9. [Testing Procedures](#9-testing-procedures)
10. [Maintenance Guide](#10-maintenance-guide)
11. [Appendix](#11-appendix)

---

## 1. Introduction

### 1.1 Purpose
This document specifies the requirements and implementation details for the Trantech Bill Adv Send API system, a comprehensive enterprise-grade REST API for managing bill and box receipt operations.

### 1.2 Scope
The system provides:
- Complete CRUD operations for bill_adv_send records
- JWT-based authentication and role-based access control
- API Gateway integration with Kong
- Real-time monitoring and metrics
- Automated notifications
- Comprehensive audit logging

### 1.3 Definitions and Abbreviations
- **API**: Application Programming Interface
- **CRUD**: Create, Read, Update, Delete
- **JWT**: JSON Web Token
- **RBAC**: Role-Based Access Control
- **SRS**: Software Requirements Specification
- **DPE**: Delivery Processing Entity

### 1.4 References
- REST API Design Guidelines
- OAuth 2.0 Specification
- MySQL 8.0 Documentation
- Docker Compose Specification
- Kong Gateway Documentation

---

## 2. System Overview

### 2.1 System Context

```
┌─────────────────────────────────────────────────────────────┐
│                        Internet                              │
└────────────────────────┬────────────────────────────────────┘
                         │
                    ┌────▼────┐
                    │ Traefik │ (SSL Termination, Routing)
                    │  Proxy  │
                    └────┬────┘
                         │
          ┌──────────────┼──────────────┐
          │              │              │
     ┌────▼────┐    ┌───▼───┐    ┌────▼────┐
     │  Kong   │    │ Konga │    │ Grafana │
     │ Gateway │    │   UI  │    │  Dash   │
     └────┬────┘    └───────┘    └────┬────┘
          │                            │
     ┌────▼────┐                  ┌───▼────┐
     │   API   │◄─────────────────┤Prometh.│
     │ Service │                  └────────┘
     └────┬────┘
          │
     ┌────▼────┐
     │  MySQL  │
     │Database │
     └─────────┘
```

### 2.2 User Roles

| Role | Permissions | Description |
|------|-------------|-------------|
| **Admin** | Full access | Create, Read, Update, Delete all records; User management |
| **Operator** | Limited write | Create, Read, Update records; Cannot delete |
| **Viewer** | Read-only | View records only |

### 2.3 Technology Stack

| Component | Technology | Version |
|-----------|------------|---------|
| Runtime | Node.js | 20.x |
| Framework | Express | 4.19.x |
| Database | MySQL | 8.0.x |
| API Gateway | Kong OSS | 3.6.x |
| Reverse Proxy | Traefik | 3.1.x |
| Monitoring | Prometheus | Latest |
| Visualization | Grafana | 10.4.x |
| Containerization | Docker | 24.x |

---

## 3. System Architecture

### 3.1 Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                     Presentation Layer                       │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │ Swagger  │  │  Konga   │  │ Grafana  │  │ Traefik  │   │
│  │   UI     │  │   UI     │  │Dashboard │  │Dashboard │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────┼───────────────────────────────┐
│                      Gateway Layer                           │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              Kong API Gateway                        │    │
│  │  - Rate Limiting  - CORS  - Authentication          │    │
│  │  - Request Transform  - Response Transform          │    │
│  └─────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────┼───────────────────────────────┐
│                    Application Layer                         │
│  ┌─────────────────────────────────────────────────────┐    │
│  │            Express.js API Server                     │    │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐          │    │
│  │  │  Routes  │  │Middleware│  │  Utils   │          │    │
│  │  └──────────┘  └──────────┘  └──────────┘          │    │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐          │    │
│  │  │ Services │  │  Models  │  │ Metrics  │          │    │
│  │  └──────────┘  └──────────┘  └──────────┘          │    │
│  └─────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────┼───────────────────────────────┐
│                      Data Layer                              │
│  ┌──────────────────┐  ┌──────────────────┐                │
│  │ api_bill_adv_    │  │ trantech_advice  │                │
│  │ send_prod        │  │                  │                │
│  │ (API Internal)   │  │ (Business Data)  │                │
│  └──────────────────┘  └──────────────────┘                │
│  ┌─────────────────────────────────────────┐                │
│  │         Stored Procedures                │                │
│  │  - tmp_delete_bill                       │                │
│  │  - update_receive_serials                │                │
│  └─────────────────────────────────────────┘                │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────┼───────────────────────────────┐
│                   Monitoring Layer                           │
│  ┌──────────────────┐  ┌──────────────────┐                │
│  │   Prometheus     │  │   Grafana        │                │
│  │   (Metrics)      │  │   (Dashboards)   │                │
│  └──────────────────┘  └──────────────────┘                │
│  ┌──────────────────┐  ┌──────────────────┐                │
│  │   Winston        │  │   Audit Tables   │                │
│  │   (Logging)      │  │   (History)      │                │
│  └──────────────────┘  └──────────────────┘                │
└─────────────────────────────────────────────────────────────┘
```

### 3.2 Component Description

#### 3.2.1 API Server (Express.js)
- Handles HTTP requests
- Implements business logic
- Manages database connections
- Provides metrics endpoints

#### 3.2.2 Kong Gateway
- Request routing
- Rate limiting
- CORS handling
- Request/Response transformation
- API metrics collection

#### 3.2.3 Traefik Reverse Proxy
- SSL/TLS termination
- Automatic certificate management (Let's Encrypt)
- Load balancing
- Service discovery

#### 3.2.4 Monitoring Stack
- Prometheus: Metrics collection and storage
- Grafana: Visualization and dashboards
- Winston: Application logging
- Audit tables: Historical tracking

---

## 4. Database Design

### 4.1 Database Schema Overview

```
api_bill_adv_send_prod (API Internal Database)
├── users_roles
├── api_request_log
├── error_log
└── system_health_check_log

trantech_advice (Business Database)
├── bill_adv_send (Main table)
├── bill_cancellation_audit
├── procedure_execution_log
├── data_change_history
└── system_performance_metrics
```

### 4.2 Main Table: bill_adv_send

**Purpose:** Store bill and box receipt information

**Schema Definition:**

```sql
CREATE TABLE bill_adv_send (
  id INT NOT NULL AUTO_INCREMENT,
  dpe_bill_no VARCHAR(20) NOT NULL,
  box_sn VARCHAR(20) NOT NULL,
  status VARCHAR(20) DEFAULT NULL,
  receive_code VARCHAR(255) DEFAULT NULL,
  res TEXT DEFAULT NULL,
  insert_date DATETIME NOT NULL,
  timestamp TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  void ENUM('Y','N') DEFAULT 'N',
  remark VARCHAR(255) DEFAULT NULL,
  boxprice DECIMAL(10,2) DEFAULT NULL,
  boxfee DECIMAL(10,2) DEFAULT NULL,
  group_dtl_id VARCHAR(3) DEFAULT NULL,
  remark_tmg VARCHAR(255) DEFAULT NULL,
  unique_dpe_box VARCHAR(70) DEFAULT NULL,
  tmg_void ENUM('Y','N') DEFAULT 'N',
  check_count_dpe VARCHAR(10) DEFAULT NULL,
  receive_adv ENUM('Y','N') DEFAULT 'N',
  datetime_receive_adv DATETIME DEFAULT NULL,
  group_type VARCHAR(255) DEFAULT NULL,
  type_of_yellow VARCHAR(255) DEFAULT NULL,
  receive_id INT DEFAULT NULL,
  
  PRIMARY KEY (id, dpe_bill_no, box_sn),
  
  KEY idx_receive_code (receive_code),
  KEY idx_unique_dpe_box (unique_dpe_box),
  KEY idx_void (void),
  KEY idx_insert_date (insert_date),
  KEY idx_dpe_bill_no (dpe_bill_no),
  KEY idx_box_sn (box_sn),
  KEY idx_cancel_lookup (receive_code, box_sn, void),
  KEY idx_cancel_lookup_billno (dpe_bill_no, box_sn, void),
  KEY idx_update_billno (dpe_bill_no, void),
  KEY idx_get_billno_date (dpe_bill_no, insert_date DESC)
  
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

**Field Descriptions:**

| Field | Type | Null | Description |
|-------|------|------|-------------|
| id | INT | NO | Auto-increment primary key |
| dpe_bill_no | VARCHAR(20) | NO | Bill number (composite key) |
| box_sn | VARCHAR(20) | NO | Box serial number (composite key) |
| status | VARCHAR(20) | YES | Current status (PENDING, RECEIVED, COMPLETED) |
| receive_code | VARCHAR(255) | YES | Receipt code |
| res | TEXT | YES | Response message |
| insert_date | DATETIME | NO | Record creation date |
| timestamp | TIMESTAMP | YES | Last update timestamp (auto-updated) |
| void | ENUM('Y','N') | YES | Soft delete flag (default: N) |
| remark | VARCHAR(255) | YES | General remark |
| boxprice | DECIMAL(10,2) | YES | Box price |
| boxfee | DECIMAL(10,2) | YES | Box fee |
| group_dtl_id | VARCHAR(3) | YES | Group detail ID |
| remark_tmg | VARCHAR(255) | YES | TMG remark |
| unique_dpe_box | VARCHAR(70) | YES | Unique identifier |
| tmg_void | ENUM('Y','N') | YES | TMG void flag |
| check_count_dpe | VARCHAR(10) | YES | DPE check count |
| receive_adv | ENUM('Y','N') | YES | Advance receive flag |
| datetime_receive_adv | DATETIME | YES | Advance receive datetime |
| group_type | VARCHAR(255) | YES | Group type |
| type_of_yellow | VARCHAR(255) | YES | Yellow type classification |
| receive_id | INT | YES | Related receive ID |

### 4.3 Authentication Table: users_roles

```sql
CREATE TABLE users_roles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  email VARCHAR(100),
  role ENUM('admin','operator','viewer') DEFAULT 'viewer',
  active TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_username (username),
  INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 4.4 Audit Table: bill_cancellation_audit

```sql
CREATE TABLE bill_cancellation_audit (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  bill_adv_send_id INT NOT NULL,
  dpe_bill_no VARCHAR(20) NOT NULL,
  box_sn VARCHAR(20) NOT NULL,
  receive_code VARCHAR(255),
  previous_status VARCHAR(20),
  cancel_reason TEXT NOT NULL,
  cancelled_by VARCHAR(50) NOT NULL,
  cancelled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  ip_address VARCHAR(45),
  user_agent TEXT,
  stored_procedure_status JSON,
  rollback_performed BOOLEAN DEFAULT FALSE,
  rollback_reason TEXT,
  INDEX idx_bill_id (bill_adv_send_id),
  INDEX idx_dpe_bill_no (dpe_bill_no),
  INDEX idx_box_sn (box_sn),
  INDEX idx_cancelled_by (cancelled_by),
  INDEX idx_cancelled_at (cancelled_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 4.5 Stored Procedures

#### 4.5.1 tmp_delete_bill

**Purpose:** Clean up temporary data when bill is cancelled

**Signature:**
```sql
CALL tmp_delete_bill(p_bill_adv_send_id INT)
```

**Logic Flow:**
1. Validate input parameter
2. Retrieve bill information
3. Delete temporary processing records
4. Update related inventory
5. Clear cache entries
6. Log execution status

#### 4.5.2 update_receive_serials

**Purpose:** Update serial tracking after bill cancellation

**Signature:**
```sql
CALL update_receive_serials(p_bill_adv_send_id INT)
```

**Logic Flow:**
1. Validate input parameter
2. Get receive information
3. Update serial tracking status
4. Recalculate totals
5. Update summary tables
6. Log execution status

---

## 5. API Specifications

### 5.1 API Endpoints Summary

| # | Method | Endpoint | Description | Auth Required |
|---|--------|----------|-------------|---------------|
| 1 | POST | /api/auth/login | User authentication | No |
| 2 | POST | /api/auth/refresh | Refresh access token | No |
| 3 | GET | /api/auth/me | Get current user | Yes |
| 4 | POST | /api/bill-adv-send | Create record | Yes (admin, operator) |
| 5 | GET | /api/bill-adv-send | Get all records | Yes |
| 6 | GET | /api/bill-adv-send/:id | Get by ID | Yes |
| 7 | GET | /api/bill-adv-send/by-key/:bill/:box | Get by composite key | Yes |
| 8 | PUT | /api/bill-adv-send/:id | Update by ID | Yes (admin, operator) |
| 9 | PUT | /api/bill-adv-send/by-key/:bill/:box | Update by key | Yes (admin, operator) |
| 10 | DELETE | /api/bill-adv-send/:id | Soft delete | Yes (admin) |
| 11 | POST | /api/bill-adv-send/search | Search records | Yes |
| 12 | PATCH | /api/bill-adv-send/update-by-billno | Update by bill number | Yes (admin, operator) |
| 13 | POST | /api/bill-adv-send/cancel-item | Cancel item (same day) | Yes (admin, operator) |
| 14 | GET | /api/bill-adv-send/by-billno/:bill | Get by bill number | Yes |
| 15 | GET | /api/bill-adv-send/summary/:bill | Get summary | Yes |

### 5.2 Requirement 2: Update by Bill Number

**Endpoint:** PATCH /api/bill-adv-send/update-by-billno

**Purpose:** Update specific fields for all records matching dpe_bill_no

**Authorization:** Admin, Operator

**Request Body:**
```json
{
  "dpe_bill_no": "ADV20251103",
  "res": "Response text",
  "receive_code": "RC123",
  "status": "COMPLETED"
}
```

**Required Fields:**
- dpe_bill_no (mandatory)
- At least one of: res, receive_code, status

**Business Logic:**
1. Validate dpe_bill_no presence
2. Check at least one update field exists
3. Find active records (void = 'N')
4. Update specified fields
5. Set timestamp = NOW() automatically
6. Return affected row count

**Response (200):**
```json
{
  "success": true,
  "message": "Records updated successfully",
  "dpe_bill_no": "ADV20251103",
  "affected_rows": 3,
  "updated_fields": {
    "res": true,
    "receive_code": true,
    "status": true,
    "timestamp": true
  }
}
```

### 5.3 Requirement 3: Cancel Item (Same Day Only)

**Endpoint:** POST /api/bill-adv-send/cancel-item

**Purpose:** Cancel item with validation and stored procedure execution

**Authorization:** Admin, Operator

**Request Body Option 1 (receive_code):**
```json
{
  "receive_code": "RC123",
  "box_sn": "BX001",
  "bill_adv_send_id": 35,
  "remark": "Customer requested cancellation - duplicate order"
}
```

**Request Body Option 2 (dpe_bill_no):**
```json
{
  "dpe_bill_no": "ADV20251103",
  "box_sn": "BX001",
  "bill_adv_send_id": 35,
  "remark": "Item damaged during inspection"
}
```

**Required Fields:**
- box_sn (mandatory)
- receive_code OR dpe_bill_no (one required)
- bill_adv_send_id (mandatory)
- remark (mandatory, minimum 10 characters)

**Business Logic Flow:**

```
1. Validation
   ├─ Check box_sn present
   ├─ Check receive_code OR dpe_bill_no present
   ├─ Check bill_adv_send_id present
   └─ Check remark length >= 10 chars

2. Start Transaction

3. Find Record
   ├─ Query by receive_code + box_sn OR
   ├─ Query by dpe_bill_no + box_sn
   └─ Lock row with FOR UPDATE

4. Validate Record
   ├─ Check record exists
   ├─ Check not already voided
   ├─ Verify bill_adv_send_id matches
   └─ Check same day (DATE(insert_date) = CURDATE())

5. Update Record
   └─ SET void='Y', remark=?, timestamp=NOW()

6. Call Stored Procedures
   ├─ CALL tmp_delete_bill(?)
   └─ CALL update_receive_serials(?)

7. Insert Audit Log
   └─ Record cancellation details

8. Commit Transaction

9. Send Notifications
   └─ LINE/Slack notification

10. Return Response
```

### 5.4 Requirement 4: Get by Bill Number

**Endpoint:** GET /api/bill-adv-send/by-billno/:dpe_bill_no

**Purpose:** Retrieve all records and summary for specific bill number

**Authorization:** All authenticated users

**Path Parameter:**
- dpe_bill_no: Bill number (string, required)

**Response (200):**
```json
{
  "success": true,
  "dpe_bill_no": "ADV20251103",
  "total_records": 5,
  "summary": {
    "by_status": {
      "RECEIVED": 3,
      "COMPLETED": 1,
      "PENDING": 1
    },
    "by_void": {
      "N": 4,
      "Y": 1
    }
  },
  "records": [
    {
      "dpe_bill_no": "ADV20251103",
      "box_sn": "BX001",
      "status": "RECEIVED",
      "receive_code": "RC123",
      "res": "OK",
      "insert_date": "2025-11-04T10:00:00.000Z",
      "timestamp": "2025-11-04T10:30:00.000Z",
      "void": "N"
    }
  ]
}
```

---

## 6. Security Requirements

### 6.1 Authentication

**JWT (JSON Web Token) Based Authentication**

**Token Structure:**
```json
{
  "id": 1,
  "username": "admin",
  "role": "admin",
  "iat": 1699027200,
  "exp": 1699113600,
  "iss": "trantech-api",
  "aud": "trantech-clients"
}
```

**Token Expiration:**
- Access Token: 1 day
- Refresh Token: 7 days

**Password Requirements:**
- Minimum 8 characters
- At least one uppercase letter
- At least one lowercase letter
- At least one number
- At least one special character
- Hashed using bcrypt (10 rounds)

### 6.2 Authorization Matrix

| Endpoint | Admin | Operator | Viewer |
|----------|-------|----------|--------|
| POST /api/bill-adv-send | Allow | Allow | Deny |
| GET /api/bill-adv-send | Allow | Allow | Allow |
| PUT /api/bill-adv-send/:id | Allow | Allow | Deny |
| DELETE /api/bill-adv-send/:id | Allow | Deny | Deny |
| PATCH /update-by-billno | Allow | Allow | Deny |
| POST /cancel-item | Allow | Allow | Deny |
| POST /auth/register | Allow | Deny | Deny |

### 6.3 Rate Limiting

**Kong Gateway Configuration:**
```yaml
Rate Limiting:
  Per Minute: 100 requests
  Per Hour: 5000 requests
  Policy: local
  Fault Tolerant: true
```

### 6.4 CORS Policy

```javascript
Allowed Origins: * (configurable)
Allowed Methods: GET, POST, PUT, DELETE, OPTIONS, PATCH
Allowed Headers: Accept, Authorization, Content-Type, X-Requested-With
Exposed Headers: X-Auth-Token, X-Request-Id
Credentials: true
Max Age: 3600 seconds
```

### 6.5 Input Validation

**Validation Rules:**
1. SQL Injection Prevention: Parameterized queries only
2. XSS Prevention: HTML entity encoding
3. Field Length Limits: As per schema definition
4. Data Type Validation: Strong typing
5. Enum Validation: Whitelist approach

---

## 7. Installation Guide

### 7.1 Prerequisites

**System Requirements:**
```
Operating System: Linux (Ubuntu 22.04+ recommended)
CPU: 2+ cores
RAM: 4GB minimum, 8GB recommended
Disk: 20GB minimum
Network: Ports 80, 443, 3306, 8000, 8001 available
```

**Software Requirements:**
```
Docker: 24.0+
Docker Compose: 2.20+
Git: 2.x
```

### 7.2 Installation Steps

**Step 1: Clone Repository**
```bash
cd /opt
git clone https://github.com/trantech/bill-adv-send-api.git
cd bill-adv-send-api
```

**Step 2: Configure Environment**
```bash
cp .env.example .env
nano .env
```

Edit the following critical settings:
```bash
# Database
DB_PASS=YOUR_STRONG_PASSWORD_HERE

# JWT
JWT_SECRET=YOUR_SECRET_KEY_32_CHARS_MIN

# Kong
KONG_PG_PASSWORD=YOUR_KONG_PASSWORD_HERE

# Domains
DOMAIN_PRODUCTION=api2.trantech.co.th
DOMAIN_STAGING=staging.trantech.co.th

# Email for SSL
TRAEFIK_EMAIL=admin@trantech.co.th
```

**Step 3: Prepare Traefik SSL**
```bash
touch traefik/acme.json
chmod 600 traefik/acme.json
```

**Step 4: Make Scripts Executable**
```bash
chmod +x kong/init-services.sh
```

**Step 5: Build and Start Services**
```bash
docker compose up -d --build
```

**Step 6: Verify Services**
```bash
docker compose ps

# Expected output:
NAME                    STATUS              PORTS
bill-adv-send-api       running             
kong-gateway            running (healthy)   0.0.0.0:8000-8001->8000-8001/tcp
konga-dashboard         running             0.0.0.0:1337->1337/tcp
mysql-trantech          running (healthy)   0.0.0.0:3306->3306/tcp
prometheus              running             0.0.0.0:9090->9090/tcp
grafana                 running             0.0.0.0:3001->3000/tcp
traefik-proxy           running             0.0.0.0:80->80/tcp, 0.0.0.0:443->443/tcp
```

**Step 7: Initialize Kong**
```bash
# Wait 30 seconds for all services to be healthy
sleep 30

# Initialize Kong routes and plugins
docker compose exec kong sh -c "/etc/kong/init-services.sh"
```

**Step 8: Create Default Admin User**
```bash
docker compose exec mysql-trantech mysql -uroot -p${DB_PASS}

USE api_bill_adv_send_prod;

INSERT INTO users_roles (username, password, email, role) VALUES
('admin', '$2a$10$YourBcryptHashHere', 'admin@trantech.co.th', 'admin');

exit;
```

---

## 8. Deployment Guide

### 8.1 Development Environment

**docker-compose.dev.yml:**
```yaml
version: '3.9'
services:
  api:
    build: .
    command: npm run dev
    environment:
      NODE_ENV: development
    volumes:
      - .:/app
      - /app/node_modules
    ports:
      - "3000:3000"
```

### 8.2 Production Environment

**Pre-Deployment Checklist:**
```
[ ] Backup database
[ ] Update environment variables
[ ] Verify DNS records
[ ] Test staging environment
[ ] Notify stakeholders
[ ] Schedule maintenance window
```

**Deployment Steps:**
```bash
# 1. Backup
docker compose exec mysql-trantech mysqldump -uroot -p${DB_PASS} \
  --all-databases > backup_$(date +%Y%m%d_%H%M%S).sql

# 2. Pull latest code
git pull origin main

# 3. Update environment
cp .env.production .env

# 4. Rebuild and deploy
docker compose down
docker compose pull
docker compose up -d --build

# 5. Verify
curl https://api2.trantech.co.th/health
```

---

## 9. Testing Procedures

### 9.1 Unit Testing

**Test Framework:** Jest

**Sample Test Commands:**
```bash
npm test                    # Run all tests
npm run test:unit          # Run unit tests only
npm run test:integration   # Run integration tests
npm run test:coverage      # Generate coverage report
```

### 9.2 Integration Testing

**Test Scenarios:**

**Scenario 1: Complete Workflow**
```bash
#!/bin/bash

TOKEN=$(curl -s -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"Admin@2025"}' \
  | jq -r '.accessToken')

# 1. Create
RECORD=$(curl -s -X POST http://localhost:8000/api/bill-adv-send \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"dpe_bill_no":"INTTEST001","box_sn":"IBOX001","status":"PENDING"}')

RECORD_ID=$(echo $RECORD | jq -r '.id')
echo "Created record ID: $RECORD_ID"

# 2. Update by bill_no
curl -s -X PATCH http://localhost:8000/api/bill-adv-send/update-by-billno \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"dpe_bill_no":"INTTEST001","status":"RECEIVED"}' \
  | jq '.'

# 3. Get by bill_no
curl -s http://localhost:8000/api/bill-adv-send/by-billno/INTTEST001 \
  -H "Authorization: Bearer $TOKEN" \
  | jq '.'

# 4. Cancel
curl -s -X POST http://localhost:8000/api/bill-adv-send/cancel-item \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"dpe_bill_no\":\"INTTEST001\",\"box_sn\":\"IBOX001\",\"bill_adv_send_id\":$RECORD_ID,\"remark\":\"Integration test cancellation\"}" \
  | jq '.'
```

---

## 10. Maintenance Guide

### 10.1 Database Maintenance

**Daily Tasks:**
```bash
# Check database size
docker compose exec mysql-trantech mysql -uroot -p${DB_PASS} -e \
  "SELECT table_schema, 
   ROUND(SUM(data_length + index_length) / 1024 / 1024, 2) AS 'Size (MB)' 
   FROM information_schema.TABLES 
   GROUP BY table_schema;"

# Check slow queries
docker compose exec mysql-trantech mysql -uroot -p${DB_PASS} -e \
  "SELECT * FROM mysql.slow_log ORDER BY query_time DESC LIMIT 10;"
```

**Weekly Tasks:**
```bash
# Optimize tables
docker compose exec mysql-trantech mysql -uroot -p${DB_PASS} -e \
  "OPTIMIZE TABLE trantech_advice.bill_adv_send;"

# Analyze tables
docker compose exec mysql-trantech mysql -uroot -p${DB_PASS} -e \
  "ANALYZE TABLE trantech_advice.bill_adv_send;"
```

### 10.2 Log Management

**View Logs:**
```bash
# API logs
docker compose logs -f api --tail=100

# Kong logs
docker compose logs -f kong --tail=100

# Database logs
docker compose exec mysql-trantech tail -f /var/log/mysql/error.log
```

### 10.3 Performance Monitoring

**Check Metrics:**
```bash
# Prometheus metrics
curl http://localhost:9090/api/v1/query?query=up

# API metrics
curl http://localhost:8000/metrics

# Kong metrics
curl http://localhost:8001/metrics
```

---

## 11. Appendix

### 11.1 Environment Variables Reference

| Variable | Description | Example | Required |
|----------|-------------|---------|----------|
| NODE_ENV | Environment | production | Yes |
| PORT | API port | 3000 | Yes |
| DB_HOST | Database host | mysql-trantech | Yes |
| DB_PORT | Database port | 3306 | Yes |
| DB_USER | Database user | root | Yes |
| DB_PASS | Database password | Trantech@128 | Yes |
| DB_NAME_API | API database | api_bill_adv_send_prod | Yes |
| DB_NAME_BUSINESS | Business database | trantech_advice | Yes |
| JWT_SECRET | JWT secret key | min 32 characters | Yes |
| JWT_EXPIRE | Access token expiry | 1d | Yes |
| LINE_TOKEN | LINE Notify token | Optional | No |
| SLACK_WEBHOOK | Slack webhook URL | Optional | No |
| DOMAIN_PRODUCTION | Production domain | api2.trantech.co.th | Yes |
| DOMAIN_STAGING | Staging domain | staging.trantech.co.th | Yes |
| TRAEFIK_EMAIL | SSL certificate email | admin@trantech.co.th | Yes |

### 11.2 Error Codes Reference

| Code | Message | Description | Solution |
|------|---------|-------------|----------|
| 400 | Bad Request | Invalid input | Check request format |
| 401 | Unauthorized | Missing/invalid token | Login again |
| 403 | Forbidden | Insufficient permissions | Check user role |
| 404 | Not Found | Resource not found | Verify ID/parameters |
| 409 | Conflict | Duplicate entry | Use different key |
| 500 | Internal Server Error | Server error | Check logs |
| 503 | Service Unavailable | Service down | Check service status |

### 11.3 Troubleshooting Guide

**Problem: Cannot connect to database**
```bash
# Check database service
docker compose ps mysql-trantech

# Check logs
docker compose logs mysql-trantech

# Test connection
docker compose exec mysql-trantech mysql -uroot -p${DB_PASS} -e "SELECT 1;"
```

**Problem: API returns 500 error**
```bash
# Check API logs
docker compose logs api --tail=50

# Check error log table
docker compose exec mysql-trantech mysql -uroot -p${DB_PASS} -e \
  "SELECT * FROM trantech_advice.error_log ORDER BY created_at DESC LIMIT 10;"
```

### 11.4 Contact Information

**Technical Support:**
- Email: support@trantech.co.th
- Slack: #api-support
- On-call: +66-XXX-XXXX

**Development Team:**
- Lead Developer: dev-lead@trantech.co.th
- DevOps: devops@trantech.co.th
- Database Admin: dba@trantech.co.th

**Documentation:**
- API Docs: https://api2.trantech.co.th/api-docs
- Internal Wiki: https://wiki.trantech.co.th
- GitHub: https://github.com/trantech/bill-adv-send-api

---

## Document Control

**Version History:**

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2025-11-01 | Dev Team | Initial draft |
| 2.0 | 2025-11-03 | Dev Team | Added requirements 2-4 |
| 3.0 | 2025-11-04 | Dev Team | Complete enterprise version |
| 3.0.1 | 2025-11-04 | Dev Team | Final SRS documentation |

**Approval:**

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Project Manager |  |  |  |
| Technical Lead |  |  |  |
| QA Manager |  |  |  |
| Business Owner |  |  |  |

---

**END OF DOCUMENT**