# فاز ۴: گردش‌های تبدیل (Swap Workflow)

## هدف
ایجاد UI کامل برای جریان تبدیل مهارت‌ها: از ایجاد پیشنهاد، مدیریت تبدیل فعال، تا ثبت نظر و مشاهده تاریخچه.

## زمان‌بندی
- **روز 15-21** (7 روز)
- **روز 14 جاری**: شروع فاز ۴

## تحویل‌ها (۴ صفحه)

### 1. CreateSwapScreen
**مسئولیت**: ایجاد پیشنهاد تبدیل مهارت
**خط کد**: ~380 خط

#### ویژگی‌ها:
- ✅ نمایش مهارت پیش‌انتخاب‌شده (از SkillDetailScreen)
- ✅ نمایش اطلاعات ارائه‌دهنده (نام، امتیاز، تصدیق‌ها)
- ✅ ورودی مدت زمان (ساعات) با slider یا text input
- ✅ محاسبه خودکار قیمت بر اساس:
  - نرخ پایه مهارت
  - ضریب تخصص (شاگرد ×0.7 → متوسط ×1.0 → استاد ×1.3 → استادکار ×1.5)
  - عامل تقاضا محلی
  - ضریب امتیاز کاربر
  - هزینه ابزار/مواد
- ✅ نمایش هزینه کل (سکه) + توضیح فرمول
- ✅ ورودی اختیاری توضیحات/یادداشت‌ها
- ✅ گزینه "مهارت در ازای مهارت" (optional swap-back skill selection)
- ✅ دکمه‌های عمل:
  - "ارسال پیشنهاد" → تماس API + نمایش پیام موفقیت + بازگشت به home
  - "لغو" → بازگشت
- ✅ حالت‌های بارگیری، خطا، اعتبارسنجی
- ✅ محلی‌سازی فارسی کامل + RTL

**API Endpoints**:
- `GET /api/v1/swaps/calculate-rate?skillId=X&providerId=Y&hours=Z`
- `POST /api/v1/swaps` (create proposal)

**Repository Methods**:
- `SwapsRepository.calculateRate(skillId, providerId, hours)`
- `SwapsRepository.createSwapProposal(providerId, skillId, hours, description, proposedRate)`

---

### 2. SwapDetailScreen
**مسئولیت**: مشاهده و مدیریت یک تبدیل فعال
**خط کد**: ~420 خط

#### ویژگی‌ها:
- ✅ نمایش اطلاعات تبدیل:
  - مهارت درخواست‌شده (نام، ارائه‌دهنده، قیمت، مدت)
  - مهارت در ازای مهارت (اگر موجود)
  - توضیحات و یادداشت‌ها
  - وضعیت (pending, active, completed, rejected)
- ✅ نمایش اطلاعات طرفین:
  - ارائه‌دهنده (آواتار، نام، امتیاز، تصدیق)
  - درخواست‌کننده (اگر شما ارائه‌دهنده‌ای)
- ✅ خط‌زمانی فعالیت‌ها:
  - تاریخ ایجاد → "pending"
  - تاریخ قبول → "active"
  - تاریخ تکمیل → "completed"
- ✅ گردش کاری وضعیت:
  - **اگر pending و شما provider**: دکمه‌های "قبول" / "رد"
  - **اگر active و شما provider**: دکمه "تکمیل شد"
  - **اگر active**: دکمه "لغو تبدیل" (با تأیید)
  - **اگر completed**: دکمه "نوشتن نظر" (اگر هنوز نظر ندادید)
- ✅ پشتیبانی آپلود تصویر (عکس اثبات):
  - انتخاب از گالری یا عکاسی
  - نمایش تصویر در جزئیات
  - آپلود هنگام تکمیل
- ✅ بخش نظرات (اگر موجود):
  - نمایش نظرات موجود (نرخ ستاره، متن، تاریخ)
  - فرم پاسخ (اگر نظر درافت‌شده)
- ✅ دکمه‌های اضافی:
  - "تماس" → Intent.CALL یا WhatsApp/Telegram
  - "چت" → Phase 5
  - "گزارش مشکل" → Dispute System
- ✅ حالت‌های بارگیری، خطا، پیدا نشدن
- ✅ محلی‌سازی فارسی + RTL

