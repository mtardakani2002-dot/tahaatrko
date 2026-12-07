# تهاترکو Backend API

Node.js/Express REST API برای پلتفرم تبادل مهارت‌های محلی تهاترکو.

## شروع سریع

### پیش‌نیازها
- Node.js 18+
- PostgreSQL 15+
- Redis (اختیاری)

### نصب و راه‌اندازی

```bash
# نصب dependencies
npm install

# تنظیم متغیرهای محیطی
cp .env.example .env
# ویرایش .env با credentials واقعی

# اجرای سرور در حالت توسعه
npm run dev

# ساخت برای production
npm run build
npm start
```

## ساختار پروژه

```
backend/
├── src/
│   ├── config/          # تنظیمات (database, logger)
│   ├── middleware/      # Express middleware
│   ├── routes/          # API routes
│   ├── controllers/      # Request handlers
│   ├── services/        # Business logic
│   ├── types/           # TypeScript definitions
│   ├── app.ts           # Express app setup
│   └── server.ts        # Entry point
├── dist/                # Compiled JavaScript
├── package.json
└── tsconfig.json
```

## API Endpoints

### Authentication (`/api/v1/auth`)

#### درخواست OTP
```
POST /api/v1/auth/request-otp
Content-Type: application/json

{
  "mobileNumber": "09123456789"
}
```

#### تایید OTP و ورود
```
POST /api/v1/auth/verify-otp
Content-Type: application/json

{
  "mobileNumber": "09123456789",
  "otp": "123456",
  "firstName": "علی",
  "lastName": "احمدی",
  "nationalId": "0012345678",
  "birthDate": "1990-01-15"
}
```

#### تایید شناسنامه
```
POST /api/v1/auth/verify-national-id
Authorization: Bearer <token>
Content-Type: application/json

{
  "documentUrl": "https://example.com/doc.jpg"
}
```

### Users (`/api/v1/users`)

#### دریافت پروفایل
```
GET /api/v1/users/profile
Authorization: Bearer <token>
```

#### به‌روزرسانی پروفایل
```
PUT /api/v1/users/profile
Authorization: Bearer <token>
Content-Type: application/json

{
  "firstName": "علی",
  "lastName": "احمدی",
  "bio": "برنامه‌نویس و معلم",
  "gender": "male",
  "neighborhoodId": "uuid"
}
```

#### دریافت مهارت‌های کاربر
```
GET /api/v1/users/skills
Authorization: Bearer <token>
```

#### افزودن مهارت
```
POST /api/v1/users/skills
Authorization: Bearer <token>
Content-Type: application/json

{
  "skillId": "uuid",
  "proficiencyLevel": "intermediate",
  "description": "5 سال تجربه",
  "portfolioUrl": "https://example.com/portfolio"
}
```

**Proficiency Levels:**
- `apprentice` (شاگرد) - ×0.7 multiplier
- `intermediate` (متوسط) - ×1.0 multiplier
- `master` (استاد) - ×1.3 multiplier
- `grandmaster` (اُستاد) - ×1.5 multiplier

#### دریافت موجودی سکه
```
GET /api/v1/users/balance
Authorization: Bearer <token>
```

#### دریافت تاریخچه تراکنش‌ها
```
GET /api/v1/users/transactions?page=1&limit=20
Authorization: Bearer <token>
```

#### جستجوی فروشندگان نزدیک
```
GET /api/v1/users/nearby-providers?skillId=uuid&maxDistance=5&limit=20
Authorization: Bearer <token>
```

#### دریافت کاربران محله
```
GET /api/v1/users/neighborhood?page=1&limit=20
Authorization: Bearer <token>
```

### Skills (`/api/v1/skills`)

#### دریافت دسته‌بندی‌های مهارت
```
GET /api/v1/skills/categories
```

#### دریافت تمام مهارت‌ها
```
GET /api/v1/skills?categoryId=uuid
```

#### جستجوی مهارت‌ها
```
GET /api/v1/skills/search?q=برنامه&limit=20
```

