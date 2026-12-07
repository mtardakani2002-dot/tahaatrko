# روز ۲۶-۳۵: Post-Launch Monitoring و Phase 5 Planning

**هدف**: نظارت روی MVP, جمع‌آوری فیدبک کاربران, برنامه‌ریزی Phase 5
**مهلت**: روز ۳۵
**وضعیت**: 🔵 منتظر شروع

---

## 📊 مرحله ۱: Production Monitoring (روز ۲۶-۲۸)

### ۱-الف: Daily Health Checks

**روزانه صبح ۸:۰۰ AM:**

```bash
#!/bin/bash
# daily-health-check.sh

echo "=== Backend Health ==="
curl -s https://api.tahaatrko.ir/health | jq .

echo "=== Database Connection ==="
psql -U prod_user -d tahaatrko_prod -c \
  "SELECT 'Connection OK' as status;"

echo "=== PM2 Status ==="
pm2 status

echo "=== Disk Usage ==="
df -h | grep -E "sda|root"

echo "=== Recent Errors ==="
pm2 logs tahaatrko-backend --lines 20 | grep -i error

echo "=== User Count ==="
psql -U prod_user -d tahaatrko_prod -c \
  "SELECT COUNT(*) as active_users FROM users WHERE created_at > NOW() - INTERVAL '24 hours';"

echo "=== Swap Count (24h) ==="
psql -U prod_user -d tahaatrko_prod -c \
  "SELECT COUNT(*) as swaps_24h FROM swaps WHERE created_at > NOW() - INTERVAL '24 hours';"

echo "=== Commission Revenue (24h) ==="
psql -U prod_user -d tahaatrko_prod -c \
  "SELECT COALESCE(SUM(amount), 0) as commission_24h FROM transactions 
   WHERE receiver_id = (SELECT id FROM users WHERE phone = 'app-creator') 
   AND created_at > NOW() - INTERVAL '24 hours';"
```

**چک‌لیست:**
- [ ] Backend healthy
- [ ] Database responsive
- [ ] PM2 running
- [ ] Disk usage < 80%
- [ ] No critical errors
- [ ] User growth monitoring

---

### ۱-ب: Performance Tracking

```sql
-- ۱. API Response Times
SELECT 
  endpoint,
  AVG(response_time_ms) as avg_ms,
  MAX(response_time_ms) as max_ms,
  COUNT(*) as requests
FROM api_logs
WHERE created_at > NOW() - INTERVAL '24 hours'
GROUP BY endpoint
ORDER BY avg_ms DESC;

-- ۲. Error Tracking
SELECT 
  status_code,
  COUNT(*) as count,
  COUNT(FILTER WHERE error_message IS NOT NULL) as errors
FROM api_logs
WHERE created_at > NOW() - INTERVAL '24 hours'
GROUP BY status_code
ORDER BY count DESC;

-- ۳. Database Query Performance
SELECT 
  query,
  calls,
  total_time,
  mean_time,
  max_time
FROM pg_stat_statements
WHERE mean_time > 100  -- slow queries
ORDER BY mean_time DESC
LIMIT 10;
```

**نتایج انتظار:**
```
✓ API avg response: < 500ms
✓ Error rate: < 0.5%
✓ Slow queries: < 5
```

---

### ۱-ج: User Experience Tracking

```bash
# ۱. App Crashes
# Firebase Crashlytics / Sentry
# Check daily crash reports

# ۲. Screen Load Times
# Monitor from analytics
# Target: < 2 seconds per screen

# ۳. API Success Rate
# Track 4xx/5xx responses
# Target: > 99.5% success

# ۴. Transaction Completion
# Track swaps from create → rating
# Target: > 85% completion rate
```

**چک‌لیست:**
- [ ] No crash spikes
- [ ] Screen loads acceptable
- [ ] API success > 99.5%
- [ ] Transaction completion > 85%

---

## 🎯 مرحले ۲: User Feedback Collection (روز ۲۶-۲۹)

### ۲-الف: In-App Feedback

```dart
// Add to HomeScreen
// Feedback button collection

class FeedbackService {
  Future<void> submitFeedback({
    required String category,  // bug, feature, ui, other
    required String message,
    required int rating,       // 1-5 stars
  }) async {
    await apiClient.post('/api/v1/feedback', body: {
      'category': category,
      'message': message,
      'rating': rating,
      'userId': currentUser.id,
      'appVersion': appVersion,
      'deviceInfo': deviceInfo,
    });
  }
}
```

