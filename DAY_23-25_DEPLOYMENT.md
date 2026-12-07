# روز ۲۳-۲۵: استقرار به Production

**هدف**: MVP را به production منتقل کنید و آزمایش کنید
**مهلت**: روز ۲۵ شب
**وضعیت**: 🔵 منتظر شروع

---

## 📋 چک‌لیست پیش‌استقرار

### بک‌اند Preparation

```bash
# ۱. بررسی Environment
cp .env.example .env.production
# ویرایش مقادیر:
# NODE_ENV=production
# DATABASE_URL=postgres://prod_user:prod_pass@prod_host:5432/tahaatrko_prod
# JWT_SECRET=[۳۲ کاراکتر تصادفی]
# API_PORT=3000
# CORS_ORIGIN=https://tahaatrko.ir

# ۲. Build & Test
npm run build
npm run test

# ۳. بررسی Dependencies
npm audit
npm audit fix

# ۴. Database Migrations
npm run migrate:status
npm run migrate:up --env production

# ۵. Seed Production (Users, Skills)
npm run seed:production

# ۶. بررسی سیستم کاربر 'app-creator'
psql -U prod_user -d tahaatrko_prod -c \
  "SELECT id, phone, name, balance FROM users WHERE phone = 'app-creator' LIMIT 1;"
# انتظار: رکورد یک برای سیستم
```

**چک‌لیست:**
- [ ] .env.production موجود و صحیح
- [ ] Build موفق
- [ ] تمام تست‌ها پاس
- [ ] npm audit خالی
- [ ] Migrations موفق
- [ ] Seed داده‌ها بارگذاری شد
- [ ] User 'app-creator' موجود

---

### موبایل Preparation

```bash
# ۱. تغییر API_URL
# File: lib/services/api_client.dart
# FROM: const String baseUrl = 'http://localhost:3000';
# TO:   const String baseUrl = 'https://api.tahaatrko.ir';

# ۲. فعال‌کردن Release Mode
# File: pubspec.yaml
# build_number و build_version بروز شود

# ۳. Build Release APK/IPA
flutter build apk --release
# یا
flutter build ipa --release

# ۴. بررسی Signing
keytool -list -v -keystore android/app/release-keystore.jks

# ۵. بررسی Localization
grep -r "const String baseUrl" lib/
```

**چک‌لیست:**
- [ ] API_URL به production تغییر کرده
- [ ] Release build بدون warnings
- [ ] APK/IPA اندازه معقول (< ۱۲۰ MB)
- [ ] Signing معتبر
- [ ] Localization کامل

---

## 🚀 مرحله ۱: استقرار بک‌اند (روز ۲۳ صبح)

### ۱-الف: سرور و دیتابیس

```bash
# ۱. اتصال سرور Production
ssh prod_user@tahaatrko-prod.ir

# ۲. Clone Repository
cd /opt/apps
git clone https://github.com/tahaatrko/backend.git tahaatrko-backend
cd tahaatrko-backend
git checkout main

# ۳. نصب Dependencies
npm ci --only=production

# ۴. تنظیم Environment
nano .env.production
# [تکمیل مقادیر]

# ۵. تنظیم PM2
pm2 start src/server.ts --name "tahaatrko-backend" --env production

# ۶. بررسی
pm2 status
curl -v https://api.tahaatrko.ir/health
```

**نتیجه انتظار:**
```
✓ Online  tahaatrko-backend  0      0s      0
✓ {"status":"ok","timestamp":"2026-12-23T..."}
```

**چک‌لیست:**
- [ ] Repository کلون شده
- [ ] Dependencies نصب شده
- [ ] .env.production موجود
- [ ] PM2 اجرا شده
- [ ] Health check پاسخ

---

### ۱-ب: دیتابیس Migrations

```bash
# ۱. اتصال دیتابیس
psql postgresql://prod_user:prod_pass@tahaatrko-prod.ir:5432/tahaatrko_prod

# ۲. بررسی Migrations
SELECT * FROM migrations ORDER BY run_on DESC LIMIT 5;

# ۳. اجرای Migrations (از سرور)
cd /opt/apps/tahaatrko-backend
npm run migrate:up

# ۴. بررسی جداول
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' ORDER BY table_name;

# ۵. بررسی کاربر سیستم
SELECT * FROM users WHERE phone = 'app-creator';
```

**نتیجه انتظار:**
```
 id  | phone       | name        | balance | created_at
-----+-------------+-------------+---------+--------------------
  1  | app-creator | سیستم      |     0   | 2026-12-23 09:00:00
```

**چک‌لیست:**
- [ ] Migrations اجرا شده
- [ ] تمام جداول موجود
- [ ] User 'app-creator' موجود
- [ ] Schema صحیح

---

### ۱-ج: تست بک‌اند API

