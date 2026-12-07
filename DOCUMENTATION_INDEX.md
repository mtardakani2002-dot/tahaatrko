# تهاترکو - فهرست مستندات

**نسخه**: MVP v1.0
**به‌روزرسانی**: روز ۲۲
**وضعیت**: ✅ مستندات کامل

---

## 🎯 راهنمای سریع

این سند **نقشه راهنما** برای همه مستندات پروژه تهاترکو است. بسته به نقش خود، مسیر مناسب را دنبال کنید.

---

## 👥 مستندات بر اساس نقش

### 🎩 مدیران / قیادت
**هدف**: درک کلی، وضعیت، تصمیمات استراتژیک

**مسیر مطالعه (۱۵ دقیقه):**
1. `EXECUTIVE_SUMMARY.md` ⭐ — خلاصه اجرایی کامل
2. `PROGRESS.md` — وضعیت روزانه
3. `MVP_COMPLETE_SUMMARY.md` — جزئیات MVP
4. `DAY_23-25_DEPLOYMENT.md` — طرح راه‌اندازی
5. `DAY_26-35_POSTLAUNCH.md` — استراتژی پس از راه‌اندازی

**سؤالات کلیدی پاسخ داده شده:**
- ✅ آیا آماده راه‌اندازی هستیم?
- ✅ چه زمانی راه‌اندازی می‌کنیم؟
- ✅ چه درآمدی انتظار داریم؟
- ✅ ریسک‌ها چیست؟
- ✅ ROI چقدر است؟

---

### 💻 توسعه‌دهندگان
**هدف**: شروع سریع، معماری، API، دیباگ

**مسیر مطالعه (۳۰ دقیقه):**
1. `DEVELOPER_QUICK_START.md` ⭐ — شروع از اینجا
2. `mobile/PROJECT_STRUCTURE.md` — ساختار Flutter
3. `backend/README.md` — راه‌اندازی Backend
4. `database/schema.sql` — ساختار دیتابیس
5. `PHASE_1-4_COMPLETION.md` — جزئیات پیاده‌سازی

**نصب سریع:**
```bash
# Backend
cd backend && npm install && npm run dev

# Mobile
cd mobile && flutter pub get && flutter run
```

**مراجع API:**
- احراز هویت: `src/controllers/AuthController.ts`
- مهارت‌ها: `src/controllers/SkillController.ts`
- تبادل‌ها: `src/controllers/SwapController.ts`
- امتیازدهی: `src/controllers/RatingController.ts`

---

### 🧪 QA / تست
**هدف**: اجرای تست‌ها، گزارش باگ، اعتبارسنجی

**مسیر مطالعه (۲۰ دقیقه):**
1. `DAY_21-22_BUG_LOG.md` ⭐ — ماتریس تست کامل
2. `DAY_21_INITIAL_CHECK.md` — چک‌لیست اولیه
3. `PHASE_1-4_COMPLETION.md` — ویژگی‌های باید تست شوند
4. `DEPLOYMENT_CHECKLIST.md` — چک‌لیست راه‌اندازی

**ماتریس تست:**
- ✅ Phase 1: احراز هویت (۵ صفحه)
- ✅ Phase 2: مرور (۴ صفحه)
- ✅ Phase 3: تبادل (۴ صفحه)
- ✅ RTL / فارسی
- ✅ کمیسیون ۵٪
- ✅ عملکرد

**اولویت‌بندی باگ:**
```
🔴 Critical (P0):   رفع فوری
🟠 High (P1):       رفع قبل از راه‌اندازی
🟡 Medium (P2):     رفع بعد از راه‌اندازی
🔵 Low (P3):        برنامه‌ریزی برای بعد
🟢 Enhancement:     Phase 5
```

---

### 🚀 Ops / DevOps
**هدف**: استقرار، مانیتورینگ، نگهداری

**مسیر مطالعه (۲۵ دقیقه):**
1. `DAY_23-25_DEPLOYMENT.md` ⭐ — راهنمای استقرار کامل
2. `DEPLOYMENT_CHECKLIST.md` — چک‌لیست گام‌به‌گام
3. `DAY_26-35_POSTLAUNCH.md` — عملیات پس از راه‌اندازی
4. `backend/.env.example` — پیکربندی محیط
5. `database/schema.sql` — مایگریشن دیتابیس

**زمان‌بندی استقرار:**
```
روز ۲۳ صبح:    Backend (PM2 + Nginx + SSL)
روز ۲۳ عصر:    Mobile (APK + IPA)
روز ۲۴ صبح:    تست E2E
روز ۲۴ عصر:    مانیتورینگ (Grafana)
روز ۲۵ صبح:    امنیت
روز ۲۵ شب:     🎉 راه‌اندازی
```