**گردآوری فیدبک:**
- [ ] Database table: `user_feedback`
- [ ] In-app button: HomeScreen
- [ ] Dashboard view feedback

**نمونه سوالات:**
```
1. چقدر راضی از تهاترکو هستید؟ (1-5)
   ☆ ☆ ☆ ☆ ☆

2. دسته مشکل (اختیاری):
   [ ] Bug
   [ ] Feature Request
   [ ] UI/UX
   [ ] دیگر

3. توضیح:
   [text field]

4. ایمیل برای پی‌گیری (اختیاری):
   [email field]
```

---

### ۲-ب: Survey & Analytics

```bash
# ۱. Survey Distribution
# - In-app popup (1 per week per user)
# - Email to inactive users
# - Telegram channel

# ۲. Key Questions
# - Easiest feature?
# - Hardest feature?
# - Would recommend? (NPS)
# - What's missing?
# - Pricing fair?

# ۳. Analytics Events
firebase_analytics.logEvent(
  name: 'swap_created',
  parameters: {
    'skill_category': skillCategory,
    'amount': swapAmount,
    'duration_hours': duration,
  }
);

firebase_analytics.logEvent(
  name: 'swap_completed',
  parameters: {
    'swap_id': swapId,
    'rating': rating,
    'completion_time_minutes': duration,
  }
);
```

---

### ۲-ج: Social Media Monitoring

```bash
# ۱. Telegram Channel
# Monitor @tahaatrko_feedback

# ۲. Twitter/X Mentions
# Search: تهاترکو, #تهاترکو

# ۳. Comment Sections
# Review comments on stores

# ۴. Manual Outreach
# 1 weekly check-in with users
```

---

## 📈 مرحله ۳: Metrics Dashboard (روز ۲۶-۲۸)

### ۳-الف: Key Metrics

```
┌─────────────────────────────────────────────┐
│          تهاترکو - Live Metrics              │
├─────────────────────────────────────────────┤
│                                               │
│  📊 Users                                     │
│    Total: [COUNT]                             │
│    Active (24h): [COUNT]                      │
│    Growth: +[%] vs yesterday                 │
│                                               │
│  💱 Transactions                              │
│    Today: [COUNT]                             │
│    Volume: [SUM] coins                        │
│    Success Rate: [%]                          │
│                                               │
│  💰 Platform Revenue                          │
│    Today: [SUM] coins (5% fee)               │
│    Total: [SUM] coins                         │
│                                               │
│  ⭐ Ratings                                   │
│    Avg: [AVG]/5.0                            │
│    Count: [COUNT]                             │
│                                               │
│  ⚡ Performance                                │
│    API Response: [AVG]ms                      │
│    Error Rate: [%]                            │
│    Uptime: [%]                                │
│                                               │
└─────────────────────────────────────────────┘
```

**SQL Queries:**

```sql
-- ۱. Daily Active Users
SELECT 
  DATE(created_at) as day,
  COUNT(DISTINCT user_id) as dau
FROM user_sessions
WHERE created_at > NOW() - INTERVAL '30 days'
GROUP BY DATE(created_at)
ORDER BY day DESC;

-- ۲. Transaction Volume
SELECT 
  DATE(created_at) as day,
  COUNT(*) as count,
  SUM(amount) as volume
FROM transactions
WHERE created_at > NOW() - INTERVAL '30 days'
GROUP BY DATE(created_at)
ORDER BY day DESC;

-- ۳. Platform Commission
SELECT 
  DATE(created_at) as day,
  SUM(amount) as commission
FROM transactions
WHERE receiver_id = (SELECT id FROM users WHERE phone = 'app-creator')
  AND created_at > NOW() - INTERVAL '30 days'
GROUP BY DATE(created_at)
ORDER BY day DESC;

-- ۴. Average Rating
SELECT 
  DATE(created_at) as day,
  AVG(rating) as avg_rating,
  COUNT(*) as count
FROM ratings
WHERE created_at > NOW() - INTERVAL '30 days'
GROUP BY DATE(created_at)
ORDER BY day DESC;
```

---

### ۳-ب: Grafana Dashboard

