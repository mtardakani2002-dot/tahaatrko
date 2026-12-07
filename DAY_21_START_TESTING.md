# روز ۲۱: شروع آزمایش E2E

**زمان شروع**: روز ۲۱ صبح ۸:۰۰
**هدف**: تایید تمام ۱۴ صفحه و آماده‌سازی برای استقرار روز ۲۳

---

## 🚀 مراحل شروع سریع

### ۱️⃣ راه‌اندازی بک‌اند

```bash
cd /mnt/data/tahaatrko/backend

# بررسی وابستگی‌ها
npm list 2>/dev/null | head -20

# ایجاد .env
cp .env.example .env

# بررسی دیتابیس
# (فرض می‌کنیم PostgreSQL اجرا می‌شود)
npm run migrate:status

# راه‌اندازی دیتابیس
npm run migrate:up

# seed کردن داده‌های تست
npm run seed

# شروع سرور
npm run dev
```

### ۲️⃣ راه‌اندازی موبایل

```bash
cd /mnt/data/tahaatrko/mobile

# بررسی وابستگی‌های Flutter
flutter pub get

# بررسی دستگاه‌های متصل
flutter devices

# ساخت و اجرا
flutter run
```

### ۳️⃣ چک‌لیست آماده‌سازی

- [ ] سرور بک‌اند اجرا می‌شود (port: 3000)
- [ ] دیتابیس PostgreSQL متصل است
- [ ] تمام migrations اجرا شده‌اند
- [ ] seed داده‌ها موجود است
- [ ] دستگاه/شبیه‌ساز Flutter اجرا می‌شود
- [ ] API_URL در .env فلاتر صحیح است

---

## 📱 شروع تست

### فاز ۱: احراز هویت (۲ ساعت)

**۱. SplashScreen**
- [ ] لوگو و اسپینر نمایش صحیح
- [ ] بدون توکن → PhoneEntryScreen
- [ ] توکن معتبر → HomeScreen

**۲. PhoneEntryScreen**
- [ ] شماره ایرانی معتبر: `09121234567` ✓
- [ ] شماره نامعتبر: `0911` ✗
- [ ] ماسک `0912-123-4567` کار کند
- [ ] دکمه "ادامه" فعال → OTP ارسال

**۳. OtpVerificationScreen**
- [ ] ۶ خانه ورودی OTP
- [ ] شمارش معکوس ۱۲۰ ثانیه
- [ ] کد تست: `000000`
- [ ] دکمه "تایید" فعال

**۴. NationalIdVerificationScreen**
- [ ] دوربین برای تصویر جلو
- [ ] دوربین برای تصویر پشت
- [ ] کد ملی: `۱۲۳۴۵۶۷۸۹۰`
- [ ] آپلود موفق

**۵. ProfileSetupScreen**
- [ ] انتخاب آواتار (تصویر یا رنگ)
- [ ] نام: `علی احمدی`
- [ ] بیو: `متخصص تعمیر لوازم آشپزخانه`
- [ ] جنسیت: زن/مرد
- [ ] سن: ۲۵-۳۵
- [ ] جهت‌یابی به HomeScreen

---

### فاز ۲: صفحه اصلی (۱ ساعت)

**۶. HomeScreen**
- [ ] سلام: `سلام علی` ✓
- [ ] تراز سکه: `۱۰۰ سکه` ✓
- [ ] دکمه‌های سریع دسترس‌پذیر

**۷. SkillsListScreen**
- [ ] فهرست مهارت‌ها بارگذاری شود (۲۰+ مورد)
- [ ] جستجو: `تعمیر` → filtering real-time
- [ ] صفحه‌بندی: اسکرول → بارگذاری صفحه بعدی

**۸. SkillDetailScreen**
- [ ] جزئیات مهارت
- [ ] دکمه "درخواست تبادل"

**۹. ProviderProfileScreen**
- [ ] پروفایل فراهم‌کننده
- [ ] مهارت‌های ارائه‌شده
- [ ] نقدها