**مانیتورینگ:**
- PM2 dashboard
- Grafana metrics
- Database health checks
- API monitoring
- Log aggregation

---

### 📊 تحلیلگران
**هدف**: داده‌ها، metrics، گزارش‌ها

**مسیر مطالعه (۱۵ دقیقه):**
1. `EXECUTIVE_SUMMARY.md` — KPIs و metrics
2. `DAY_26-35_POSTLAUNCH.md` — استراتژی جمع‌آوری داده
3. `MVP_COMPLETE_SUMMARY.md` — اهداف کمی
4. `database/schema.sql` — ساختار داده

**معیارهای کلیدی روز ۳۵:**
```
کاربران:          ۱۰۰+
فعال روزانه:       ۳۰+
تبادل روزانه:      ۲۰+
درآمد پلتفرم:      ۲۵۰+ سکه
امتیاز میانگین:    ۴.۵/۵
Uptime:           ۹۹.۹٪
زمان پاسخ:         <۵۰۰ms
```

**منابع داده:**
```sql
-- جداول کلیدی
users, user_profiles          -- داده‌های کاربران
swaps, swap_events            -- داده‌های تبادل
transactions                  -- داده‌های مالی
ratings                       -- داده‌های کیفیت
skills, user_skills           -- داده‌های مهارت
```

---

### 🔒 امنیت
**هدف**: بررسی امنیت، آسیب‌پذیری‌ها، compliance

**مسیر مطالعه (۲۰ دقیقه):**
1. `EXECUTIVE_SUMMARY.md` (بخش امنیت)
2. `DAY_23-25_DEPLOYMENT.md` (بخش امنیت)
3. `backend/src/middleware/` — کد امنیتی
4. `DEPLOYMENT_CHECKLIST.md` — چک‌لیست امنیت

**اقدامات امنیتی:**
```
✅ HTTPS/TLS everywhere
✅ JWT tokens (۲۴h expiry)
✅ bcrypt hashing
✅ SQL injection prevention
✅ XSS protection
✅ CORS configured
✅ Rate limiting (۱۰۰ req/15min)
✅ Helmet.js headers
✅ Input validation (Joi)
✅ File upload validation
✅ Secrets in .env
```

**چک‌لیست بررسی:**
- [ ] گواهی SSL معتبر
- [ ] Headers امنیتی فعال
- [ ] Rate limiting تست شده
- [ ] Input validation در همه endpoints
- [ ] Logs حاوی اطلاعات حساس نیستند
- [ ] پشتیبان‌گیری فعال
- [ ] دسترسی‌های دیتابیس محدود

---

### 💬 پشتیبانی
**هدف**: پاسخ به کاربران، رفع مشکلات

**مسیر مطالعه (۱۰ دقیقه):**
1. `DAY_26-35_POSTLAUNCH.md` (بخش پشتیبانی)
2. `DEVELOPER_QUICK_START.md` (بخش عیب‌یابی)
3. `DAY_21-22_BUG_LOG.md` — مشکلات شناخته‌شده

**کانال‌های پشتیبانی:**
```
📧 Email:    support@tahaatrko.ir
💬 Telegram: @tahaatrko_support
📱 Phone:    +98-XXX-XXX-XXXX
🌐 Web:      tahaatrko.ir/support
```

**اولویت‌بندی مشکلات:**
```
P0 (Critical):  < ۱ ساعت
P1 (High):      < ۴ ساعت
P2 (Medium):    < ۲۴ ساعت
P3 (Low):       < ۷۲ ساعت
```

**مشکلات رایج:**
- رمز عبور فراموش شده → بازنشانی OTP
- OTP دریافت نمی‌شود → بررسی شماره، ارسال مجدد
- موجودی نادرست → بررسی تراکنش‌ها
- تبادل گیر کرده → بررسی وضعیت

---

## 📁 نقشه فایل‌ها

### مستندات اصلی
```
DOCUMENTATION_INDEX.md        [این فایل] - فهرست مستندات
EXECUTIVE_SUMMARY.md          ⭐ مدیران - خلاصه اجرایی
DEVELOPER_QUICK_START.md      ⭐ توسعه‌دهندگان - شروع سریع
PROGRESS.md                   ⭐ همه - ردیاب وضعیت روزانه
MVP_COMPLETE_SUMMARY.md       خلاصه کامل MVP
README.md                     نمای کلی پروژه
```

