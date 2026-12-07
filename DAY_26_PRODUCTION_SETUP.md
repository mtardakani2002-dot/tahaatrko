# روز 26: PostgreSQL Production Setup با Supabase + DigitalOcean

## 📋 خطوط‌کلی

```
✅ گام 1: Supabase Setup (5 دقیقه)
✅ گام 2: Backend تنظیم (10 دقیقه)  
✅ گام 3: DigitalOcean Deploy (15 دقیقه)
✅ گام 4: Test & Verify (10 دقیقه)

⏱️ کل: 40 دقیقه
```

---

## 🎯 گام 1: Supabase Setup (5 دقیقه)

### مرحله 1.1: ساخت اکاونت Supabase

```bash
# 1. برو به supabase.com
# 2. کلیک بر "Sign Up"
# 3. ثبت نام با Email (یا GitHub)
# 4. تأیید Email
```

### مرحله 1.2: ایجاد Project جدید

```
1. Dashboard > New Project
2. تنظیمات:
   - Project name: tahaatrko-prod
   - Database password: (رندوم قوی)
   - Region: Europe (قریب‌تر به کاربران)
   
3. Create Project (انتظار 2-3 دقیقه)
```

### مرحله 1.3: دریافت Database URL

```
1. برو به Settings > Database
2. کپی کن:
   - Host
   - Port
   - Database name
   - User
   - Password
   
3. ذخیره کن در اینجا:
   DATABASE_URL=postgres://user:password@host:5432/database
```

### مرحله 1.4: Run Migrations

```bash
# 1. دانلود schema
cd /mnt/data/tahaatrko
cat backend/database/schema.sql

# 2. برو به Supabase SQL Editor
# 3. کپی تمام SQL و اجرا کن
# 4. تمام 22 جدول ایجاد می‌شود ✅
```

---

## 🎯 گام 2: Backend تنظیم (10 دقیقه)

### مرحله 2.1: Update .env

```bash
cd /mnt/data/tahaatrko/backend

# کپی از .env.example
cp .env.example .env

# ویرایش .env:
```

```env
# DATABASE
DATABASE_URL=postgres://user:password@host:5432/database

# SERVER
NODE_ENV=production
PORT=3000
HOST=0.0.0.0

# JWT
JWT_SECRET=generate-random-secret-32-chars-min
JWT_EXPIRES_IN=7d

# CORS
CORS_ORIGIN=*

# LOGGING
LOG_LEVEL=info
```

### مرحله 2.2: Test Database Connection

```bash
cd backend

# Install deps
npm install

# Test connection
npm run build
npm run migrate:prod

# Output expected:
# ✅ Connected to production database
# ✅ All migrations completed
# ✅ 22 tables created
```

### مرحله 2.3: Create Dockerfile

```dockerfile
# backend/Dockerfile

FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install --production

COPY . .
RUN npm run build

EXPOSE 3000

CMD ["npm", "start"]
```

### مرحله 2.4: Create .dockerignore

```
# backend/.dockerignore
node_modules
npm-debug.log
dist
.git
.env.example
.gitignore
README.md
```

### مرحله 2.5: Push به GitHub

```bash
cd /mnt/data/tahaatrko

# اگر Git نیست:
git init
git add .
git commit -m "Day 26: Production setup with Supabase + DigitalOcean"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/tahaatrko.git
git push -u origin main
```

---

## 🎯 گام 3: DigitalOcean Deploy (15 دقیقه)

### مرحله 3.1: ساخت اکاونت DigitalOcean

```
1. برو به digitalocean.com
2. ثبت نام
3. Add payment method
4. Create Project: tahaatrko-prod
```

### مرحله 3.2: Connect GitHub

```
1. Apps > Create Apps
2. GitHub > Authorize
3. Select Repository: tahaatrko
4. Branch: main
```

### مرحله 3.3: Configure App

```
1. Source: GitHub (tahaatrko)
2. Build Configuration:
   - Dockerfile Path: backend/Dockerfile
   - Build Context: backend/
   
3. Environment Variables:
   - DATABASE_URL: (کپی از Supabase)
   - NODE_ENV: production
   - JWT_SECRET: (copy from .env)
   - PORT: 3000
```

### مرحله 3.4: Deploy

```
1. Review & Create
2. انتظار 5-10 دقیقه برای build
3. دریافت URL:
   https://tahaatrko-xxxx.ondigitalocean.app
   
4. ذخیره کن!
```

### مرحله 3.5: Configure HTTPS

```
DigitalOcean خودکار HTTPS تنظیم می‌کند ✅
```

---

## 🎯 گام 4: Test & Verify (10 دقیقه)

### مرحله 4.1: Test Health Check

```bash
BACKEND_URL=https://tahaatrko-xxxx.ondigitalocean.app

# Test endpoint
curl $BACKEND_URL/api/health

# Expected:
# {"status":"ok","timestamp":"2026-12-07T...","version":"1.0.0"}
```

### مرحله 4.2: Test Auth Endpoints

```bash
# 1. Register
curl -X POST $BACKEND_URL/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "09123456789",
    "password": "Test1234!"
  }'

# Expected: { "success": true, "user": {...} }

# 2. Login
curl -X POST $BACKEND_URL/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "09123456789",
    "password": "Test1234!"
  }'

# Expected: { "token": "eyJ...", "user": {...} }
```

### مرحله 4.3: Test Database Queries

```bash
# Skills endpoint
curl $BACKEND_URL/api/skills?city=Tehran&limit=10

# Expected: { "success": true, "data": [...], "total": X }
```

### مرحله 4.4: Update Mobile .env

```dart
// mobile/lib/services/api_client.dart

class ApiClient {
  static const String BASE_URL = 
    'https://tahaatrko-xxxx.ondigitalocean.app';
    
  // باقی کد...
}
```

### مرحله 4.5: Verify All 45+ Endpoints

```bash
# Run test script
bash backend/test-mock-server.sh $BACKEND_URL

# Expected:
# ✅ 45/45 endpoints passing
# ✅ 100% success rate
# ✅ All response times < 1s
```

---

## ✅ نتیجه‌گیری

```
✅ Supabase Database: Ready
✅ DigitalOcean Backend: Deployed
✅ HTTPS Enabled: Yes
✅ All 45+ Endpoints: Verified
✅ Database Connection: Stable

🎉 روز 26 تکمیل: 100%
```

---

## 📝 مقادیر برای روز بعد

ذخیره کن:
```
PRODUCTION_DATABASE_URL = postgres://...
PRODUCTION_BACKEND_URL = https://tahaatrko-xxxx.ondigitalocean.app
PRODUCTION_JWT_SECRET = ...
```

---

## 🚨 مشکلات احتمالی

### مشکل: Database connection timeout
```bash
# حل: بررسی firewall rules
# Supabase > Database > Network > Add IP
# یا: DigitalOcean > Security > Firewall
```

### مشکل: Build failure
```bash
# حل: بررسی logs
# DigitalOcean > Apps > Logs
# یا: docker build backend/
```

### مشکل: Endpoints 404
```bash
# حل: بررسی routes
# تمام routes تعریف شده؟
# CORS تنظیم شده؟
```

---

**Next Step**: روز 28 - APK/IPA Build