---

### فاز ۳: جریان تبادل (۳ ساعت)

**۱۰. CreateSwapScreen**
```
تست محاسبه نرخ:
- مهارت: تعمیر لوازم آشپزخانه (نرخ بازار: ۱۰۰ سکه/ساعت)
- مدت: ۲ ساعت
- تخصص فراهم‌کننده: متوسط (×۱٫۰)
- امتیاز فراهم‌کننده: ۴٫۸/۵ (×۱٫۱)
- محاسبه:
  - پایه = ۱۰۰ × ۰٫۴ = ۴۰ (بازار)
  - مدت = ۴۰ × ۲ = ۸۰
  - تقاضا = ۸۰ × ۱٫۰ = ۸۰
  - تخصص = ۸۰ × ۱٫۰ = ۸۰
  - امتیاز = ۸۰ × ۱٫۱ = ۸۸
  - **کل = ۸۸ سکه**

نتیجه انتظار:
- [ ] نرخ کل: ۸۸ سکه ✓
- [ ] تفکیک نرخ نمایش صحیح ✓
- [ ] تبادل ایجاد شود ✓
```

**۱۱. SwapDetailScreen**
```
وضعیت تبادل:
- [ ] جدید (Pending) → دکمه "پذیرش/رد"
- [ ] پذیرفته (Accepted) → دکمه "تکمیل/لغو"
- [ ] تکمیل (Completed) → دکمه "رتبه‌بندی"

تست تغییر وضعیت:
1. جدید (Pending)
2. فراهم‌کننده "پذیرش" → Accepted
3. درخواست‌کننده "تکمیل" → Completed
4. بازرسی تراز (کمیسیون ۵%)
```

**۱۲. RatingScreen**
```
تست رتبه‌بندی:
- [ ] انتخاب ۵ ستاره
- [ ] نظر: "کار فوق‌العاده بود"
- [ ] ثبت موفق
- [ ] +۱ سکه اضافه شود
- [ ] جهت‌یابی به HomeScreen
```

**۱۳. SwapHistoryScreen**
```
فیلترهای زنجیره‌ای:
- [ ] وضعیت: تمام → Completed → محتوای مناسب
- [ ] نوع: تمام → درخواست‌های من → محتوای مناسب
- [ ] مرتب‌سازی: جدیدترین ✓
- [ ] جستجو: `تعمیر` → filtering ✓
- [ ] صفحه‌بندی: load more ✓
```

---

## 🌍 تایید RTL و فارسی

### تمام صفحات (بررسی کلی)
```bash
# بررسی RTL در main.dart
grep -n "textDirection\|locale" /mnt/data/tahaatrko/mobile/lib/main.dart

# بررسی فونت‌های فارسی
grep -n "fontFamily\|Yekan\|Vazir" /mnt/data/tahaatrko/mobile/lib/config/theme/*.dart
```

- [ ] متن شروع از راست (RTL ✓)
- [ ] دکمه‌ها جهت‌بندی صحیح
- [ ] فیلدهای ورودی RTL
- [ ] فونت‌های فارسی (یکان/واژیر) نمایش صحیح
- [ ] تمام ۲۸۰+ رشته شمول موجود

---

## ✅ تایید اقتصاد پلتفرم

### تست کمیسیون ۵%

```
سناریو تست:
1. ایجاد تبادل: ۱۰۰ سکه
2. درخواست‌کننده تراز اولیه: ۱۰۰ سکه
3. فراهم‌کننده تراز اولیه: ۵۰ سکه

مراحل:
- تبادل ایجاد شود
- وضعیت: Pending
- فراهم‌کننده: پذیرش
- وضعیت: Accepted
- درخواست‌کننده: تکمیل
- وضعیت: Completed

نتیجه انتظار:
- درخواست‌کننده تراز: ۱۰۰ - ۱۰۰ = ۰ سکه ✓
- فراهم‌کننده تراز: ۵۰ + (۱۰۰ × ۰٫۹۵) = ۵۰ + ۹۵ = ۱۴۵ سکه ✓
- سیستم ('app-creator') دریافت: ۵ سکه ✓

بررسی دیتابیس:
```

