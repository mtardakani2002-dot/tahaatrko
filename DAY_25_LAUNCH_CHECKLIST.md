# روز ۲۵ - چک‌لیست راه‌اندازی زندگی 🚀

**هدف**: راه‌اندازی تاهاترکو در تولید  
**وقت**: ۸ دسامبر ۲۰۲۴ (روز راه‌اندازی زندگی)  
**وضعیت**: آماده ✅

---

## ✅ قبل از شروع (۲ ساعت قبل)

### فاز ۱: تأیید نهایی (۳۰ دقیقه)
- [ ] **تست Mock Server**
  ```bash
  cd /mnt/data/tahaatrko/backend
  ./test-mock-server.sh
  ```
  نتیجه مورد انتظار: ✓ تمام ۵ تست موفق

- [ ] **تست موبایل**
  ```bash
  cd /mnt/data/tahaatrko/mobile
  flutter run
  ```
  تأیید: تمام ۱۴ صفحه متصل شود

- [ ] **فایل‌های متا چک شوند**
  - `README.md` روز ۲۵ به‌روز شده
  - `DEPLOYMENT.md` تکمیل
  - Database credentials محفوظ

---

## 🔧 راه‌اندازی سرور (۱ ساعت)

### فاز ۲: تهیه محیط

#### گزینه الف: Mock Server (فوری)
```bash
cd /mnt/data/tahaatrko/backend

# ۱. ساخت
npm run build

# ۲. شروع
npm run start:mock

# خروجی:
# [✓] Mock Backend Server running on port 3000
```

#### گزینه ب: PostgreSQL + Production (اگر دسترسی دارید)
```bash
# ۱. تهیه PostgreSQL
DATABASE_URL="postgresql://user:pass@host/tahaatrko"

# ۲. مهاجرت‌ها
npm run migrate:up

# ۳. بذر‌کاری
npm run seed

# ۴. ساخت
npm run build

# ۵. شروع
npm run start
```

---

## 📊 مراحل راه‌اندازی زندگی

### ۸:۰۰ AM - آماده‌سازی نهایی

**چک‌لیست تیم:**
- [ ] تمام تیم‌ها به‌حالت آماده
- [ ] سیستم‌های مراقبت فعال
- [ ] سرور کنسول باز
- [ ] کنال Slack/Telegram آماده

**تست‌های سریع:**
- [ ] `curl http://localhost:3000/health` → 200 OK
- [ ] موبایل login تست → موفق
- [ ] swap ایجاد کنید → موفق
- [ ] rating اضافه کنید → موفق

---

### ۸:۳۰ AM - شروع سرور

```bash
# Terminal 1: سرور اصلی
cd /mnt/data/tahaatrko/backend
npm run start:mock  # یا npm run start (با PostgreSQL)

# Terminal 2: مراقبت
npm run monitor

# Terminal 3: لاگ‌ها
tail -f logs/combined.log
```

---

### ۹:۰۰ AM - فعال‌سازی موبایل

```bash
# به کاربران بگویید:
# "برنامه اکنون فعال است!"

cd /mnt/data/tahaatrko/mobile
flutter run  # یا APK/IPA در تلفن
```

---

### ۹:۳۰ AM - نظارت اولیه (۱ ساعت)

**هر ۵ دقیقه:**
- [ ] سرور پاسخ می‌دهد
- [ ] کاربران متصل می‌شوند
- [ ] سواپ‌ها ایجاد می‌شوند

**هر ۱۵ دقیقه:**
- [ ] لاگ‌های خطا بررسی شوند
- [ ] کارکردهای اساسی تست شوند

**اگر مشکل دیدید:**
```bash
# بازگشت (Rollback)
npm run stop
npm run start:mock  # بازگردید به نسخه قبل
```

---

## 📱 جریان‌های تست

### ۱. User Onboarding
```
تلفن → OTP → پروفایل → مهارت‌ها → Home ✓
```

### ۲. Skill Browsing
```
Home → Skills List → Skill Detail → Provider Profile ✓
```

### ۳. Create Swap
```
Browse → Swap Request → Confirm → History ✓
```

### ۴. Rating
```
Swap Complete → Rate Provider → Confirm ✓
```

---

## 🚨 مشکل‌های احتمالی

### مشکل: "Port 3000 already in use"
```bash
# حل:
lsof -i :3000
kill -9 <PID>
npm run start:mock
```

### مشکل: "Cannot connect to database"
```bash
# حل:
# اگر Mock: بدون مشکل
# اگر PostgreSQL: تأیید DATABASE_URL
echo $DATABASE_URL
```

### مشکل: "Mobile cannot connect"
```bash
# حل:
# تغییر BASE_URL در mobile/lib/services/api_client.dart
# "http://localhost:3000" → "http://<IP>:3000"
flutter run
```

### مشکل: "High error rate in logs"
```bash
# حل:
tail -f logs/error.log
# بررسی پیام‌ها
# اگر بحرانی: Rollback
```

---

## ✨ نشانگرهای موفقیت

**اول ۳۰ دقیقه:**
- [ ] ۱۰+ کاربر متصل
- [ ] ۰ لاگ خطا حاد
- [ ] موبایل پاسخ می‌دهد

**اول ۱ ساعت:**
- [ ] ۲۵+ کاربر فعال
- [ ] ۳+ سواپ ایجادشده
- [ ] uptime = 100%

**اول ۴ ساعت:**
- [ ] ۵۰+ کاربر
- [ ] ۱۰+ سواپ
- [ ] ۴+ امتیاز‌ها

---

## 🎯 نقطه‌های تصمیم

| زمان | سؤال | عمل |
|------|------|------|
| ۸:۰۰ | آماده‌ایم؟ | شروع / تأخیر |
| ۸:۳۰ | سرور سالم؟ | ادامه / Rollback |
| ۹:۳۰ | کاربران خوش‌حال؟ | ادامه / بهبود |
| ۱۰:۳۰ | مشکلات حاد؟ | Rollback / ادامه |

---

## 📞 تیم‌های پاسخگویی

| نقش | نام | تلفن | مسئولیت |
|------|------|------|---------|
| **Backend Lead** | - | - | سرور، لاگ‌ها |
| **Mobile Lead** | - | - | برنامه، UI |
| **DevOps** | - | - | مراقبت، Monitoring |
| **Support** | - | - | کاربران، سؤالات |

---

## 📊 Monitoring Dashboard

```bash
# داخل Terminal:
npm run monitor
```

بررسی:
- **CPU Usage**: < 50%
- **Memory**: < 300MB
- **Response Time**: < 500ms
- **Error Rate**: < 1%
- **Uptime**: 100%

---

## 🏁 نهایی کردن

### ۱۲:۰۰ PM - بررسی نهایی

```bash
# تمام متریک‌ها سبز
# تمام کاربران خوش‌حال
# هیچ Rollback نلازم

✅ راه‌اندازی موفق
```

### ۱۲:۳۰ PM - اعلام رسمی

```
🎉 تاهاترکو در حال زندگی است!

تعداد کاربران: 50+
سواپ‌های فعال: 10+
امتیاز: 4.5/5
Uptime: 100%

شکریه از همه! 🙏
```

---

## 📝 یادداشت‌های روز بعد

- [ ] لاگ‌های خطا بررسی شوند
- [ ] feedback کاربران جمع‌آوری شود
- [ ] metrics تحلیل شوند
- [ ] بهبود‌های اولویت بندی شوند

---

**وضعیت**: ✅ **تمام چیز آماده است**

روز ۲۵ می‌رود! 🚀

