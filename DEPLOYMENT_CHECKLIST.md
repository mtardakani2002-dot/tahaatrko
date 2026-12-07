# Deployment Checklist - روز ۲۳-۲۵

**مهدی**: تمام مراحل deployment MVP را تأیید کنید
**توسط**: روز ۲۵ شب
**وضعیت**: ✅ آماده

---

## ✅ Pre-Deployment (روز ۲۳ صبح)

### Backend Preparation
- [ ] `.env.production` ایجاد شد
- [ ] تمام متغیرهای محیط صحیح
- [ ] `npm run build` بدون خطا
- [ ] `npm run test` تمام تست‌ها پاس
- [ ] `npm audit` خالی یا fixable
- [ ] Database migrations تست شده
- [ ] `app-creator` user موجود
- [ ] PM2 configuration تیار

### Mobile Preparation
- [ ] `API_URL` → production
- [ ] `BUILD_NUMBER` و `BUILD_VERSION` بروز
- [ ] `flutter build apk --release` موفق
- [ ] APK اندازه < ۱۲۰ MB
- [ ] `flutter build ipa --release` موفق
- [ ] Signing certificate موجود
- [ ] Localization کامل (280+ strings)
- [ ] RTL rendering تأیید شده

### Documentation
- [ ] `DAY_23-25_DEPLOYMENT.md` خوانده شده
- [ ] `DAY_26-35_POSTLAUNCH.md` آماده
- [ ] API documentation بروز
- [ ] User guide تهیه شده
- [ ] Runbooks موجود

---

## 🚀 Backend Deployment (روز ۲۳ صبح)

### Server Setup
- [ ] SSH به production server
- [ ] Repository کلون شده
- [ ] Git branch = `main`
- [ ] `.env.production` تنظیم شد
- [ ] `npm ci --only=production` اجرا شد
- [ ] PM2 configured و started

### Database Setup
- [ ] PostgreSQL نسخه ۱۵+
- [ ] `tahaatrko_prod` database ایجاد شد
- [ ] Migrations اجرا شد:
  - [ ] Users table
  - [ ] Skills table
  - [ ] Swaps table
  - [ ] Transactions table
  - [ ] Ratings table
  - [ ] تمام ۲۲ table
- [ ] PostGIS extension فعال
- [ ] `app-creator` user ایجاد شد

### Verification
```bash
# Health check
curl -v https://api.tahaatrko.ir/health
# Expected: {"status":"ok"}

# Database check
psql -c "SELECT COUNT(*) FROM users WHERE phone='app-creator'"
# Expected: 1

# PM2 status
pm2 status
# Expected: online
```

**نتیجه:** 
- [ ] Backend ✅ Online
- [ ] Database ✅ Ready
- [ ] PM2 ✅ Running

---

## 📱 Mobile Deployment (روز ۲۳ بعد‌ازظهر)

### Google Play Store
- [ ] APK signed با keystore
- [ ] Upload به Play Console
- [ ] تایید: 
  - [ ] Minimum SDK 21+
  - [ ] Target SDK 34+
  - [ ] Locales: fa-IR, en-US
  - [ ] Permissions: Camera, Gallery, Location
- [ ] Release notes (Persian) نوشته شده
- [ ] Screenshots uploaded
- [ ] Privacy policy linked
- [ ] Status: "In Review" یا "Published"

### Apple App Store
- [ ] IPA signed با certificate
- [ ] Upload به App Store Connect
- [ ] Binary validation passed
- [ ] تایید:
  - [ ] Privacy manifest
  - [ ] App Tracking Transparency
  - [ ] Screenshots (۲+)
  - [ ] Release notes (Persian)
- [ ] Status: "In Review" یا "Available"

**نتیجه:**
- [ ] Android ✅ Submitted/Live
- [ ] iOS ✅ Submitted/Live

---

## 🧪 Integration Testing (روز ۲۴ صبح)

