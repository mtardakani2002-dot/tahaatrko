# تهاترکو - راهنمای سریع توسعه‌دهندگان

**نسخه**: MVP v1.0
**به‌روزرسانی**: روز ۲۲
**وضعیت**: ✅ آماده راه‌اندازی

---

## 🚀 از اینجا شروع کنید

### پیش‌نیازهای سیستم
```bash
# Backend
- Node.js 18+
- npm 9+
- PostgreSQL 15+
- PostGIS extension

# Mobile
- Flutter 3.13+
- Dart 3.1+
- Android SDK 34+
- iOS 12.0+
```

### نصب سریع

**Backend:**
```bash
cd tahaatrko/backend
npm install
cp .env.example .env
npm run build
npm run migrate
npm run dev
# http://localhost:3000
```

**Mobile:**
```bash
cd tahaatrko/mobile
flutter pub get
flutter run
# یا: flutter build apk --release
```

---

## 📁 ساختار پروژه

```
tahaatrko/
├── backend/                    # Node.js + Express
│   ├── src/
│   │   ├── app.ts             # اپلیکیشن اصلی
│   │   ├── server.ts          # پیکربندی سرور
│   │   ├── controllers/       # ۹ کنترلر
│   │   ├── services/          # ۱۱ سرویس
│   │   ├── routes/            # ۹ فایل مسیر
│   │   ├── middleware/        # احراز هویت، اعتبارسنجی
│   │   ├── config/            # دیتابیس، logger
│   │   └── types/             # تایپ‌های TypeScript
│   ├── database/
│   │   ├── schema.sql         # ۲۲ جدول
│   │   └── migrations/        # اسکریپت‌های مایگریشن
│   └── package.json
│
├── mobile/                     # Flutter
│   ├── lib/
│   │   ├── main.dart          # نقطه ورودی
│   │   ├── screens/           # ۱۴ صفحه
│   │   │   ├── auth/          # ۵ صفحه
│   │   │   ├── swaps/         # ۴ صفحه
│   │   │   └── *.dart         # ۵ صفحه دیگر
│   │   ├── providers/         # ۲۰+ Riverpod
│   │   ├── services/          # API client
│   │   ├── config/            # تم، روتر
│   │   ├── models/            # مدل‌های داده
│   │   └── widgets/           # کامپوننت‌ها
│   ├── pubspec.yaml
│   └── ...
│
├── database/
│   └── schema.sql             # PostgreSQL schema
│
├── docs/                       # مستندات
├── PROGRESS.md                # ردیاب وضعیت
├── README.md                  # نمای کلی پروژه
└── ...
```

---

## 🎯 ویژگی‌های اصلی

### ✅ حساب‌ها و احراز هویت
```
فرآیند کار:
  ۱. وارد کردن شماره تلفن
  ۲. دریافت OTP از SMS
  ۳. تأیید OTP (۶ رقم)
  ۴. تأیید کد ملی (اختیاری)
  ۵. راه‌اندازی پروفایل

ویژگی‌ها:
  ✓ JWT tokens (۲۴ ساعت)
  ✓ OTP via SMS (۱۰ دقیقه)
  ✓ ذخیره امن توکن‌ها
  ✓ خروج / پاک‌سازی داده‌ها
```

**فایل‌های مرتبط:**
- Backend: `src/controllers/AuthController.ts`
- Mobile: `lib/screens/auth/`
- Tests: `DAY_21-22_BUG_LOG.md` (Phase 1)

### ✅ مرور مهارت‌ها
```
قابلیت‌ها:
  ✓ جستجوی محلی (محله-based)
  ✓ فیلتر بر اساس نوع
  ✓ مرتب‌سازی بر اساس مناسب‌ترین / محبوب‌ترین
  ✓ پروفایل ارائه‌دهندگان
  ✓ Infinite scrolling
  ✓ امتیاز و ستاره
```

**فایل‌های مرتبط:**
- Backend: `src/controllers/SkillController.ts`
- Mobile: `lib/screens/skills_list_screen.dart`
- Tests: `DAY_21-22_BUG_LOG.md` (Phase 2)

### ✅ تبادل مهارت‌ها
```
فرآیند کار:
  ۱. انتخاب مهارت
  ۲. وارد کردن بازه زمانی
  ۳. سیستم قیمت محاسبه می‌کند
  ۴. ارسال پیشنهاد
  ۵. قبول / رد
  ۶. آپلود اثبات
  ۷. تأیید + امتیاز
  ۸. افزودن ۱ سکه پاداش

قابلیت‌ها:
  ✓ محاسبه قیمت پویا
  ✓ پیشنهاد متقابل
  ✓ ماشین حالت (۵ state)
  ✓ آپلود عکس/ویدیو
  ✓ تایم‌لاین رویدادها
  ✓ ۵% کمیسیون سیستم
```