#### جزئیات مهارت
```
GET /api/v1/skills/:skillId
```

#### بهترین فروشندگان برای یک مهارت
```
GET /api/v1/skills/:skillId/providers?limit=10
Authorization: Bearer <token>
```

#### قیمت‌گذاری محله
```
GET /api/v1/skills/neighborhood/pricing
Authorization: Bearer <token>
```

#### توصیه‌های مهارت
```
GET /api/v1/skills/recommendations/for-user?limit=10
Authorization: Bearer <token>
```

### Swaps (`/api/v1/swaps`)

#### ایجاد پیشنهاد تبادل
```
POST /api/v1/swaps
Authorization: Bearer <token>
Content-Type: application/json

{
  "providerId": "uuid",
  "skillId": "uuid",
  "hours": 2,
  "description": "نیاز به کمک برای یادگیری Python",
  "proposedRate": 20
}
```

#### قبول پیشنهاد
```
POST /api/v1/swaps/:swapId/accept
Authorization: Bearer <token>
```

#### رد پیشنهاد
```
POST /api/v1/swaps/:swapId/reject
Authorization: Bearer <token>
Content-Type: application/json

{
  "reason": "تاریخ تضارع دارد"
}
```

#### تکمیل تبادل
```
POST /api/v1/swaps/:swapId/complete
Authorization: Bearer <token>
```

#### تاریخچه تبادل‌ها
```
GET /api/v1/swaps/history?page=1&limit=20
Authorization: Bearer <token>
```

#### تبادل‌های در انتظار
```
GET /api/v1/swaps/pending
Authorization: Bearer <token>
```

#### پیشنهاد نرخ جایگزین
```
POST /api/v1/swaps/:swapId/rate
Authorization: Bearer <token>
Content-Type: application/json

{
  "rate": 25
}
```

#### محاسبه نرخ
```
GET /api/v1/swaps/calculate-rate?skillId=uuid&providerId=uuid&hours=2
Authorization: Bearer <token>
```

### Ratings (`/api/v1/ratings`)

#### ثبت امتیاز
```
POST /api/v1/ratings
Authorization: Bearer <token>
Content-Type: application/json

{
  "swapId": "uuid",
  "ratedUserId": "uuid",
  "rating": 5,
  "comment": "خدمات بسیار خوب",
  "skillId": "uuid"
}
```

#### امتیازات کاربر
```
GET /api/v1/ratings/user/:userId?page=1&limit=20
```

#### امتیازات برای مهارت خاص
```
GET /api/v1/ratings/skill/:userId/:skillId?limit=10
```

#### توزیع امتیازات
```
GET /api/v1/ratings/distribution/:userId
```

## Coin Economy

### فرمول محاسبه نرخ

```
hourlyRate = (baseRate × proficiencyMultiplier × toolMultiplier) × (1 + demandFactor) × ratingMultiplier

totalCoins = hourlyRate × hours
```

**مثال:**
- مهارت: برنامه‌نویسی (baseRate: 50)
- سطح ماهری: متوسط (×1.0)
- ضریب ابزار: ×1.20
- فاکتور تقاضا: 0.1 (+10%)
- امتیاز: 4.5/5 (×1.26)

```
hourlyRate = (50 × 1.0 × 1.20) × 1.1 × 1.26 = 83
totalCoins = 83 × 2 hours = 166
```

### موجودی منفی

کاربران می‌توانند تا -100 سکه مدیون باشند (قابل تنظیم). این سکه‌ها از طریق تبادل‌های آینده بازپرداخت می‌شوند.

## خطاها

تمام پاسخ‌های خطا در قالب زیر هستند:

```json
{
  "success": false,
  "error": "توضیح خطا",
  "timestamp": "2024-01-15T10:30:00Z"
}
```

**کدهای وضعیت رایج:**
- `400` - Bad Request
- `401` - Unauthorized
- `403` - Forbidden
- `404` - Not Found
- `409` - Conflict (مثل امتیاز دوتایی)
- `500` - Server Error