### مستندات مراحل
```
PHASE_1_COMPLETION.md         احراز هویت (۵ صفحه)
PHASE_2_COMPLETION.md         مرور (۴ صفحه)
PHASE_3_COMPLETION.md         تبادل (۴ صفحه)
PHASE_4_COMPLETION.md         پولیش و آماده‌سازی
PHASE_4_PLAN.md               برنامه Phase 4
```

### مستندات روزانه
```
DAY_15_CREATESWAP_COMPLETION.md    صفحه ایجاد تبادل
DAY_18_APP_COMMISSION.md           سیستم کمیسیون ۵٪
DAY_19_RATING_SCREEN.md            صفحه امتیازدهی
DAY_20_SWAP_HISTORY_SCREEN.md     صفحه تاریخچه
DAYS_15-20_SUMMARY.md              خلاصه روزهای ۱۵-۲۰
```

### مستندات تست و استقرار
```
DAY_21_INITIAL_CHECK.md        چک‌لیست اولیه
DAY_21-22_BUG_LOG.md          ⭐ ماتریس تست کامل
DAYS_21-22_TESTING_PLAN.md    طرح تست
DAY_23-25_DEPLOYMENT.md       ⭐ راهنمای استقرار
DEPLOYMENT_CHECKLIST.md       ⭐ چک‌لیست استقرار
DAY_26-35_POSTLAUNCH.md       ⭐ عملیات پس از راه‌اندازی
```

### مستندات فنی
```
backend/README.md              راه‌اندازی Backend
mobile/PROJECT_STRUCTURE.md   ساختار Flutter
database/schema.sql            ساختار دیتابیس
backend/.env.example           پیکربندی محیط
```

---

## 🔍 جستجوی موضوعی

### احراز هویت
**فایل‌ها:**
- `PHASE_1_COMPLETION.md` — جزئیات پیاده‌سازی
- `backend/src/controllers/AuthController.ts` — منطق Backend
- `mobile/lib/screens/auth/` — صفحات Flutter
- `DAY_21-22_BUG_LOG.md` (Phase 1) — تست‌ها

**موضوعات:**
- ورود با شماره تلفن
- سیستم OTP
- تأیید کد ملی
- JWT tokens
- راه‌اندازی پروفایل

---

### مرور مهارت‌ها
**فایل‌ها:**
- `PHASE_2_COMPLETION.md` — جزئیات پیاده‌سازی
- `backend/src/controllers/SkillController.ts` — منطق Backend
- `mobile/lib/screens/skills_list_screen.dart` — UI
- `DAY_21-22_BUG_LOG.md` (Phase 2) — تست‌ها

**موضوعات:**
- لیست مهارت‌ها
- جستجو و فیلتر
- پروفایل ارائه‌دهندگان
- Infinite scrolling
- امتیازدهی

---

### تبادل مهارت‌ها
**فایل‌ها:**
- `PHASE_3_COMPLETION.md` — جزئیات پیاده‌سازی
- `backend/src/controllers/SwapController.ts` — منطق Backend
- `mobile/lib/screens/swaps/` — صفحات Flutter
- `DAY_15_CREATESWAP_COMPLETION.md` — صفحه ایجاد
- `DAY_19_RATING_SCREEN.md` — صفحه امتیاز
- `DAY_20_SWAP_HISTORY_SCREEN.md` — تاریخچه
- `DAY_21-22_BUG_LOG.md` (Phase 3) — تست‌ها

**موضوعات:**
- ایجاد تبادل
- محاسبه قیمت پویا
- ماشین حالت (۵ state)
- آپلود اثبات
- امتیازدهی
- تاریخچه

---

### سیستم اقتصادی
**فایل‌ها:**
- `DAY_18_APP_COMMISSION.md` ⭐ — کمیسیون ۵٪
- `backend/src/services/SwapService.ts` — منطق
- `database/schema.sql` — جداول تراکنش
- `DAY_21-22_BUG_LOG.md` (Economy) — تست‌ها

**موضوعات:**
- کمیسیون ۵٪
- حساب سیستم ('app-creator')
- محاسبه قیمت
- ضرایب تخصص
- موجودی منفی
- Transaction logging

---

### RTL و فارسی
**فایل‌ها:**
- `mobile/lib/config/localization/localization.dart` — ۲۸۰+ رشته
- `mobile/lib/config/theme/app_theme.dart` — فونت‌ها
- `PHASE_4_COMPLETION.md` — پولیش
- `DAY_21-22_BUG_LOG.md` (RTL/Farsi) — تست‌ها