**فایل‌های مرتبط:**
- Backend: `src/controllers/SwapController.ts`
- Mobile: `lib/screens/swaps/`
- Tests: `DAY_21-22_BUG_LOG.md` (Phase 3)

### ✅ سیستم اقتصادی
```
پایه‌ها:
  - موجودی شروع: ۱۰۰ سکه
  - حد منفی: -۱۰۰ سکه
  - واحد مجازی: "سکه"
  - بدون پول واقعی

فرمول قیمت:
  قیمت = (بازار × ۰.۴) + (تقاضا × ۰.۳) + (تخصص × ۰.۲) + (امتیاز × ۰.۱)

ضرایب تخصص:
  شاگرد     ×۰.۷
  متوسط     ×۱.۰
  استاد      ×۱.۳
  اُستاد     ×۱.۵

کمیسیون:
  - ۵% از هر تراکنش
  - کسر از دریافت‌کننده
  - به حساب سیستم ('app-creator')

مثال:
  تبادل به ارزش ۱۰۰ سکه
  → دریافت‌کننده ۹۵ سکه می‌گیرد
  → سیستم ۵ سکه می‌گیرد
```

**فایل‌های مرتبط:**
- Backend: `src/services/SwapService.ts`, `TransactionService`
- Database: `database/schema.sql` (جداول تراکنش‌ها)

---

## 🛠️ کارهای رایج

### اضافه کردن مهارت جدید

**Backend:**
```typescript
// src/controllers/SkillController.ts
await skillService.createSkill({
  name: "نام مهارت",
  category: "تعمیر",
  description: "توضیح کامل",
  basePrice: 500, // تومان → سکه
  difficulty: "متوسط", // شاگرد/متوسط/استاد/اُستاد
  estimatedDuration: 60, // دقیقه
});
```

**Tests:**
```bash
curl -X POST http://localhost:3000/api/v1/skills \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer TOKEN" \
  -d '{
    "name":"نام",
    "category":"دسته",
    "basePrice":500,
    "difficulty":"متوسط"
  }'
```

### ایجاد کاربر جدید

**Database:**
```sql
INSERT INTO users (id, phone, national_id, balance)
VALUES ('user123', '09121234567', '0012345678', 100);

INSERT INTO user_profiles (user_id, name, city, district)
VALUES ('user123', 'علی', 'تهران', 'اراک');
```

### محاسبه قیمت تبادل

**Backend Logic:**
```typescript
const price = this.calculatePrice({
  basePrice: 500,        // قیمت بازار
  demand: 1.2,          // تقاضای بالا = 1.2x
  proficiency: 1.3,     // استاد = 1.3x
  userRating: 1.2,      // امتیاز ۴.۸/۵ = ۱.۲x
});
// price = (500 × 0.4) + (1.2 × 0.3) + (1.3 × 0.2) + (1.2 × 0.1)
//       = 200 + 0.36 + 0.26 + 0.12 = ...
```

---

## 🌐 API اصلی

### احراز هویت
```
POST   /api/v1/auth/phone          - درخواست OTP
POST   /api/v1/auth/otp/verify     - تأیید OTP
POST   /api/v1/auth/national-id    - تأیید کد ملی
POST   /api/v1/auth/profile        - راه‌اندازی پروفایل
POST   /api/v1/auth/logout         - خروج
```

### مهارت‌ها
```
GET    /api/v1/skills              - لیست مهارت‌ها
GET    /api/v1/skills/:id          - جزئیات مهارت
GET    /api/v1/skills/search       - جستجو
POST   /api/v1/skills              - ایجاد مهارت
```

### کاربران
```
GET    /api/v1/users/me            - پروفایل من
GET    /api/v1/users/:id           - پروفایل کاربر
PUT    /api/v1/users/me            - به‌روزرسانی پروفایل
GET    /api/v1/users/:id/balance   - موجودی
```

### تبادل‌ها
```
POST   /api/v1/swaps               - ایجاد تبادل
GET    /api/v1/swaps/:id           - جزئیات تبادل
PUT    /api/v1/swaps/:id           - به‌روزرسانی وضعیت
GET    /api/v1/swaps/me/history    - تاریخچه من
POST   /api/v1/swaps/:id/accept    - قبول
POST   /api/v1/swaps/:id/reject    - رد
POST   /api/v1/swaps/:id/complete  - تکمیل
```