## متغیرهای محیطی

[نگاه کنید به `.env.example`]

## توسعه

### Database Management

```bash
# اجرای migrations درانتظار (pending)
npm run migrate:up

# بررسی وضعیت migrations
npm run migrate:status

# برگردندگی migrations (1 مرحله)
npm run migrate:down

# برگردندگی چندین مرحله
npm run migrate:down 3

# seed کردن دیتابیس با داده‌های نمونه
npm run seed

# پاک‌سازی تمام داده‌ها
npm run seed:clear

# refresh کامل دیتابیس (پاک‌سازی + migrations + seed)
npm run seed:refresh
```

### اجرای کد پس‌زمینه با Hot Reload

```bash
npm run dev
```

### بررسی کد (Linting)

```bash
npm run lint
```

### اجرای تست‌ها

```bash
npm run test
```

## File Upload

### پیکربندی

پوشه آپ‌لود: `backend/uploads/`
حد حجم فایل‌ها:
- Avatar: 5MB
- ID Document: 10MB
- Portfolio: 50MB (حداکثر 10 فایل)

### مهارت‌های پشتیبانی‌شده

**Avatar:**
- JPEG, PNG, WebP

**ID Document:**
- JPEG, PNG, PDF

**Portfolio:**
- JPEG, PNG, WebP, PDF, MP4

## Input Validation

تمام POST/PUT endpoints دارای validation اجباری هستند:

- **موبایل:** شماره ایرانی معتبر (09xxxxxxxxx)
- **شناسه ملی:** 10 رقمی
- **نام:** 2-50 حرف
- **توضیح:** 10-500 حرف
- **امتیاز:** 1-5
- **صفحه‌بندی:** page ≥ 1، limit 1-100

### Response Validation Error

```json
{
  "success": false,
  "message": "Validation error",
  "errors": [
    {
      "field": "mobile_number",
      "message": "Invalid Iranian mobile number"
    }
  ]
}
```

## Real-time Features

### Socket.io Events

**Connect:**
```javascript
socket.emit('authenticate', { token: 'jwt_token' });
```

**Conversation Events:**
```javascript
// Join conversation room
socket.emit('join_conversation', { conversationId: 'uuid' });

// Send message
socket.emit('send_message', { conversationId: 'uuid', content: 'text' });

// Typing indicator
socket.emit('typing', { conversationId: 'uuid', isTyping: true });
```

**Notifications:**
```javascript
// Listen for notifications
socket.on('notification', (notification) => {
  console.log('New notification:', notification);
});

// Listen for unread count
socket.on('unread_count', (count) => {
  console.log('Unread:', count);
});
```

## Notifications API

### اطلاع‌رسانی‌های پشتیبانی‌شده

- `swap_proposal` - پیشنهاد تبادل جدید
- `swap_accepted` - تبادل پذیرفته‌شده
- `swap_rejected` - تبادل رد شده
- `swap_completed` - تبادل تکمیل‌شده
- `rating_received` - امتیاز دریافت شده
- `message_received` - پیام جدید
- `dispute_opened` - درخواست اختلاف جدید
- `dispute_resolved` - درخواست اختلاف حل‌شده
- `badge_earned` - نشان جدید کسب‌شده
- `skill_verified` - مهارت تایید شده

### Endpoints

```
GET    /api/v1/notifications              # لیست اطلاع‌رسانی‌ها
GET    /api/v1/notifications/unread/count # تعداد خوانده‌نشده
PUT    /api/v1/notifications/:id/read     # خواندن اطلاع
PUT    /api/v1/notifications/read-all     # خواندن همه
DELETE /api/v1/notifications/:id          # حذف اطلاع
DELETE /api/v1/notifications              # حذف همه
```

## ترتیب Routing

توجه: در `routes/swaps.ts`، مسیر `/swaps/history` را قبل از `/swaps/:swapId/accept` تعریف کنید تا `:swapId` route از آن تقدم نگیرد.

## لایسنس

MIT