**API Endpoints**:
- `GET /api/v1/swaps/:swapId` (get detail)
- `POST /api/v1/swaps/:swapId/accept`
- `POST /api/v1/swaps/:swapId/reject` (body: reason)
- `POST /api/v1/swaps/:swapId/complete`
- `POST /api/v1/swaps/:swapId/cancel` (if endpoint exists)

**Repository Methods**:
- `SwapsRepository.getSwapDetail(swapId)`
- `SwapsRepository.acceptSwap(swapId)`
- `SwapsRepository.rejectSwap(swapId, reason)`
- `SwapsRepository.completeSwap(swapId)`

---

### 3. RatingScreen
**مسئولیت**: ثبت نظر و ارزیابی پس از تبدیل
**خط کد**: ~300 خط

#### ویژگی‌ها:
- ✅ نمایش اطلاعات تبدیل (خلاصه):
  - مهارت + ارائه‌دهنده
  - تاریخ تکمیل
  - هزینه نهایی
- ✅ بخش امتیاز‌دهی:
  - 5 ستاره قابل انتخاب (1-5)
  - نمایش برچسب امتیاز (عالی، خوب، متوسط، ضعیف، بسیار ضعیف)
  - رنگ‌کدی تغذیه‌بخش
- ✅ بخش نظر:
  - فیلد متن برای نظر تفصیلی (optional، حداکثر 500 کاراکتر)
  - شمارنده کاراکتر
  - نگاه‌کنندگان برای مشترک‌ها (نویسندگی برای نظر عمومی)
- ✅ نمایش اختیارات برچسب (optional):
  - "کار به موقع" ✓
  - "پیشنهادی" ✓
  - "رفتار مناسب" ✓
  - "توضیح کامل" ✓
- ✅ دکمه‌های عمل:
  - "ثبت نظر" → تماس API + نمایش پیام موفقیت + بازگشت
  - "نه اکنون" → بازگشت بدون ثبت
- ✅ حالت‌های بارگیری، خطا
- ✅ محلی‌سازی فارسی + RTL

**API Endpoints**:
- `POST /api/v1/ratings` (create rating)
- `GET /api/v1/ratings/:swapId` (get existing rating if any)

**Repository Methods**:
- `RatingsRepository.submitRating(swapId, rating, comment, tags)`
- `RatingsRepository.getSwapRating(swapId)`

---

### 4. SwapHistoryScreen
**مسئولیت**: مشاهده تاریخچه تبدیل‌های کاربر
**خط کد**: ~350 خط

#### ویژگی‌ها:
- ✅ نمایش فهرست تبدیل‌ها (paginated):
  - کارتی برای هر تبدیل:
    - نام مهارت + دسته‌بندی
    - نام طرف مقابل (ارائه‌دهنده یا درخواست‌کننده)
    - وضعیت (pending, active, completed, rejected, cancelled)
    - تاریخ ایجاد
    - مبلغ نهایی (سکه)
    - امتیاز (اگر نظر ثبت شده)
- ✅ فیلتر‌ها:
  - وضعیت (همه، pending، active، completed، rejected، cancelled)
  - نوع (تبدیل‌های داده‌شده، تبدیل‌های دریافت‌شده)
  - بازه زمانی (این ماه، این سال، همه)
- ✅ مرتب‌سازی:
  - جدیدترین اول (default)
  - قدیمی‌ترین اول
  - بیشترین سکه
  - کمترین سکه
- ✅ جستجو:
  - نام مهارت
  - نام طرف مقابل
- ✅ Infinite scroll pagination (10 مورد در هر صفحه)
- ✅ کلیک کارت → SwapDetailScreen
- ✅ حالت‌های خالی، بارگیری، خطا
- ✅ محلی‌سازی فارسی + RTL

**API Endpoints**:
- `GET /api/v1/swaps/history?page=X&limit=Y&status=Z&sort=W`

**Repository Methods**:
- `SwapsRepository.getSwapHistory(page, limit, filters, sort)`

---

## تغییرات Router

### مسیرهای جدید:
```dart
// Phase 4: Swap Workflow
'/swaps/create' → CreateSwapScreen
'/swaps/:id' → SwapDetailScreen  
'/swaps/:id/rate' → RatingScreen
'/swaps/history' → SwapHistoryScreen
'/swaps/pending' → SwapListScreen (placeholder for pending notifications)
```

### تعدیل‌ها:
- اضافه کردن import‌های جدید صفحات
- به‌روزرسانی redirect logic برای حفاظت مسیرها
- اضافه کردن pathParameters برای swapId