### امتیازدهی
```
POST   /api/v1/ratings             - افزودن امتیاز
GET    /api/v1/ratings/:userId     - امتیازهای کاربر
GET    /api/v1/swaps/:id/ratings   - امتیازهای تبادل
```

**مستندات کامل:** `docs/API.md` (به‌زودی)

---

## 🎨 رابط کاربری

### صفحات اصلی (۱۴)

**Phase 1: Auth (۵)**
1. SplashScreen
2. PhoneEntryScreen
3. OtpVerificationScreen
4. NationalIdVerificationScreen
5. ProfileSetupScreen

**Phase 2: Browse (۴)**
6. HomeScreen
7. SkillsListScreen
8. SkillDetailScreen
9. ProviderProfileScreen

**Phase 3: Swaps (۴)**
10. CreateSwapScreen
11. SwapDetailScreen
12. RatingScreen
13. SwapHistoryScreen

**آینده:**
14. ChatScreen / MoreScreen

### کامپوننت‌های قابل استفاده مجدد
```
AppButton              - دکمه سفارشی
AppTextField          - فیلد متنی
AppCard               - کارت
AppLoader             - لودر
AppDialog             - دیالوگ
RatingStars           - ستاره‌های امتیاز
SwapTimeline          - تایم‌لاین
SkillCard             - کارت مهارت
UserAvatar            - آواتار کاربر
CoinBalance           - نمایش موجودی
```

---

## 📦 کتابخانه‌های اصلی

### Backend
```json
{
  "express": "4.18+",          // Framework HTTP
  "typescript": "5.0+",        // Type safety
  "pg": "8.10+",               // Database driver
  "jsonwebtoken": "9.0+",      // JWT tokens
  "bcryptjs": "2.4+",          // Password hashing
  "dotenv": "16.0+",           // Env variables
  "joi": "17.0+",              // Validation
  "multer": "1.4+",            // File upload
  "socket.io": "4.6+",         // WebSockets (Phase 5)
  "pm2": "5.3+"                // Process manager
}
```

### Mobile
```yaml
flutter:
  sdk: ">=3.1.0 <4.0.0"

dependencies:
  riverpod: "^2.4.0"           # State management
  flutter_riverpod: "^2.4.0"   # Riverpod integration
  go_router: "^10.0.0"         # Navigation
  http: "^1.1.0"               # HTTP client
  shared_preferences: "^2.2.0" # Local storage
  image_picker: "^0.8.0"       # Image picking
  camera: "^0.10.0"            # Camera
  intl: "^0.19.0"              # Localization
  flutter_localizations:       # RTL support
```

---

## 🧪 تست

### تست Backend
```bash
npm run test                   # همه تست‌ها
npm run test:auth             # تست‌های احراز هویت
npm run test:swaps            # تست‌های تبادل
npm run test:economy          # تست‌های اقتصادی
npm run test:coverage         # پوشش
```

### تست Mobile
```bash
flutter test                  # همه تست‌ها
flutter test --coverage       # پوشش
flutter test --no-sound-null-safety # Legacy
```

### تست دستی
**ببینید:** `DAY_21-22_BUG_LOG.md`
- Phase 1: Auth Flow (۵ صفحه)
- Phase 2: Browse (۴ صفحه)
- Phase 3: Swaps (۴ صفحه)
- اعتبارسنجی RTL/فارسی
- تأیید اقتصاد

---

## 🚨 عیب‌یابی

### مشکل: "Database connection refused"
```bash
# بررسی PostgreSQL
sudo systemctl status postgresql
sudo systemctl start postgresql

# بررسی .env
cat backend/.env | grep DATABASE_URL

# بررسی دسترسی
psql -U postgres -c "SELECT version();"
```

### مشکل: "Token invalid"
```bash
# بررسی JWT secret در .env
grep JWT_SECRET backend/.env

# بررسی انقضا
npm run test:auth

# پاک کردن localStorage و ورود مجدد
```

### مشکل: "API not reachable"
```bash
# بررسی سرور
curl http://localhost:3000/health

# بررسی پورت‌ها
netstat -an | grep 3000

# ری‌استارت
pm2 restart tahaatrko-backend
```

