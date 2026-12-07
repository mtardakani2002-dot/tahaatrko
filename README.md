# 🤝 تهاترکو (SwapSkill)

## پلتفرم تهاتر مهارت‌ محور و محله‌محور

---

## 📖 درباره پروژه

**تهاترکو** یک پلتفرم اندروید برای تهاتر مهارت‌ها و خدمات در سطح محله است که به کاربران اجازه می‌دهد بدون استفاده از پول، خدمات خود را با یکدیگر مبادله کنند.

### 🎯 اهداف اصلی:
- حل بحران نقدینگی در ایران
- ایجاد اقتصاد مبتنی بر مهارت
- تقویت روابط محله‌ای
- دسترسی همگانی به خدمات

### 🌟 ویژگی‌های کلیدی:
- ✅ سیستم سکه مجازی خالص (بدون تبدیل پولی)
- ✅ تطبیق جغرافیایی هوشمند (محله‌محور)
- ✅ احراز هویت و تایید مهارت
- ✅ سیستم رتبه‌بندی و اعتماد
- ✅ چت بلادرنگ
- ✅ حل اختلاف از طریق جامعه
- ✅ پشتیبانی از تمام گروه‌های سنی (کودکان، نوجوانان، بزرگسالان، سالمندان)

---

## 🏗️ معماری سیستم

```
┌─────────────────────────────────────────┐
│          📱 Flutter Mobile App          │
│       (Android + iOS - Persian UI)      │
└───────────────┬─────────────────────────┘
                │
                │ REST API + WebSocket
                │
┌───────────────▼─────────────────────────┐
│      ⚙️ Node.js + Express Backend      │
│                                         │
│  ├─ Authentication (JWT + OTP)          │
│  ├─ Skill Verification                  │
│  ├─ Matching Algorithm                  │
│  ├─ Coin Calculation                    │
│  ├─ Real-time Chat (Socket.io)          │
│  └─ Geographic Services                 │
└───────────────┬─────────────────────────┘
                │
                │
┌───────────────▼─────────────────────────┐
│    🗄️ PostgreSQL + PostGIS Database    │
│                                         │
│  ├─ Users & Authentication              │
│  ├─ Skills & Proficiency                │
│  ├─ Neighborhoods (محله‌ها)            │
│  ├─ Transactions & Coin Ledger          │
│  ├─ Ratings & Reviews                   │
│  └─ Disputes & Resolutions              │
└─────────────────────────────────────────┘
```

---

## 🛠️ Tech Stack

### Frontend (Mobile)
- **Flutter 3.x** - Cross-platform framework
- **Dart** - Programming language
- **Provider/Riverpod** - State management
- **Google Maps Flutter** - Geographic display
- **Socket.io Client** - Real-time chat

### Backend
- **Node.js 18+** - Runtime
- **Express.js** - Web framework
- **Socket.io** - Real-time communication
- **JWT** - Authentication
- **Bcrypt** - Password hashing

### Database
- **PostgreSQL 15+** - Main database
- **PostGIS** - Geographic extension
- **Redis** - Caching & sessions

### DevOps
- **Docker** - Containerization
- **Nginx** - Reverse proxy
- **PM2** - Process manager
- **GitHub Actions** - CI/CD

---

## 📁 ساختار پروژه

```
tahaatrko/
│
├── backend/              # Backend (Node.js + Express)
│   ├── src/
│   │   ├── controllers/
│   │   ├── models/
│   │   ├── routes/
│   │   ├── middleware/
│   │   ├── services/
│   │   ├── utils/
│   │   └── config/
│   ├── tests/
│   ├── package.json
│   └── README.md
│
├── mobile/               # Flutter Mobile App
│   ├── lib/
│   │   ├── screens/
│   │   ├── widgets/
│   │   ├── models/
│   │   ├── services/
│   │   ├── providers/
│   │   └── utils/
│   ├── assets/
│   ├── pubspec.yaml
│   └── README.md
│
├── database/            # Database schemas & migrations
│   ├── migrations/
│   ├── seeds/
│   └── schema.sql
│
├── docs/                # Documentation
│   ├── api/
│   ├── architecture/
│   ├── user-stories/
│   └── design/
│
├── assets/              # Shared assets
│   ├── images/
│   ├── icons/
│   └── fonts/
│
├── docker-compose.yml   # Docker setup
└── README.md           # This file
```

---

## 💰 سیستم اقتصادی (سکه مجازی)

### فرمول محاسبه قیمت:
```
Final_Price = (
    40% × Base_Market_Rate +
    30% × Local_Supply_Demand +
    20% × Skill_Level_Multiplier +
    10% × User_Rating
) × Tool_Cost_Factor
```

### سطوح مهارت:
- 🌱 **شاگرد** (Apprentice): ×0.7
- ⚙️ **متوسط** (Intermediate): ×1.0
- 🏆 **استاد** (Master): ×1.3
- 👑 **اُستاد** (Grandmaster): ×1.5

### مثال قیمت‌گذاری (محله نیاوران):
- برنامه‌نویسی: 46 سکه/ساعت
- لوله‌کشی: 28 سکه/ساعت
- آرایشگری: 12 سکه/ساعت
- طراحی گرافیک: 35 سکه/ساعت
- تدریس: 18 سکه/ساعت
- نظافت: 8 سکه/ساعت

---

## 👥 گروه‌های کاربری