```bash
# ۱. Setup Grafana
docker run -d -p 3001:3000 grafana/grafana

# ۲. Add Data Source: PostgreSQL
# - Connection: prod_user@localhost:5432/tahaatrko_prod
# - Database: tahaatrko_prod

# ۳. Create Dashboards
# - Users (DAU, MAU, Retention)
# - Transactions (Daily Volume, Revenue)
# - Performance (API latency, errors)
# - System (CPU, Memory, Disk)

# ۴. Set Alerts
# - API response > 1s
# - Error rate > 1%
# - Disk usage > 85%
# - Uptime < 99%
```

---

## 🔧 مرحله ۴: Issue Resolution (روز ۲۶-۲۹)

### ۴-الف: Issue Triage

```bash
# ۱. Issue Severity
# 🔴 P0: System down / data loss
# 🟠 P1: Feature broken / critical bug
# 🟡 P2: Feature degraded / moderate bug
# 🟢 P3: Minor / cosmetic

# ۲. Response Times
# P0: < 15 min (on-call)
# P1: < 1 hour
# P2: < 4 hours
# P3: < 1 day

# ۳. Issue Log
# File: issues.md
# Template:
# - ID: YYYY-MM-DD-HH-MM
# - Severity: P0-P3
# - Description: [brief]
# - Status: Open/In Progress/Resolved
# - Resolution: [brief]
# - Time to resolve: [duration]
```

---

### ۴-ب: Common Issues & Fixes

```
### Issue: OTP not received
**Fix:**
1. Check SMS provider logs
2. Verify phone format
3. Check OTP table in DB
4. Test with known phone

### Issue: API timeout
**Fix:**
1. Check database connections
2. Monitor CPU/Memory
3. Review slow queries
4. Scale if needed

### Issue: App crashes on login
**Fix:**
1. Clear app cache
2. Check token storage
3. Verify API response format
4. Check for null pointers

### Issue: Commission not calculated
**Fix:**
1. Verify system user exists
2. Check transaction logic
3. Review swap completion flow
4. Manual audit of balances
```

---

## 📱 مرحله ۵: User Support (روز ۲۶-۳۵)

### ۵-الف: Support Channels

```
📧 Email: support@tahaatrko.ir
💬 Telegram: @tahaatrko_support
📞 Phone: +98-XXX-XXX-XXXX (business hours)
💻 Web: tahaatrko.ir/support
```

**Support Team Rotation:**
```
Day 1-2: Developer A
Day 3-4: Developer B
Day 5-6: Developer C
Day 7: Rest + Knowledge share
```

**Response Time SLA:**
- Critical (P0): 15 min
- High (P1): 1 hour
- Medium (P2): 4 hours
- Low (P3): 24 hours

---

### ۵-ب: FAQ Document

```markdown
# تهاترکو - متن‌های پاسخ شناختی

## احراز هویت
**Q: چرا OTP نمی‌رسد؟**
A: 1. شماره درست وارد کنید
   2. انتظار ۳۰ ثانیه
   3. دوباره بفرستید اگر منقضی شد
   4. تماس ما با support

**Q: چطور رمز خود را تغییر بدهم؟**
A: Profile > Security > Change Password

## تبادل
**Q: چطور تبادل ایجاد کنم؟**
A: 1. Home > New Swap
   2. مهارت مورد نیاز انتخاب کنید
   3. مدت زمان تعیین کنید
   4. فراهم‌کننده انتخاب کنید
   5. تایید و درخواست

**Q: نرخ چطور محاسبه می‌شود؟**
A: 40% بازار + 30% تقاضا + 20% تخصص + 10% امتیاز

## سکه
**Q: چطور سکه بیشتری دریافت کنم؟**
A: 1. مهارت‌های خود ارائه دهید
   2. تبادل‌های خود تکمیل کنید
   3. رتبه‌بندی از مشتریان دریافت کنید

**Q: آیا می‌توانم تراز منفی داشته باشم؟**
A: بله، تا -۱۰۰ سکه
```

---

## 🎯 مرحله ۶: Phase 5 Planning (روز ۲۹-۳۵)

### ۶-الف: Phase 5 Scope

**Phase 5: Advanced Features (10 weeks)**