### مشکل: "RTL text broken"
```dart
// بررسی TextDirection
textDirection: TextDirection.rtl,

// بررسی فونت
fontFamily: 'Yekan', // باید در pubspec.yaml تعریف شده باشد

// بررسی LocalizationDelegate
supportedLocales: [Locale('fa', 'IR'), Locale('en', 'US')]
```

---

## 📚 مستندات

### منابع اصلی
| فایل | هدف |
|------|-------|
| `PROGRESS.md` | ردیاب وضعیت مرحله‌ای |
| `PHASE_1_COMPLETION.md` | احراز هویت |
| `PHASE_2_COMPLETION.md` | مرور |
| `PHASE_3_COMPLETION.md` | تبادل |
| `PHASE_4_COMPLETION.md` | پولیش |
| `DAY_21-22_BUG_LOG.md` | ماتریس تست |
| `DAY_23-25_DEPLOYMENT.md` | استقرار پروداکشن |
| `DAY_26-35_POSTLAUNCH.md` | مانیتورینگ پس از راه‌اندازی |

### شروع سریع
```bash
# خواندن خلاصه
cat PROGRESS.md

# خواندن وضعیت مرحله
cat PHASE_4_COMPLETION.md

# خواندن چک‌لیست استقرار
cat DEPLOYMENT_CHECKLIST.md

# خواندن تست‌های روز ۲۱-۲۲
cat DAY_21-22_BUG_LOG.md
```

---

## 🔄 Git Workflow

### برنچ‌ها
```
main                   - پروداکشن (پایدار)
develop                - توسعه (بعدی)
feature/auth           - ویژگی‌های جدید
bugfix/commission      - رفع باگ
release/v1.0           - ریلیز
```

### کامیت
```bash
# برنچ جدید
git checkout -b feature/my-feature

# ویرایش فایل‌ها
# ...

# کامیت
git add .
git commit -m "feat: add new feature

- Detailed description
- Reference issue #123"

# پوش
git push origin feature/my-feature

# Pull Request
gh pr create --title "Add new feature"
```

---

## 🚀 توسعه

### اضافه کردن مهارت جدید
1. اضافه به `SkillCategory` enum
2. اضافه localization strings
3. اضافه icon/image
4. اضافه unit tests
5. تست در Phase 2

### اضافه کردن صفحه جدید
1. ایجاد فایل `.dart` در `lib/screens/`
2. اضافه route به `app_router.dart`
3. اضافه provider به `app_providers.dart`
4. اضافه localization strings
5. تست RTL rendering

### اضافه کردن API endpoint
1. اضافه در `controller`
2. اضافه در `service`
3. اضافه در `routes`
4. اضافه tests
5. اضافه مستندات API

---

## 📞 پشتیبانی و ارتباط

**سؤالات فنی:**
- Backend: `@backend-team`
- Mobile: `@mobile-team`
- Database: `@dba-team`

**گزارش‌ها:**
- باگ‌ها: GitHub Issues
- ویژگی‌ها: GitHub Discussions
- امنیت: security@tahaatrko.ir

**کانال‌ها:**
```
📧 Email:    dev@tahaatrko.ir
💬 Telegram: @tahaatrko-dev
🐛 Issues:   github.com/tahaatrko
📱 App:      tahaatrko.ir
```

---

## ✅ چک‌لیست نهایی

قبل از پوش:
- [ ] `npm run build` بدون خطا
- [ ] `npm run test` همه تست‌ها پاس
- [ ] `flutter analyze` بدون خطا
- [ ] `flutter test` همه تست‌ها پاس
- [ ] هیچ فایل `.env` کامیت نشده
- [ ] هیچ داده حساسی در لاگ‌ها نیست
- [ ] همه متن‌های فارسی صحیح هستند
- [ ] RTL به‌درستی رندر می‌شود
- [ ] بدون `console.log` برای دیباگ

---

## 🎯 مراحل بعدی

1. **بخوانید** `PROGRESS.md` - درک وضعیت کامل
2. **کاوش کنید** `src/` و `lib/` - آشنایی با کد
3. **تست کنید** `DAY_21-22_BUG_LOG.md` - اجرای تست‌ها
4. **استقرار دهید** `DEPLOYMENT_CHECKLIST.md` - راه‌اندازی
5. **مانیتور کنید** `DAY_26-35_POSTLAUNCH.md` - پایش

---

**آخرین به‌روزرسانی**: روز ۲۲ ✅
**وضعیت**: MVP آماده راه‌اندازی 🚀
**بعدی**: استقرار پروداکشن (روز ۲۳-۲۵)