---

## تغییرات Repository

### SwapsRepository (جدید):
```dart
// Get swap detail
Future<SwapDetail> getSwapDetail(String swapId)

// Get swap history (paginated, filtered, sorted)
Future<PaginatedResponse<Swap>> getSwapHistory({
  int page = 1,
  int limit = 10,
  String? status,
  String? type,
  String? sort,
  String? search,
})

// Get pending swaps
Future<List<Swap>> getPendingSwaps()

// Calculate rate
Future<double> calculateRate(String skillId, String providerId, int hours)

// Create swap proposal
Future<Swap> createSwapProposal({
  required String providerId,
  required String skillId,
  required int hours,
  required double proposedRate,
  String? description,
})

// Accept swap
Future<Swap> acceptSwap(String swapId)

// Reject swap
Future<Swap> rejectSwap(String swapId, {String? reason})

// Complete swap
Future<Swap> completeSwap(String swapId)
```

### RatingsRepository (جدید):
```dart
// Submit rating
Future<Rating> submitRating({
  required String swapId,
  required int rating,
  String? comment,
  List<String>? tags,
})

// Get swap rating
Future<Rating?> getSwapRating(String swapId)
```

---

## تغییرات Localization

### رشته‌های جدید (40+ رشته):
- عناوین صفحات (CreateSwap, SwapDetail, Rating, History)
- تعریفات فیلتر و مرتب‌سازی
- پیام‌های وضعیت (pending, active, completed, rejected, cancelled)
- سازوکار امتیاز‌دهی و نظر
- پیام‌های خطا و موفقیت
- CTA و برچسب‌ها

---

## ترتیب پیاده‌سازی

### روز ۱۵ (ساختار + CreateSwapScreen):
1. ایجاد فایل‌های صفحه
2. ایجاد SwapsRepository و RatingsRepository
3. ایجاد Riverpod providers
4. اضافه کردن محلی‌سازی
5. بناء CreateSwapScreen
6. اضافه کردن مسیر router

### روز ۱۶-۱۷ (SwapDetailScreen):
1. بناء SwapDetailScreen
2. تلفیق قبول/رد/تکمیل کردن
3. تلفیق بخش نظرات
4. تست E2E

### روز ۱۸-۱۹ (RatingScreen + SwapHistoryScreen):
1. بناء RatingScreen
2. بناء SwapHistoryScreen
3. تلفیق جستجو و فیلتر
4. تست E2E

### روز ۲۰-۲۱ (پالیش و تست):
1. اصلاح باگ‌ها
2. بهینه‌سازی عملکرد
3. تست دستی کامل
4. بازبینی کد و documentation

---

## معیارهای قبول

✅ تمام ۴ صفحه کار می‌کند
✅ تمام Endpoints API تست شد
✅ فیلترها و جستجو کار می‌کند
✅ محلی‌سازی فارسی کامل
✅ RTL responsive تمام صفحات
✅ حالت‌های بارگیری/خطا مناسب
✅ نقاط لمس ≥48px
✅ ناوبری ایمن
✅ تاریخچه تبدیل‌ها صحیح

---

## خطر‌ها و خطط‌های طوارئ

### خطر: تکالیف پیچیده امتیاز‌دهی
**خطه**: شروع ساده‌تر (ستاره + نظر)، سپس برچسب‌ها در Phase 5

### خطر: Endpoints موجود نیست
**خطه**: بررسی backend، اضافه کردن endpoints اگر لازم

### خطر: تست منابع API
**خطه**: mock server یا استفاده از seed data

---

## فایل‌های جدید/تعدیل شده

### جدید:
- `lib/screens/swaps/create_swap_screen.dart`
- `lib/screens/swaps/swap_detail_screen.dart`
- `lib/screens/swaps/rating_screen.dart`
- `lib/screens/swaps/swap_history_screen.dart`

### تعدیل شده:
- `lib/services/repositories.dart` (+SwapsRepository, +RatingsRepository)
- `lib/providers/app_providers.dart` (+swap providers)
- `lib/config/router/app_router.dart` (+4 مسیر)
- `lib/config/localization/localization.dart` (+40 رشته)

---

**وضعیت**: آماده شروع فاز ۴ ✅
**روز**: ۱۵ از ۳۵
**بافر**: ۳-۴ روز