```bash
# ۱. تست Health
curl -v https://api.tahaatrko.ir/health

# ۲. تست Auth
curl -X POST https://api.tahaatrko.ir/api/v1/auth/phone \
  -H "Content-Type: application/json" \
  -d '{"phone":"09121234567"}'

# ۳. تست Skills
curl -v https://api.tahaatrko.ir/api/v1/skills?limit=5

# ۴. تست Swaps (نیاز به توکن)
curl -v https://api.tahaatrko.ir/api/v1/swaps \
  -H "Authorization: Bearer YOUR_TOKEN"

# ۵. لاگ بررسی
pm2 logs tahaatrko-backend | head -50
```

**چک‌لیست:**
- [ ] Health check ✓
- [ ] Auth endpoint کار
- [ ] Skills endpoint کار
- [ ] Swaps endpoint کار
- [ ] بدون Error لاگ

---

## 📱 مرحله ۲: استقرار موبایل (روز ۲۳ بعد‌ازظهر)

### ۲-الف: Google Play Store

```bash
# ۱. بررسی Signing
keytool -list -v -keystore tahaatrko-android-keystore.jks

# ۲. Build signed APK
cd /mnt/data/tahaatrko/mobile
flutter build apk --release

# ۳. بررسی اندازه
ls -lh build/app/outputs/flutter-apk/app-release.apk

# ۴. Upload به Play Console
# UI: https://play.google.com/console
# - Create Release
# - Upload APK
# - Review & Publish

# ۵. لیست تطابق
# - Minimum SDK: 21
# - Target SDK: 34
# - Locales: fa-IR, en-US
# - Permissions: Camera, Gallery, Location
```

**چک‌لیست:**
- [ ] Keystore موجود و معتبر
- [ ] APK Release ساخت‌شده
- [ ] اندازه < ۱۲۰ MB
- [ ] به Play Console آپلود شده
- [ ] تایید pending (۱-۲ ساعت)

---

### ۲-ب: TestFlight / Apple App Store

```bash
# ۱. Build IPA
flutter build ipa --release

# ۲. فایل
ls -lh build/ios/ipa/tahaatrko.ipa

# ۳. Upload to App Store Connect
# - Xcode: Product > Archive
# - Organizer > Distribute App
# - TestFlight > Upload

# ۴. انتظار تایید (۲-۴ ساعت)
# - Binary validation
# - Review
# - Ready for TestFlight
```

**چک‌لیست:**
- [ ] IPA ساخت‌شده
- [ ] به App Store Connect آپلود شده
- [ ] Binary validation پاس
- [ ] منتظر TestFlight

---

## ✅ مرحله ۳: تست Production (روز ۲۴ صبح)

### ۳-الف: تست End-to-End

```bash
# ۱. دستگاه/شبیه‌ساز متصل
adb devices
# یا
xcrun instruments -s devices

# ۲. نصب APK/IPA
adb install build/app/outputs/flutter-apk/app-release.apk
# یا
xcrun simctl install booted build/ios/ipa/tahaatrko.ipa

# ۳. اجرا و تست
# - SplashScreen نمایش
# - PhoneEntryScreen API connect
# - OTP دریافت (بررسی دیتابیس)
# - Profile Setup
# - HomeScreen تراز صحیح
```

**نتیجه انتظار:**
```
✓ App شروع شود
✓ API requests کار کند
✓ OTP دریافت شود
✓ تراز شروع: ۱۰۰ سکه
✓ تمام فارسی صحیح نمایش
```

**چک‌لیست:**
- [ ] App نصب و اجرا شود
- [ ] API requests موفق
- [ ] تمام Localization صحیح
- [ ] تراز صحیح

---

### ۳-ب: تست Transaction & Commission

```bash
# ۱. ایجاد دو حساب Test
# Account A: علی احمدی (۱۰۰ سکه)
# Account B: فاطمه رضایی (۱۰۰ سکه)

# ۲. ایجاد تبادل ۱۰۰ سکه‌ای
# A → درخواست تبادل
# B → قبول کند
# A → آپلود اثبات
# B → تصدیق و رتبه‌بندی

# ۳. بررسی دیتابیس
psql -U prod_user -d tahaatrko_prod -c "
SELECT user_id, balance FROM users WHERE phone IN ('علی', 'فاطمه');
SELECT * FROM transactions ORDER BY created_at DESC LIMIT 3;
SELECT * FROM user_balances ORDER BY updated_at DESC LIMIT 1;
"

# ۴. نتیجه انتظار
# A: ۱۰۰ - ۱۰۰ = ۰
# B: ۱۰۰ + ۹۵ = ۱۹۵
# System (app-creator): ۰ + ۵ = ۵
```

**چک‌لیست:**
- [ ] دو حساب ایجاد شده
- [ ] تبادل موفق
- [ ] کمیسیون ۵% کسر شده
- [ ] تراز‌های صحیح
- [ ] Transaction records درست

