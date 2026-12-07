# روز ۲۱: وضعیت بررسی اولیه

**زمان**: ۸:۰۰ AM - روز ۲۱
**وضعیت**: شروع آزمایش E2E

---

## ✅ وضعیت سیستم

### بک‌اند
- [x] Dependencies نصب شده (`node_modules` موجود)
- [x] Package.json تنظیم شده
- [ ] Environment variables تنظیم شده (.env)
- [ ] PostgreSQL اجرا می‌شود
- [ ] Migrations آماده هستند
- [ ] Seed data آماده است
- [ ] سرور راه‌اندازی شده (`npm run dev`)

### موبایل
- [ ] Flutter SDK نصب شده
- [ ] Dependencies جمع‌آوری شده (`flutter pub get`)
- [ ] دستگاه/شبیه‌ساز متصل است
- [ ] API_URL صحیح است
- [ ] Localization بارگذاری شده

---

## 🔍 بررسی فیلم‌های اصلی

### بک‌اند - Screens Entry Points
```
✓ src/app.ts → Express app
✓ src/server.ts → Server entry
✓ src/config/database.ts → PostgreSQL connection
✓ src/database/migrate.ts → Migrations
✓ src/database/seed.ts → Seed data
```

### موبایل - Screen Files
```
✓ lib/screens/splash_screen.dart (۱/۱۴)
✓ lib/screens/auth/phone_entry_screen.dart (۲/۱۴)
✓ lib/screens/auth/otp_verification_screen.dart (۳/۱۴)
✓ lib/screens/auth/national_id_verification_screen.dart (۴/۱۴)
✓ lib/screens/auth/profile_setup_screen.dart (۵/۱۴)
✓ lib/screens/home_screen.dart (۶/۱۴)
✓ lib/screens/skills_list_screen.dart (۷/۱۴)
✓ lib/screens/skill_detail_screen.dart (۸/۱۴)
✓ lib/screens/provider_profile_screen.dart (۹/۱۴)
✓ lib/screens/swaps/create_swap_screen.dart (۱۰/۱۴)
✓ lib/screens/swaps/swap_detail_screen.dart (۱۱/۱۴)
✓ lib/screens/swaps/rating_screen.dart (۱۲/۱۴)
✓ lib/screens/swaps/swap_history_screen.dart (۱۳/۱۴)
? lib/screens/chat_screen.dart (۱۴/۱۴) - Phase 5
```

---

## 📋 چک‌لیست آماده‌سازی پیش‌تر از تایید

### مرحله ۱: تنظیم بک‌اند

```bash
# ۱. ایجاد .env
cd /mnt/data/tahaatrko/backend
cp .env.example .env
# تایید مقادیر:
# - DATABASE_URL=postgres://user:pass@localhost:5432/tahaatrko_dev
# - PORT=3000
# - NODE_ENV=development

# ۲. بررسی دیتابیس
npm run migrate:status

# ۳. اجرای migrations
npm run migrate:up

# ۴. Seed کردن داده‌ها
npm run seed

# ۵. شروع سرور
npm run dev
# انتظار: "Server running on port 3000"
```

**چک‌لیست:**
- [ ] .env موجود و صحیح
- [ ] PostgreSQL پاسخ می‌دهد
- [ ] Migrations موفق
- [ ] Seed داده‌ها بارگذاری شد
- [ ] سرور پاسخ می‌دهد (port 3000)

---

### مرحله ۲: تنظیم موبایل

```bash
# ۱. جمع‌آوری dependencies
cd /mnt/data/tahaatrko/mobile
flutter pub get

# ۲. بررسی دستگاه‌ها
flutter devices

# ۳. بررسی فایل‌های مهم
grep "API_URL\|BASE_URL" lib/services/api_client.dart
# انتظار: "BASE_URL = http://localhost:3000"

# ۴. ساخت و اجرا
flutter run -v
# انتظار: "Connected to emulator-5554"
```

**چک‌لیست:**
- [ ] `flutter pub get` موفق
- [ ] دستگاه/شبیه‌ساز متصل
- [ ] API_URL صحیح (localhost:3000)
- [ ] App اجرا شود (Splash Screen نمایش صحیح)

---

## 🧪 تست سریع اولیه (۳۰ دقیقه)

### تست ۱: SplashScreen → PhoneEntryScreen
**مراحل:**
1. App شروع شود
2. SplashScreen نمایش صحیح (۲-۳ ثانیه)
3. بدون توکن → PhoneEntryScreen تلقائی

**نتیجه انتظار:**
- [ ] لوگو و اسپینر نمایش صحیح
- [ ] PhoneEntryScreen نمایش صحیح
- [ ] فیلد شماره فوکوس شده