**موضوعات:**
- TextDirection
- فونت‌های Yekan/Vazir
- اعداد فارسی
- تاریخ شمسی
- ترتیب widget‌ها

---

### استقرار
**فایل‌ها:**
- `DAY_23-25_DEPLOYMENT.md` ⭐ — راهنمای کامل
- `DEPLOYMENT_CHECKLIST.md` ⭐ — چک‌لیست
- `backend/.env.example` — پیکربندی
- `database/schema.sql` — مایگریشن

**موضوعات:**
- PM2 setup
- Nginx configuration
- SSL certificates
- Database migrations
- Mobile builds (APK/IPA)
- Health checks
- Monitoring setup

---

### پس از راه‌اندازی
**فایل‌ها:**
- `DAY_26-35_POSTLAUNCH.md` ⭐ — عملیات کامل
- `EXECUTIVE_SUMMARY.md` — KPIs
- `MVP_COMPLETE_SUMMARY.md` — معیارهای موفقیت

**موضوعات:**
- Health checks روزانه
- جمع‌آوری بازخورد کاربران
- Grafana metrics
- رفع باگ‌ها
- پشتیبانی چندکاناله
- برنامه‌ریزی Phase 5

---

## 📅 برنامه مطالعه

### روز اول: درک کلی (۱-۲ ساعت)
```
۱. EXECUTIVE_SUMMARY.md        (۱۵ دقیقه)
۲. PROGRESS.md                 (۱۰ دقیقه)
۳. MVP_COMPLETE_SUMMARY.md     (۲۰ دقیقه)
۴. README.md                   (۱۰ دقیقه)
۵. DOCUMENTATION_INDEX.md      (۱۰ دقیقه)
```

### روز دوم: فنی (۲-۳ ساعت)
```
۱. DEVELOPER_QUICK_START.md    (۳۰ دقیقه)
۲. backend/README.md           (۱۵ دقیقه)
۳. mobile/PROJECT_STRUCTURE.md (۱۵ دقیقه)
۴. database/schema.sql         (۳۰ دقیقه)
۵. PHASE_1-4_COMPLETION.md     (۶۰ دقیقه)
```

### روز سوم: تست و استقرار (۲-۳ ساعت)
```
۱. DAY_21-22_BUG_LOG.md        (۴۵ دقیقه)
۲. DAY_23-25_DEPLOYMENT.md     (۶۰ دقیقه)
۳. DEPLOYMENT_CHECKLIST.md     (۳۰ دقیقه)
۴. DAY_26-35_POSTLAUNCH.md     (۴۵ دقیقه)
```

---

## ⚡ شروع سریع بر اساس وظیفه

### "می‌خواهم کد بنویسم"
```
۱. DEVELOPER_QUICK_START.md
۲. نصب backend + mobile
۳. اجرای تست‌های موجود
۴. مطالعه کد مرتبط
۵. شروع توسعه
```

### "می‌خواهم تست کنم"
```
۱. DAY_21-22_BUG_LOG.md
۲. راه‌اندازی محیط local
۳. دنبال کردن ماتریس تست
۴. گزارش باگ‌ها
۵. تأیید رفع
```

### "می‌خواهم استقرار دهم"
```
۱. DAY_23-25_DEPLOYMENT.md
۲. DEPLOYMENT_CHECKLIST.md
۳. بررسی پیش‌نیازها
۴. دنبال کردن مراحل
۵. تست E2E
```

### "می‌خواهم مانیتور کنم"
```
۱. DAY_26-35_POSTLAUNCH.md
۲. راه‌اندازی داشبوردها
۳. پیکربندی آلارم‌ها
۴. Health checks روزانه
۵. گزارش‌های هفتگی
```

### "می‌خواهم بفهمم چه اتفاقی افتاده"
```
۱. PROGRESS.md
۲. PHASE_4_COMPLETION.md
۳. MVP_COMPLETE_SUMMARY.md
۴. اسناد روزانه مرتبط
```

---

## 📚 مراجع خارجی