### API Testing
```bash
# ۱. Auth Flow
curl -X POST https://api.tahaatrko.ir/api/v1/auth/phone \
  -H "Content-Type: application/json" \
  -d '{"phone":"09121234567"}'
# Expected: {"message":"OTP sent", "requestId":"..."}

# ۲. OTP Verification
curl -X POST https://api.tahaatrko.ir/api/v1/auth/otp/verify \
  -H "Content-Type: application/json" \
  -d '{"phone":"09121234567","otp":"000000","requestId":"..."}'
# Expected: {"token":"...","user":{...}}

# ۳. Skills List
curl https://api.tahaatrko.ir/api/v1/skills?limit=5
# Expected: {"data":[...], "total":X}

# ۴. User Profile
curl https://api.tahaatrko.ir/api/v1/users/me \
  -H "Authorization: Bearer TOKEN"
# Expected: {"id":"...","phone":"...","balance":100}
```

**Checklist:**
- [ ] Auth returns token
- [ ] Skills endpoint responsive
- [ ] User data correct
- [ ] No 500 errors

### Mobile Testing
```bash
# ۱. Install from Play Store / TestFlight
adb install build/app/outputs/flutter-apk/app-release.apk
# یا
xcrun simctl install booted build/ios/ipa/tahaatrko.ipa

# ۲. SplashScreen test
# Expected: تهاترکو logo نمایش + ۱-۲ ثانیه

# ۳. PhoneEntryScreen test
# Expected: 
#   - صفحه‌کلید اعداد
#   - شماره format: 09XX
#   - دکمه "ارسال OTP"

# ۴. OtpVerificationScreen test
# Expected:
#   - ۶ input field
#   - Auto-focus
#   - OTP از API دریافت

# ۵. ProfileSetupScreen test
# Expected:
#   - نام input
#   - عکس upload
#   - شهر/محله selection
#   - تایید

# ۶. HomeScreen test
# Expected:
#   - سلام [نام]
#   - تراز: ۱۰۰ سکه
#   - Browse button
#   - My Swaps button
```

**Checklist:**
- [ ] All screens load
- [ ] No crashes
- [ ] API calls succeed
- [ ] Database updates
- [ ] Localization correct

### Economy Testing
```sql
-- ۱. Check initial balance
SELECT id, phone, balance FROM users 
WHERE phone IN ('test1','test2');
-- Expected: both have 100

-- ۲. Create test swap (۱۰۰ coins)
-- Via app: 
--   User 1 → Creates swap (۱۰۰ coins)
--   User 2 → Accepts
--   User 1 → Uploads proof
--   User 2 → Confirms + Rates

-- ۳. Verify balances
SELECT id, phone, balance FROM users 
WHERE phone IN ('test1','test2','app-creator');
-- Expected:
--   User 1: 100 - 100 = 0
--   User 2: 100 + 95 = 195
--   app-creator: 0 + 5 = 5

-- ۴. Check transaction log
SELECT * FROM transactions 
WHERE swap_id = 'TEST_SWAP_ID'
ORDER BY created_at DESC;
-- Expected: proper audit trail
```

**Checklist:**
- [ ] Initial balances ۱۰۰
- [ ] Swap creates properly
- [ ] Commission ۵% calculated
- [ ] Balances updated correctly
- [ ] Transaction log complete

---

## 🌍 RTL/Farsi Testing (روز ۲۴ صبح)

### Text Rendering
- [ ] تمام متن‌ها از راست
- [ ] فونت Yekan/Vazir
- [ ] بدون حروف شکسته
- [ ] تلفظ درست (ی/ي, ك/ک)

### Screens
- [ ] SplashScreen: "تهاترکو" صحیح
- [ ] PhoneEntryScreen: placeholder "۰۹۱..."
- [ ] OtpVerificationScreen: "کد تأیید"
- [ ] ProfileSetupScreen: "نام", "شهر", "محله"
- [ ] HomeScreen: "سلام [نام]", "موجودی: ۱۰۰ سکه"
- [ ] SkillsList: تمام عناوین فارسی
- [ ] CreateSwap: "ایجاد تبادل", "فراهم‌کننده"
- [ ] SwapDetail: state labels فارسی
- [ ] Rating: "احساس", "نظر"
- [ ] SwapHistory: "جستجو", "فیلتر"