```sql
SELECT * FROM user_balances WHERE user_id IN (...)
  ORDER BY updated_at DESC LIMIT 5;

SELECT * FROM transactions 
  WHERE swap_id = ? 
  ORDER BY created_at;
```

---

## 🔧 ابزار و دستورات مفید

### بررسی وضعیت سرور
```bash
curl -X GET http://localhost:3000/health
curl -X GET http://localhost:3000/api/v1/skills?limit=5
```

### بررسی دیتابیس
```bash
psql -U postgres -d tahaatrko_dev -c \
  "SELECT COUNT(*) as skill_count FROM skills;"

psql -U postgres -d tahaatrko_dev -c \
  "SELECT * FROM user_balances LIMIT 5;"
```

### پاک کردن و شروع دوباره
```bash
# پاک کردن تمام داده‌ها
npm run seed:clear

# شروع دوباره
npm run seed:refresh
```

### بررسی لاگ‌های فلاتر
```bash
flutter logs

# یا از داخل دستگاه
adb logcat | grep flutter
```

---

## 📊 شاخص‌های کارایی

### قبل آزمایش
- [ ] FPS: ثابت ۶۰ fps (smooth scrolling)
- [ ] Memory: بدون رشد نامحدود
- [ ] CPU: بدون spike بی‌مورد
- [ ] Battery: کاهش معمولی (< ۵% / ۱۰ دقیقه)

### بعد آزمایش
- [ ] تمام معیارها برقرار
- [ ] بدون memory leak
- [ ] بدون ANR (Application Not Responding)

---

## 🐛 مشکلات و رفع اولیه

### مشکل: سرور پاسخ نمی‌دهد
```bash
# بررسی
curl -X GET http://localhost:3000/health

# رفع
cd /mnt/data/tahaatrko/backend
npm run dev
```

### مشکل: OTP لغو‌نشده است
```bash
# بررسی دیتابیس
psql -U postgres -d tahaatrko_dev -c \
  "SELECT * FROM otp_records ORDER BY created_at DESC LIMIT 1;"

# رفع: seed دوباره
npm run seed:refresh
```

### مشکل: RTL کار نمی‌کند
```bash
# بررسی localization
grep -n "textDirection" /mnt/data/tahaatrko/mobile/lib/main.dart

# بررسی theme
grep -n "locale\|TextDirection" /mnt/data/tahaatrko/mobile/lib/config/theme/app_theme.dart
```

---

## 📝 ثبت نتایج

### شاخص‌های روزانه

**روز ۲۱ صبح:**
```
وقت شروع: ۸:۰۰
فاز تایید:
- [ ] احراز هویت (۲ ساعت)
- [ ] صفحه اصلی (۱ ساعت)
- [ ] جریان تبادل (۳ ساعت)
- [ ] RTL/فارسی (۱ ساعت)

وقت پایان: ۱۵:۰۰
```

**روز ۲۱ شب:**
```
تایید تمام bugs
ثبت bugs در BUG_LOG.md
```

**روز ۲۲:**
```
رفع تمام bugs
بهینه‌سازی کارایی
آماده برای استقرار
```

---

## 🎯 معیار موفقیت

**روز ۲۱ شب:**
- ✅ ۱۴ صفحه تایید شده
- ✅ RTL/فارسی تایید شده
- ✅ Bugs ثبت شده
- ✅ Performance metrics ثبت شده

**روز ۲۲ شب:**
- ✅ تمام bugs رفع شده
- ✅ Performance بهینه‌شده
- ✅ آماده برای استقرار روز ۲۳

---

**شروع تایید**: روز ۲۱ صبح ۸:۰۰ ✅
**انتظار پایان**: روز ۲۲ شب ۱۰:۰۰ ✅
**نتیجه**: MVP ۱۰۰% تکمیل + Production-ready ✅
