# ✅ روز 26: Checklist Production Setup

## مرحله 0️⃣ : آماده سازی اولیه (5 دقیقه)

- [ ] Backend script اجرا کن:
```bash
cd /mnt/data/tahaatrko/backend
bash setup-production.sh
```

- [ ] چک کن که همه چیز compile شد:
```bash
npm run build
```

- [ ] Git setup (اگر نشده):
```bash
cd /mnt/data/tahaatrko
git init
git add .
git commit -m "Day 26: Production setup"
git branch -M main
```

---

## مرحله 1️⃣ : Supabase Setup (5 دقیقه)

### 1.1 اکاونت Supabase
- [ ] برو به https://supabase.com
- [ ] کلیک کن "Sign Up"
- [ ] ثبت نام با Email یا GitHub
- [ ] تأیید Email

### 1.2 Project جدید
- [ ] Dashboard > New Project
- [ ] تنظیمات:
  - [ ] Project name: `tahaatrko-prod`
  - [ ] Database password: `[رندوم قوی]`
  - [ ] Region: `Europe (Frankfurt)`
- [ ] Create Project (انتظار 2-3 دقیقه)

### 1.3 دریافت Database URL
- [ ] Settings > Database
- [ ] کپی کن Connection String:
```
postgres://postgres:[PASSWORD]@[HOST]:[PORT]/postgres
```
- [ ] ذخیره کن **جایی امن** ⚠️

### 1.4 Run Migrations
- [ ] برو به Supabase > SQL Editor
- [ ] دانلود schema:
```bash
cat /mnt/data/tahaatrko/backend/src/database/schema.sql
```
- [ ] کپی **تمام SQL** و پیست کن در Supabase
- [ ] اجرا کن
- [ ] چک کن 22 جدول ایجاد شد ✅

---

## مرحله 2️⃣ : Backend Configuration (10 دقیقه)

### 2.1 Update .env
```bash
cd /mnt/data/tahaatrko/backend
cp .env.production .env
```

- [ ] ویرایش `.env`:
```env
DATABASE_URL=postgres://postgres:[PASSWORD]@[HOST]:5432/postgres
NODE_ENV=production
PORT=3000
HOST=0.0.0.0
JWT_SECRET=[GENERATE-THIS]
JWT_EXPIRY=7d
LOG_LEVEL=info
CORS_ORIGIN=*
```

### 2.2 تولید JWT_SECRET
```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```
- [ ] کپی output و پیست کن در `JWT_SECRET=...`

### 2.3 Test Local Connection
```bash
npm run build
npm start
```

- [ ] منتظر شو تا ببینی:
```
Server running on http://0.0.0.0:3000
Connected to database: tahaatrko
```

- [ ] در terminal دیگر تست کن:
```bash
curl http://localhost:3000/api/health
# Expected: {"status":"ok",...}
```

- [ ] Stop server: `Ctrl+C`

---

## مرحله 3️⃣ : GitHub Push (5 دقیقه)

### 3.1 اگر GitHub repo نیست
- [ ] برو به https://github.com/new
- [ ] نام: `tahaatrko`
- [ ] Public ✅
- [ ] Create repository

### 3.2 Push کد
```bash
cd /mnt/data/tahaatrko

# اگر git init نشده:
git init
git add .
git commit -m "Day 26: Production setup - Supabase + DigitalOcean"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/tahaatrko.git
git push -u origin main
```

- [ ] چک کن کد توی GitHub است

---

## مرحله 4️⃣ : DigitalOcean Deploy (15 دقیقه)

### 4.1 DigitalOcean Account
- [ ] برو به https://digitalocean.com
- [ ] ثبت نام
- [ ] Add Payment Method
- [ ] Create Project: `tahaatrko-prod`

### 4.2 Connect GitHub
- [ ] Left sidebar > Apps
- [ ] Create Apps
- [ ] GitHub > Authorize
- [ ] Select repository: `tahaatrko`
- [ ] Branch: `main` ✅

### 4.3 Build Configuration
- [ ] Source: GitHub `tahaatrko`
- [ ] Edit Build Configuration:
  - [ ] Dockerfile Path: `backend/Dockerfile` ✅
  - [ ] Build Context: `backend/` ✅

### 4.4 Environment Variables
- [ ] Add all from .env:
  - [ ] `DATABASE_URL` = `postgres://postgres:...`
  - [ ] `NODE_ENV` = `production`
  - [ ] `JWT_SECRET` = `[same as local]`
  - [ ] `PORT` = `3000`
  - [ ] `LOG_LEVEL` = `info`