**Checklist:**
- [ ] All text RTL
- [ ] Fonts correct
- [ ] No corruption
- [ ] Numbers in Persian (۰-۹)

---

## ⚡ Performance Testing (روز ۲۴ بعد‌ازظهر)

### Mobile Performance
```bash
# Memory
# Android Studio > Profiler > Memory
# Target: < 150 MB startup, < 200 MB max

# FPS
# Android Studio > Profiler > Frames
# Target: 59-60 fps on scrolling

# Load Time
# Time from app tap to HomeScreen
# Target: < 2 seconds

# Battery
# 1 hour usage, monitor drain
# Target: normal rate (similar to other apps)

# Network
# Monitor traffic
# Target: minimal idle, efficient on-demand
```

**Checklist:**
- [ ] Memory optimal
- [ ] FPS smooth (59-60)
- [ ] Load < 2s
- [ ] Battery normal
- [ ] Network efficient

### Backend Performance
```bash
# Response Time
time curl https://api.tahaatrko.ir/api/v1/skills

# Connections
psql -c "SELECT COUNT(*) FROM pg_stat_activity"
# Expected: < 50

# Database Queries
# Check slow query log
# Expected: < 5 slow queries

# Uptime
uptime
# Expected: continuous running
```

**Checklist:**
- [ ] API response < 1s
- [ ] DB connections healthy
- [ ] No slow queries
- [ ] Server uptime good

---

## 🔐 Security Verification (روز ۲۴ بعد‌ازظهر)

### HTTPS/TLS
- [ ] SSL certificate valid
- [ ] No self-signed warnings
- [ ] All traffic encrypted

### Headers
```bash
curl -v https://api.tahaatrko.ir/health
# Check for:
# - Strict-Transport-Security
# - X-Content-Type-Options
# - X-Frame-Options
# - Content-Security-Policy
```

**Checklist:**
- [ ] SSL valid
- [ ] Security headers present
- [ ] No warnings

### Database
- [ ] `.env.production` with strong secret
- [ ] Database password strong
- [ ] File permissions: 600 for .env
- [ ] No secrets in logs

### Auth
- [ ] JWT secret strong (32+ chars)
- [ ] Token expiry: 24 hours
- [ ] Logout clears local storage
- [ ] No plaintext passwords

**Checklist:**
- [ ] All secrets secure
- [ ] No data leaks
- [ ] Auth working properly

---

## 📊 Monitoring Setup (روز ۲۴ بعد‌ازظهر)

### PM2 Monitoring
- [ ] PM2 web dashboard: `pm2 web`
- [ ] PM2 auto-restart: `pm2 startup`
- [ ] Log rotation: `pm2 install pm2-logrotate`
- [ ] Status: `pm2 status` shows online

### Database Monitoring
- [ ] Backup script scheduled (daily)
- [ ] Backup location: `/backups/`
- [ ] Backup size: reasonable
- [ ] Restore test: manual verification

### Logging
- [ ] PM2 logs accessible
- [ ] Error logging working
- [ ] No sensitive data in logs

**Checklist:**
- [ ] PM2 dashboard working
- [ ] Auto-restart enabled
- [ ] Log rotation active
- [ ] Backups scheduled

---

## 📝 Documentation (روز ۲۵ صبح)

### API Documentation
- [ ] All 45+ endpoints documented
- [ ] Request/response examples
- [ ] Error codes explained
- [ ] Rate limits specified

### Deployment Guide
- [ ] How to restart server
- [ ] How to rollback
- [ ] How to handle outages
- [ ] Contact info included

### User Guide
- [ ] Getting started (Persian)
- [ ] How to create swap
- [ ] How to rate
- [ ] FAQ section