---

### ۳-ج: تست RTL و فارسی

```bash
# ۱. اجرا بر روی دستگاه Production
# - متن تمام صفحات
# - توجه به جهت‌بندی
# - فونت‌های فارسی

# ۲. بررسی موارد
# - SplashScreen: نمایش صحیح
# - PhoneEntry: placeholder فارسی
# - OTP: نمایش فارسی
# - ProfileSetup: ورودی فارسی
# - HomeScreen: سلام نام فارسی
# - SkillsList: متن‌های فارسی
# - CreateSwap: برچسب‌های فارسی
# - SwapDetail: پیام‌های حالت فارسی
# - Rating: برچسب‌های احساس فارسی
# - SwapHistory: فیلتر‌های فارسی
```

**چک‌لیست:**
- [ ] تمام متن‌ها از راست
- [ ] فونت‌های فارسی صحیح
- [ ] بدون حروف شکسته
- [ ] جهت‌بندی RTL صحیح

---

### ۳-د: تست کارایی

```bash
# ۱. Memory Profiler
# Android: Profile > Memory
# iOS: Xcode > Debug > Memory Graph

# ۲. Performance Monitoring
# - Scrolling (60 fps)
# - App load time (< 2s)
# - API requests (< 1s)

# ۳. Battery Impact
# - 1 hour usage: battery %
# - بدون background drain

# ۴. Network
# - بدون unnecessary requests
# - بدون data waste
```

**نتایج انتظار:**
```
✓ Memory: < 150 MB
✓ FPS: 59-60
✓ Load time: < 2s
✓ API: < 1s
✓ Battery: normal drain
```

**چک‌لیست:**
- [ ] Memory optimal
- [ ] FPS صاف
- [ ] Load times acceptable
- [ ] Network efficient
- [ ] Battery normal

---

## 📊 مرحله ۴: Monitoring Setup (روز ۲۴ بعد‌ازظهر)

### ۴-الف: Backend Monitoring

```bash
# ۱. PM2 Setup
pm2 install pm2-auto-pull
pm2 install pm2-logrotate
pm2 save
pm2 startup

# ۲. Health Checks
pm2 web
# Dashboard: http://localhost:9615

# ۳. لاگ Rotation
pm2 logs tahaatrko-backend --lines 100

# ۴. Alert Setup (اختیاری)
pm2 notify
```

**چک‌لیست:**
- [ ] PM2 Monitoring فعال
- [ ] PM2 Web Dashboard
- [ ] Log rotation تنظیم
- [ ] Auto-restart فعال

---

### ۴-ب: Database Monitoring

```sql
-- ۱. بررسی Size
SELECT 
  pg_database.datname,
  pg_size_pretty(pg_database_size(pg_database.datname)) 
FROM pg_database
WHERE datname = 'tahaatrko_prod';

-- ۲. بررسی Connections
SELECT usename, application_name, state, state_change 
FROM pg_stat_activity;

-- ۳. بررسی Slow Queries
SELECT query, calls, total_time, mean_time 
FROM pg_stat_statements 
ORDER BY total_time DESC 
LIMIT 10;

-- ۴. Backup Check
ls -lh /backups/tahaatrko_prod_*.sql.gz | tail -5
```

**چک‌لیست:**
- [ ] Database size < 10GB
- [ ] Active connections < 50
- [ ] Slow queries موجود نیستند
- [ ] Backups روزانه اجرا می‌شود

---

### ۴-ج: API Monitoring

```bash
# ۱. Uptime Check (cron)
0 * * * * curl -f https://api.tahaatrko.ir/health || alert

# ۲. Response Time
curl -w "Response time: %{time_total}s\n" \
  -o /dev/null -s https://api.tahaatrko.ir/api/v1/skills

# ۳. Error Rate
# Check PM2 logs for errors
pm2 logs tahaatrko-backend | grep -i error

# ۴. Requests/sec
# Monitor via PM2 Web or logs
```

**چک‌لیست:**
- [ ] Uptime check فعال
- [ ] Response time < 1s
- [ ] Error rate < 0.1%
- [ ] Requests/sec normal

---

## 🔐 مرحله ۵: Security & Backup (روز ۲۵ صبح)

### ۵-الف: Security Checks

```bash
# ۱. HTTPS/SSL
openssl s_client -connect api.tahaatrko.ir:443

# ۲. CORS Headers
curl -v -H "Origin: https://tahaatrko.ir" \
  https://api.tahaatrko.ir/api/v1/skills

# ۳. Security Headers
curl -v https://api.tahaatrko.ir/health | grep -i "X-\|Strict\|Content"

# ۴. Database Backup
pg_dump -U prod_user tahaatrko_prod | gzip > /backups/tahaatrko_prod_$(date +%Y%m%d).sql.gz

# ۵. File Permissions
ls -la /opt/apps/tahaatrko-backend/.env.production
# انتظار: -rw------- (۶۰۰)
```