```
Feature: Real-time Chat
├─ ChatScreen (۱ صفحه)
├─ Message management
├─ File sharing
├─ Read receipts
├─ Typing indicators
└─ Notifications

Feature: Dispute Resolution
├─ Dispute creation
├─ Mediation workflow
├─ Admin dashboard
└─ Appeal process

Feature: Advanced Search
├─ Location-based search
├─ Skill level filters
├─ Price range filters
└─ Availability calendar

Feature: Payments (Optional)
├─ Optional coin purchase
├─ In-app store (نهایی)
├─ Payment gateway (Stripe/PayPal)
└─ Transaction history

Feature: Reputation System
├─ Badge system
├─ Skill verification
├─ Community voting
└─ Leaderboard

Feature: Analytics
├─ User dashboard
├─ Transaction history
├─ Skill demand analysis
└─ Personal statistics
```

---

### ۶-ب: Performance Optimization

```
✓ Lazy loading screens
✓ Image compression
✓ Caching strategy
✓ Database indexing
✓ API pagination
✓ Offline support (local cache)
```

---

### ۶-ج: Localization Expansion

```
Current: Persian (فارسی) + English
Planned Phase 5+:
- Arabic (العربية)
- Turkish (Türkçe)
- Kurdish (Kurdî)
```

---

## 📋 مرحله ۷: Quality Assurance (روز ۲۹-۳۲)

### ۷-الف: Bug Fix Prioritization

```
Daily Bug Review (10:00 AM):
1. Triage new issues
2. Prioritize by severity
3. Assign to developers
4. Update status

Weekly Bug Review (Friday 4:00 PM):
1. Review unresolved bugs
2. Discuss blockers
3. Plan next week
4. Lessons learned
```

---

### ۷-ب: Code Quality

```bash
# ۱. Static Analysis
eslint src/ --format json

# ۲. Security Scan
npm audit

# ۳. Test Coverage
npm run test:coverage

# ۴. Performance Profile
flutter run --profile
```

---

## ✅ مرحله ۸: Completion Criteria (روز ۳۵)

**MVP ۱۰۰% تکمیل:**
- [x] 14 screens تایید شده
- [x] تمام endpoints کار کند
- [x] Database migrations موفق
- [x] 280+ Persian strings
- [x] 5% commission operational
- [x] Production deployed
- [x] E2E testing complete
- [x] Performance optimized
- [x] Security baseline passed
- [x] User feedback system active
- [x] Support infrastructure ready
- [x] Documentation complete

**نتایج انتظار:**
```
✓ MVP Live on Day 25 ✅
✓ 100+ Users Day 35 🎯
✓ 50+ Successful Swaps 💱
✓ Platform Revenue: 250+ coins 💰
✓ Average Rating: 4.5/5 ⭐
✓ 99.9% Uptime 📈
```

---

## 📊 خلاصه Post-Launch

| مورد | روز | وضعیت |
|------|-----|--------|
| **Daily Monitoring** | ۲۶-۲۸ | 🔵 |
| **User Feedback** | ۲۶-۲۹ | 🔵 |
| **Metrics Dashboard** | ۲۶-۲۸ | 🔵 |
| **Issue Resolution** | ۲۶-۲۹ | 🔵 |
| **User Support** | ۲۶-۳۵ | 🔵 |
| **Phase 5 Planning** | ۲۹-۳۵ | 🔵 |
| **QA & Optimization** | ۲۹-۳۲ | 🔵 |
| **Final Review** | ۳۳-۳۵ | 🔵 |

---

## 🎉 نتیجه نهایی

**روز ۳۵ شب:**
```
✅ MVP تکمیل و زنده
✅ 100+ کاربر فعال
✅ 50+ تبادل موفق
✅ درآمد پلتفرم: 250+ سکه
✅ رتبه: 4.5/5 ستاره
✅ پایبندی: 99.9%

🚀 آماده برای Phase 5 و رشد
```

---

**زمان‌بندی کلی:**
- Phase 1-2: ایام ۱-۱۰
- Phase 3: ایام ۱۱-۱۴
- Phase 4: ایام ۱۵-۲۰
- Testing: ایام ۲۱-۲۲
- Deployment: ایام ۲۳-۲۵
- Post-Launch: ایام ۲۶-۳۵

**MVP Go-Live**: روز ۲۵ 🎯 | **۱۰ روز زود‌تر از هدف** 🚀