**Checklist:**
- [ ] API docs complete
- [ ] Deployment runbooks ready
- [ ] User guide published
- [ ] FAQ up-to-date

---

## 🎯 Final Go-Live (روز ۲۵ بعد‌ازظهر)

### Pre-Launch (2 hours before)
- [ ] Backend health check: `curl https://api.tahaatrko.ir/health`
- [ ] Database check: active connections < 50
- [ ] Mobile apps available on stores
- [ ] All 14 screens verified working
- [ ] 280+ Persian strings verified
- [ ] 5% commission system verified
- [ ] All team members notified
- [ ] Support team briefed

### Launch (3:00 PM UTC+3:30)
- [ ] Announcement sent
- [ ] Social media posts live
- [ ] Website updated
- [ ] Email sent to beta users
- [ ] Support channel active

### Post-Launch (monitoring)
- [ ] Error logs watched (first 30 min)
- [ ] User feedback monitored
- [ ] Performance metrics tracked
- [ ] On-call team ready
- [ ] Rollback plan on standby

**Checklist:**
- [ ] All systems green
- [ ] Team ready
- [ ] Support active
- [ ] 🚀 GO-LIVE

---

## 📊 Metrics Dashboard

### Expected Day 25-26
```
Users:
  ├─ Total registered: 5-10
  ├─ Active today: 3-5
  └─ Sign-ups: live feed

Transactions:
  ├─ Swaps started: 1-2
  ├─ Swaps completed: 0-1
  └─ Total volume: 0-200 coins

Performance:
  ├─ API response: < 500ms
  ├─ Uptime: 100% (first day)
  └─ Error rate: 0%

Economy:
  ├─ Platform commission: 0-10 coins
  ├─ System balance: 0-10 coins
  └─ User avg balance: 95+ coins
```

**Checklist:**
- [ ] Dashboard accessible
- [ ] Real-time updates working
- [ ] Metrics accurate

---

## 🔄 Rollback Plan

**If critical issue within 1 hour:**

```bash
# ۱. Stop application
pm2 stop tahaatrko-backend

# ۲. Revert to previous version
cd /opt/apps/tahaatrko-backend
git log --oneline | head -5
git reset --hard PREVIOUS_COMMIT

# ۳. Restart
npm ci
pm2 restart tahaatrko-backend

# ۴. Verify
curl https://api.tahaatrko.ir/health

# ۵. Notify team
# Announcement: MVP temporarily down for maintenance
```

---

## ✅ Deployment Sign-Off

### Backend Lead
- Reviewed: [ ] Yes [ ] No
- Approved: [ ] Yes [ ] No
- Date: _______________
- Signature: _______________

### Mobile Lead
- Reviewed: [ ] Yes [ ] No
- Approved: [ ] Yes [ ] No
- Date: _______________
- Signature: _______________

### Project Manager
- Reviewed: [ ] Yes [ ] No
- Approved: [ ] Yes [ ] No
- Date: _______________
- Signature: _______________

---

## 📞 On-Call Contact

**During Deployment (Day 23-25):**
```
Backend Issues:  [Phone/Email]
Mobile Issues:   [Phone/Email]
Database Issues: [Phone/Email]
General Issues:  [Phone/Email]
```

**Post-Launch (Day 26+):**
```
On-Call Rotation:
  Week 1: [Developer A]
  Week 2: [Developer B]
  Week 3: [Developer C]
  Week 4+: Rotating
```

---

## 🎉 Expected Outcome

**Day 25 Evening:**
```
✅ Backend: Production (online)
✅ Mobile: Live on stores
✅ Database: Operational
✅ Monitoring: Active
✅ Support: Ready
✅ Users: Signing up
✅ Swaps: First transactions happening

🚀 MVP LIVE - تهاترکو Ready!
```

---

**Updated**: Day 22
**Status**: ✅ Ready for Deployment
**Next**: Day 23 Deployment Begins