### Documentation
- [Flutter Docs](https://docs.flutter.dev)
- [Riverpod Docs](https://riverpod.dev)
- [Express.js Docs](https://expressjs.com)
- [PostgreSQL Docs](https://postgresql.org/docs)
- [PostGIS Docs](https://postgis.net/docs)

### راهنماها
- [Flutter Best Practices](https://flutter.dev/docs/cookbook)
- [Node.js Best Practices](https://github.com/goldbergyoni/nodebestpractices)
- [TypeScript Handbook](https://www.typescriptlang.org/docs)
- [REST API Design](https://restfulapi.net)

### ابزارها
- [PM2 Docs](https://pm2.keymetrics.io/docs)
- [Nginx Docs](https://nginx.org/en/docs)
- [Grafana Docs](https://grafana.com/docs)
- [JWT.io](https://jwt.io)

---

## ✅ چک‌لیست‌های سریع

### چک‌لیست توسعه‌دهنده جدید
- [ ] خواندن DEVELOPER_QUICK_START.md
- [ ] نصب پیش‌نیازها (Node, Flutter, PostgreSQL)
- [ ] کلون repository
- [ ] راه‌اندازی backend
- [ ] راه‌اندازی mobile
- [ ] اجرای تست‌های موجود
- [ ] آشنایی با ساختار کد
- [ ] ایجاد برنچ ویژگی
- [ ] شروع توسعه

### چک‌لیست استقرار
- [ ] بررسی پیش‌نیازها
- [ ] خواندن DAY_23-25_DEPLOYMENT.md
- [ ] خواندن DEPLOYMENT_CHECKLIST.md
- [ ] آماده‌سازی سرورها
- [ ] پیکربندی .env
- [ ] اجرای migrations
- [ ] استقرار backend
- [ ] استقرار mobile
- [ ] تست E2E
- [ ] راه‌اندازی monitoring
- [ ] Go-live

### چک‌لیست پس از راه‌اندازی
- [ ] خواندن DAY_26-35_POSTLAUNCH.md
- [ ] راه‌اندازی health checks
- [ ] پیکربندی داشبوردها
- [ ] فعال‌سازی کانال‌های پشتیبانی
- [ ] شروع جمع‌آوری metrics
- [ ] جمع‌آوری بازخورد کاربران
- [ ] رفع باگ‌های گزارش‌شده
- [ ] برنامه‌ریزی Phase 5

---

## 🎯 نکات و توصیه‌ها

### برای خوانندگان جدید
1. **شروع با نقش خود** — استفاده از بخش "مستندات بر اساس نقش"
2. **خواندن متوالی نکنید** — استفاده از "جستجوی موضوعی"
3. **مراجعه به PROGRESS.md** — همیشه به‌روزترین وضعیت
4. **پرسیدن سؤال** — اگر چیزی واضح نیست

### برای توسعه‌دهندگان
1. **کد را بخوانید** — مستندات راهنمای اولیه است
2. **تست بنویسید** — قبل از کامیت
3. **مستندسازی کنید** — ویژگی‌های جدید
4. **از الگوها پیروی کنید** — ثبات در کدبیس

### برای QA
1. **از ماتریس تست استفاده کنید** — DAY_21-22_BUG_LOG.md
2. **باگ‌ها را اولویت‌بندی کنید** — P0 → P3
3. **regression تست کنید** — پس از رفع هر باگ
4. **مستندسازی کنید** — مراحل بازتولید

### برای Ops
1. **از چک‌لیست‌ها استفاده کنید** — DEPLOYMENT_CHECKLIST.md
2. **مانیتور کنید همیشه** — 24/7 vigilance
3. **rollback plan داشته باشید** — آماده برای بدترین حالت
4. **لاگ‌ها را ذخیره کنید** — حداقل ۳۰ روز

---

## 📞 پشتیبانی

**سؤالات درباره مستندات:**
```
📧 docs@tahaatrko.ir
💬 @tahaatrko-dev
```

**پیشنهادات بهبود:**
```
GitHub Issues: github.com/tahaatrko
یا: docs@tahaatrko.ir
```

---

## 🔄 به‌روزرسانی‌ها

این فایل با پروژه همگام‌سازی می‌شود:
- **روزانه**: PROGRESS.md
- **در پایان هر مرحله**: PHASE_X_COMPLETION.md
- **قبل از راه‌اندازی**: DEPLOYMENT_CHECKLIST.md
- **پس از راه‌اندازی**: DAY_26-35_POSTLAUNCH.md

---

**آخرین به‌روزرسانی**: روز ۲۲
**وضعیت**: ✅ مستندات کامل
**بعدی**: استقرار پروداکشن (روز ۲۳-۲۵)

---

## 🎉 خلاصه

✅ **۱۱+ سند جامع**
✅ **مسیرهای مطالعه بر اساس نقش**
✅ **جستجوی موضوعی**
✅ **چک‌لیست‌های سریع**
✅ **مراجع خارجی**
✅ **آماده برای راه‌اندازی**

**برای شروع، بخوانید:**
1. این فایل (DOCUMENTATION_INDEX.md)
2. مسیر مناسب نقش خود
3. PROGRESS.md برای آخرین وضعیت

🚀 **موفق باشید!**