**چک‌لیست:**
- [ ] SSL certificate معتبر
- [ ] CORS تنظیم‌شده
- [ ] Security headers موجود
- [ ] Backup اولیه
- [ ] File permissions secure

---

### ۵-ب: Documentation & Runbooks

```bash
# ۱. بررسی Documentation
ls -la /opt/apps/tahaatrko-backend/docs/
# - DEPLOYMENT.md
# - TROUBLESHOOTING.md
# - RECOVERY.md

# ۲. بررسی Runbooks
# - How to restart server
# - How to rollback
# - How to handle outages
# - How to scale

# ۳. Incident Response
# - پی‌ام برای alerts
# - Contact list
# - Escalation path
```

**چک‌لیست:**
- [ ] Documentation تکمیل
- [ ] Runbooks موجود
- [ ] Team آموزش‌دیده
- [ ] Contact list بروز

---

## 🎯 مرحله ۶: Go-Live (روز ۲۵ بعد‌ازظهر)

### ۶-الف: Pre-Launch Checklist

```bash
# ۱. Final Backend Check
pm2 status tahaatrko-backend
curl https://api.tahaatrko.ir/health

# ۲. Final Mobile Check
# - App on Play Store
# - App on App Store
# - Download & Install test

# ۳. Final Database Check
psql -U prod_user -d tahaatrko_prod -c \
  "SELECT COUNT(*) as users FROM users; 
   SELECT COUNT(*) as skills FROM skills; 
   SELECT COUNT(*) as swaps FROM swaps;"

# ۴. Final Documentation
# - README updated
# - API Docs updated
# - User guide ready

# ۵. Test Users Ready
# 5+ test users created with balance
# Ready for user onboarding
```

**چک‌لیست:**
- [ ] Backend healthy
- [ ] Mobile app available
- [ ] Database ready
- [ ] Documentation complete
- [ ] Test users ready

---

### ۶-ب: Announcement & Launch

```markdown
# 🎉 تهاترکو MVP Go-Live

**تاریخ**: روز ۲۵
**زمان**: ۳:۰۰ PM UTC+۳:۳۰
**وضعیت**: ✅ Live

## لینک‌ها
- 🌐 Website: https://tahaatrko.ir
- 📱 Google Play: https://play.google.com/store/apps/details?id=ir.tahaatrko
- 🍎 App Store: https://apps.apple.com/ir/app/tahaatrko

## داکومنت‌های مهم
- [Backend API Docs](https://api.tahaatrko.ir/docs)
- [User Guide (Persian)](https://tahaatrko.ir/guide)
- [FAQ](https://tahaatrko.ir/faq)

## Support
- 📧 support@tahaatrko.ir
- 💬 Telegram: @tahaatrko_support
```

**چک‌لیست:**
- [ ] Announcement آماده
- [ ] لینک‌ها کار کند
- [ ] Media ready
- [ ] Team notified

---

## 📊 خلاصه Deploy

| مورد | روز | ساعت | وضعیت |
|------|-----|------|-------|
| **Backend Deploy** | ۲۳ | صبح | 🔵 |
| **Mobile Deploy** | ۲۳ | بعد‌ازظهر | 🔵 |
| **E2E Testing** | ۲۴ | صبح | 🔵 |
| **Monitoring Setup** | ۲۴ | بعد‌ازظهر | 🔵 |
| **Security & Backup** | ۲۵ | صبح | 🔵 |
| **Go-Live** | ۲۵ | بعد‌ازظهر | 🔵 |

---

## 🚨 Rollback Plan

**اگر مشکلی پیش آمد:**

```bash
# ۱. بررسی لاگ
pm2 logs tahaatrko-backend --lines 100

# ۲. بازگشت به نسخه قبلی
cd /opt/apps/tahaatrko-backend
git checkout previous-commit
npm ci
pm2 restart tahaatrko-backend

# ۳. بررسی دیتابیس
npm run migrate:down

# ۴. اطلاع رسانی
# - Team notified
# - Users informed (در صورت‌لزوم)
```

---

## ✅ Deployment Complete

**نتیجه انتظار روز ۲۵ شب:**
```
✓ Backend operational (production)
✓ Mobile app live (Play Store & App Store)
✓ Database synchronized
✓ Monitoring active
✓ Security baseline passed
✓ All 14 screens verified
✓ 280+ Persian strings verified
✓ 5% commission system operational
✓ Ready for users
```

---

**بروز‌رسانی آخر**: روز ۲۳ شروع deployment
**نتیجه انتظار**: روز ۲۵ شب ✅ MVP LIVE