**زمان:** ۵ دقیقه

---

### تست ۲: PhoneEntryScreen API Integration
**مراحل:**
1. شماره معتبر: `09121234567`
2. دکمه "ادامه" فشار
3. OTP ارسال

**نتیجه انتظار:**
- [ ] شماره معتبر → دکمه فعال
- [ ] API request موفق
- [ ] OtpVerificationScreen نمایش صحیح

**زمان:** ۵ دقیقه

---

### تست ۳: OtpVerificationScreen
**مراحل:**
1. OTP ۶ رقمی وارد شود: `000000`
2. دکمه "تایید" فشار

**نتیجه انتظار:**
- [ ] شمارش معکوس شروع شود
- [ ] OTP معتبر → NationalIdVerificationScreen
- [ ] API request موفق

**زمان:** ۵ دقیقه

---

### تست ۴: NationalIdVerificationScreen
**مراحل:**
1. تصویر جلو شناسنامه/کارت
2. تصویر پشت
3. کد ملی: `۱۲۳۴۵۶۷۸۹۰`
4. دکمه "بعدی" فشار

**نتیجه انتظار:**
- [ ] دوربین درخواست اجازه
- [ ] تصاویر آپلود موفق
- [ ] ProfileSetupScreen نمایش صحیح

**زمان:** ۵ دقیقه

---

### تست ۵: ProfileSetupScreen → HomeScreen
**مراحل:**
1. نام: `علی احمدی`
2. بیو: `متخصص تعمیر`
3. جنسیت: زن/مرد
4. سن: ۲۵-۳۵
5. دکمه "تکمیل" فشار

**نتیجه انتظار:**
- [ ] پروفایل محفوظ شود
- [ ] HomeScreen نمایش صحیح
- [ ] سلام نام درست: `سلام علی`
- [ ] تراز سکه: `۱۰۰ سکه`

**زمان:** ۵ دقیقه

---

## 📊 نتایج تست سریع

### خلاصه (۰/۵ تست موفق)
- [ ] ✓ SplashScreen → PhoneEntryScreen
- [ ] ✓ PhoneEntryScreen API Integration
- [ ] ✓ OtpVerificationScreen
- [ ] ✓ NationalIdVerificationScreen
- [ ] ✓ ProfileSetupScreen → HomeScreen

### مشکلات یافت‌شده
(لیست خالی - انتظار تست)

### Performance
- [ ] FPS: (بررسی بعد از تست)
- [ ] Memory: (بررسی بعد از تست)
- [ ] Load time: (بررسی بعد از تست)

---

## 🚨 مشکلات‌گیری اولیه

### اگر سرور پاسخ نمی‌دهد
```bash
# بررسی
curl -v http://localhost:3000/health

# لاگ
tail -f ~/.pm2/logs/tahaatrko-backend-error.log

# رفع
cd /mnt/data/tahaatrko/backend
npm run dev
```

### اگر API connection fails
```bash
# بررسی URL
grep "BASE_URL\|API_URL" /mnt/data/tahaatrko/mobile/lib/services/api_client.dart

# بررسی اتصال
netstat -an | grep 3000

# تست direct
curl -X GET http://localhost:3000/api/v1/skills?limit=1
```

### اگر OTP کار نمی‌کند
```bash
# بررسی
psql -U postgres -d tahaatrko_dev -c \
  "SELECT * FROM otp_records ORDER BY created_at DESC LIMIT 1;"

# رفع
npm run seed:refresh
```

### اگر RTL/فارسی نمایش صحیح نیست
```bash
# بررسی
grep -n "locale\|TextDirection" /mnt/data/tahaatrko/mobile/lib/main.dart

# بررسی فونت
grep -n "fontFamily" /mnt/data/tahaatrko/mobile/lib/config/theme/app_theme.dart
```

---

## 📝 ثبت نتایج

**زمان شروع:** ۸:۰۰ AM
**زمان پایان:** (در حال انتظار)

### یادداشت‌های مهم
(به‌روزرسانی در حین تست)

---

## 🎯 مراحل بعدی

1. ✅ تایید تست سریع اولیه (۳۰ دقیقه)
2. → تایید مرحله‌ی احراز هویت (۲ ساعت)
3. → تایید صفحه اصلی (۱ ساعت)
4. → تایید جریان تبادل (۳ ساعت)
5. → تایید RTL/فارسی (۱ ساعت)
6. → ثبت bugs (۳۰ دقیقه)

**هدف روز ۲۱ شب:** تمام تست‌ها تکمیل شود + bugs ثبت شود

---

**وضعیت عمومی**: 🟡 آماده برای شروع تست
**نتیجه انتظار**: ✅ تمام تست‌ها موفق (روز ۲۲ شب)