### کودکان (6-12 سال)
- مهارت‌های محدود و امن
- کنترل والدین کامل
- رابط کاربری گیمیفای‌شده

### نوجوانان (13-17 سال)
- مهارت‌های متنوع‌تر
- نظارت والدین با آزادی بیشتر
- شبکه‌سازی اجتماعی

### بزرگسالان (18-65 سال)
- دسترسی کامل به تمام ویژگی‌ها
- مهارت‌های حرفه‌ای
- تجارت آزاد

### سالمندان (65+ سال)
- رابط ساده و واضح
- مهارت‌های مناسب سن
- پشتیبانی ویژه

---

## 🗺️ معماری جغرافیایی

```
کشور (Country)
└── شهر (City)
    └── منطقه (District)
        └── محله (Neighborhood)
            └── کاربران (Users)
```

الگوریتم تطبیق:
1. اولویت اول: همان محله
2. اولویت دوم: محله‌های مجاور
3. اولویت سوم: همان منطقه
4. اولویت چهارم: سایر مناطق

---

## 🔐 احراز هویت و امنیت

### فرآیند ثبت‌نام:
1. ✅ شماره موبایل + OTP
2. ✅ احراز هویت ملی (کد ملی)
3. ✅ انتخاب مهارت‌ها
4. ✅ ارسال مدارک/نمونه‌کار
5. ✅ تایید توسط مدیر محلی
6. ✅ شروع با موجودی 0 سکه

### امنیت:
- رمزنگاری end-to-end برای چت
- ذخیره امن رمز عبور (bcrypt)
- محدودیت تعداد تلاش ورود
- لاگ تمام تراکنش‌ها
- سیستم گزارش سوءاستفاده

---

## 🎮 Gamification

- 🏅 نشان‌های دستاورد
- 📊 رتبه‌بندی محله‌ای
- 🎯 چالش‌های هفتگی
- 🌟 امتیاز اعتماد
- 🏆 جوایز فصلی

---

## 📱 صفحات اصلی اپلیکیشن

1. **صفحه ورود/ثبت‌نام**
2. **داشبورد اصلی**
   - موجودی سکه
   - پیشنهادات محلی
   - تهاترهای جاری
3. **جستجوی خدمات**
   - فیلتر براساس مهارت
   - فیلتر جغرافیایی
   - فیلتر براساس رِیت
4. **پروفایل کاربر**
   - مهارت‌ها و سطح
   - رِیت و نظرات
   - تاریخچه تهاتر
5. **درخواست تهاتر**
   - انتخاب خدمت
   - پیشنهاد قیمت
   - مذاکره
6. **چت بلادرنگ**
7. **تاریخچه تراکنش‌ها**
8. **تنظیمات**

---

## 🚀 مراحل توسعه (Phases)

### Phase 1: MVP (3 ماه)
- ✅ ثبت‌نام و احراز هویت
- ✅ سیستم مهارت پایه
- ✅ تطبیق و تهاتر ساده
- ✅ چت پایه
- ✅ تراکنش سکه
- 🎯 فقط بزرگسالان

### Phase 2: توسعه اجتماعی (2 ماه)
- ✅ پشتیبانی نوجوانان + کنترل والدین
- ✅ سیستم رِیت و نظرات
- ✅ حل اختلاف
- ✅ نوتیفیکیشن

### Phase 3: کودکان و سالمندان (2 ماه)
- ✅ رابط کودکان
- ✅ رابط سالمندان
- ✅ مهارت‌های مناسب سن
- ✅ ویژگی‌های دسترس‌پذیری

### Phase 4: Gamification (1 ماه)
- ✅ نشان‌ها و دستاوردها
- ✅ رتبه‌بندی
- ✅ رویدادهای محله‌ای
- ✅ چالش‌ها

---

## 🧪 تست

```bash
# Backend tests
cd backend
npm test

# Mobile tests
cd mobile
flutter test

# Integration tests
npm run test:integration
```

---

## 📦 نصب و اجرا

### پیش‌نیازها:
- Node.js 18+
- PostgreSQL 15+
- Flutter 3.x
- Redis
- Docker (اختیاری)

### راه‌اندازی با Docker:
```bash
docker-compose up -d
```

### راه‌اندازی دستی:

#### Backend:
```bash
cd backend
npm install
cp .env.example .env
# Configure .env
npm run migrate
npm run dev
```

#### Mobile:
```bash
cd mobile
flutter pub get
flutter run
```

---

## 📊 مدل دیتابیس (خلاصه)

### جداول اصلی:
- `users` - کاربران
- `skills` - مهارت‌ها
- `user_skills` - مهارت‌های هر کاربر
- `neighborhoods` - محله‌ها
- `transactions` - تراکنش‌های سکه
- `swaps` - تهاترهای انجام‌شده
- `ratings` - رِیت و نظرات
- `disputes` - اختلافات
- `messages` - پیام‌های چت

---

## 🤝 مشارکت

این پروژه Open Source نیست و در حال توسعه اولیه است.

---

## 📄 لایسنس

Proprietary - All rights reserved

---

## 👨‍💻 توسعه‌دهندگان

- **تئوری و استراتژی**: تیم محصول
- **پیاده‌سازی فنی**: تیم توسعه

---

## 📞 تماس

- وب‌سایت: (در دست ساخت)
- ایمیل: (در دست ساخت)

---

**ساخته شده با ❤️ برای جامعه ایران**