### 4.5 Deploy
- [ ] Review & Create
- [ ] انتظار 5-10 دقیقه برای build
- [ ] دریافت URL:
```
https://tahaatrko-xxxx.ondigitalocean.app
```
- [ ] ذخیره کن! 📌

---

## مرحله 5️⃣ : Test & Verify (10 دقیقه)

### 5.1 Health Check
```bash
BACKEND_URL="https://tahaatrko-xxxx.ondigitalocean.app"

curl $BACKEND_URL/api/health
# Expected: {"status":"ok",...}
```

- [ ] ✅ Response OK

### 5.2 Auth Test
```bash
# Register
curl -X POST $BACKEND_URL/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "09123456789",
    "password": "Test1234!",
    "firstName": "تست",
    "lastName": "کاربر"
  }'

# Expected: {"success":true,"user":{...},"token":"..."}
```

- [ ] ✅ Register OK

```bash
# Login
curl -X POST $BACKEND_URL/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "phone": "09123456789",
    "password": "Test1234!"
  }'

# Expected: {"token":"...","user":{...}}
```

- [ ] ✅ Login OK

### 5.3 Skills Endpoint
```bash
curl "$BACKEND_URL/api/skills?city=Tehran&limit=5"

# Expected: {"success":true,"data":[...],"total":X}
```

- [ ] ✅ Skills OK

### 5.4 Database Check
```bash
curl "$BACKEND_URL/api/users/profile" \
  -H "Authorization: Bearer [TOKEN_FROM_LOGIN]"

# Expected: {"success":true,"user":{...}}
```

- [ ] ✅ Protected endpoint OK

---

## مرحله 6️⃣ : Update Mobile Config (5 دقیقه)

### 6.1 Update API Base URL
```bash
cd /mnt/data/tahaatrko/mobile
nano lib/services/api_client.dart
```

- [ ] جستجو کن برای `BASE_URL`
- [ ] تغییر دهید:
```dart
class ApiClient {
  static const String BASE_URL = 
    'https://tahaatrko-xxxx.ondigitalocean.app';
}
```

- [ ] ذخیره کن (`Ctrl+O`, `Enter`, `Ctrl+X`)

---

## مرحله 7️⃣ : Verification (5 دقیقه)

- [ ] تمام 45+ endpoints کار می‌کند ✅
- [ ] Database mutations کار می‌کند ✅
- [ ] Auth flow کامل است ✅
- [ ] No errors in DigitalOcean logs ✅

**Run automated tests:**
```bash
cd /mnt/data/tahaatrko/backend
bash test-mock-server.sh $BACKEND_URL
```

- [ ] 45/45 endpoints passing

---

## 📋 مقادیر مهم (ذخیره کن!)

```
PRODUCTION_DATABASE_URL = postgres://postgres:[PASSWORD]@[HOST]:5432/postgres
PRODUCTION_BACKEND_URL = https://tahaatrko-xxxx.ondigitalocean.app
PRODUCTION_JWT_SECRET = [GENERATED]
PRODUCTION_API_KEY = [FOR_MOBILE]
```

---

## ✅ نتیجه‌گیری

```
✅ Supabase Database: Ready & Verified
✅ DigitalOcean Backend: Deployed & Live
✅ All 45+ Endpoints: Operational
✅ Database Connection: Stable
✅ HTTPS Enabled: Yes
✅ Mobile Config: Updated

🎉 روز 26 تکمیل: 100%
⏱️  بعدی: روز 28 - APK/IPA Build
```

---

## 🚨 مشکلات شایع

### ❌ Database connection timeout
```
حل: Supabase > Database > Network
کلیک "Add IP address" برای DigitalOcean IP
یا: تنظیم "Allow all IPs"
```

### ❌ Build failure
```
حل: DigitalOcean > Apps > Logs > Runtime Logs
ببین خطا در کجاست
Rebuild: کلیک "Build" دوباره
```

### ❌ Endpoints return 404
```
حل: چک کن تمام routes تعریف شده
چک کن CORS تنظیم شده: CORS_ORIGIN=*
```

### ❌ Slow responses
```
حل: چک کن database query times
DigitalOcean > Insights > Resource usage
Optimize queries در Service layer
```

---

**اگر مشکل دارید، لاگ‌ها رو چک کنید:**
```bash
DigitalOcean > Apps > Logs > Runtime
```

