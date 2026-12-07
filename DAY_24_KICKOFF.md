# روز ۲۴ - شروع راه‌اندازی محیط 🚀

**تاریخ**: ۸ دسامبر ۲۰۲۴ | **هدف**: آماده‌سازی پایگاه‌داده و تولید

---

## ⚡ دستورات فوری (کپی-چسب)

### مرحله ۱: بررسی وضعیت موجود
```bash
cd /mnt/data/tahaatrko/backend
npm --version
node --version
pnpm --version
```

### مرحله ۲: اجرای سرور شبیه‌سازی (تأیید از روز ۲۳)
```bash
npm run build
npm run start:mock
# در پنجره دیگر:
curl http://localhost:3000/health
```

### مرحله ۳: پیش‌نیازهای PostgreSQL
```bash
# گزینه ۱: Docker (سریع‌تر)
docker run --name tahaatrko-db \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=tahaatrko \
  -p 5432:5432 \
  -d postgres:15

# گزینه ۲: نصب بومی
# برای Ubuntu/Debian:
sudo apt-get update
sudo apt-get install postgresql postgresql-contrib postgis

# برای macOS:
brew install postgresql@15 postgis
```

### مرحله ۴: تنظیم پایگاه‌داده
```bash
# ایجاد کاربر و پایگاه‌داده
psql -U postgres -c "CREATE DATABASE tahaatrko;"
psql -U postgres -d tahaatrko -c "CREATE EXTENSION postgis;"

# مهاجرت‌های پایگاه‌داده
npm run migrate:up

# بذر داده‌های اولیه
npm run seed
```

### مرحله ۵: اجرای سرور تولید
```bash
npm run build
npm run start
# باید در پورت ۳۰۰۰ گوش کند
```

---

## 📋 لیست بررسی روز ۲۴

- [ ] Node.js v24+ نصب است
- [ ] npm v11+ نصب است
- [ ] pnpm نصب است
- [ ] `npm run build` بدون خطا
- [ ] `npm run start:mock` فعال می‌شود
- [ ] PostgreSQL نصب/راه‌اندازی‌شده
- [ ] PostGIS فعال‌شده
- [ ] مهاجرت‌های پایگاه‌داده اجرا شد
- [ ] سرور تولید در پورت ۳۰۰۰ گوش می‌کند
- [ ] تست‌های پایه‌ای موفق است

---

## 🔍 تست‌های سریع

### ۱. بررسی سلامتی
```bash
curl http://localhost:3000/health
```
**نتیجه مورد انتظار**: `{"success": true, "status": "running"}`

### ۲. ثبت‌نام
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"phone": "09120000000", "name": "تست"}'
```

### ۳. تأیید OTP
```bash
curl -X POST http://localhost:3000/api/auth/phone/verify \
  -H "Content-Type: application/json" \
  -d '{"phone": "09120000000", "otp": "000000"}'
```

### ۴. دریافت مهارت‌ها
```bash
curl http://localhost:3000/api/skills
```

---

## 🚨 مشکلات رایج و حل‌ها

| مشکل | حل |
|------|-----|
| **npm install تایم‌اوت** | `npm config set registry https://registry.npmjs.org/` و دوباره سعی کنید |
| **PostgreSQL رد شد** | بررسی کنید که service در حال اجرا است: `sudo service postgresql status` |
| **پورت ۳۰۰۰ درحال استفاده** | `lsof -i :3000` و روند را بکشید |
| **PostGIS نصب نشده** | `psql -U postgres -d tahaatrko -c "CREATE EXTENSION postgis;"` |
| **خطاهای وابستگی** | `rm -rf node_modules package-lock.json && npm install` |

---

## 📊 نقاط کنترلی روز ۲۴

### صبح
- ✅ PostgreSQL نصب و در حال اجرا
- ✅ مهاجرت‌های پایگاه‌داده تکمیل
- ✅ سرور شبیه‌سازی تأیید‌شده

### بعدازظهر
- ✅ سرور تولید اجرا می‌شود
- ✅ تمام ۴۵+ نقطه‌پایانی تست‌شده
- ✅ کارایی اولیه اندازه‌گیری‌شده

### عصر
- ✅ تست‌های امنیتی (CORS، rate limiting)
- ✅ تست‌های جریان کاربر (ثبت → ورود → ایجاد swap)
- ✅ بررسی آمادگی روز ۲۵

---

## 🎯 موارد نهایی برای روز ۲۵

اگر روز ۲۴ کامل شود:
- ✅ سرور تولید در حال اجرا
- ✅ پایگاه‌داده متصل و پر
- ✅ تمام نقاط‌پایانی تأیید‌شده
- ✅ جاهزی برای راه‌اندازی زندگی

**روز ۲۵: PM2 + نظارت + 🚀 راه‌اندازی**

---

## 📞 سوالات/مشکلات

بررسی کنید:
1. `DAY_23_DEPLOYMENT_STATUS.md` - تفاصیل فنی
2. `DEVELOPER_QUICK_START.md` - راهنمای کامل
3. `DAY_23_VERIFICATION_CHECKLIST.md` - معیارهای موفقیت

---

**الان شروع کنید!** 🚀

```bash
cd /mnt/data/tahaatrko/backend
npm --version
npm run build
npm run start:mock
```

**موفق باشید!** 💪
