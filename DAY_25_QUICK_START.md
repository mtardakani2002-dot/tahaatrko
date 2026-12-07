# روز ۲۵ - شروع سریع 🚀 | Day 25 - Quick Start

> **۲ دقیقه برای راه‌اندازی | 2 minutes to launch**

---

## سریع‌ترین راه

### 1️⃣ تست (۳۰ ثانیه)
```bash
cd /mnt/data/tahaatrko/backend
./test-mock-server.sh
```

✅ تمام ۵ تست موفق شود

### 2️⃣ شروع (۱۰ ثانیه)
```bash
npm run start:mock
```

✅ "Mock Backend Server running on port 3000"

### 3️⃣ موبایل (۱ دقیقه)
```bash
cd /mnt/data/tahaatrko/mobile
flutter run
```

✅ تمام ۱۴ صفحه متصل شود

**تمام شد! ✅**

---

## Full Commands

```bash
# Terminal 1: Backend
cd /mnt/data/tahaatrko/backend
./test-mock-server.sh        # Pre-flight tests
npm run start:mock           # Start server

# Terminal 2: Mobile
cd /mnt/data/tahaatrko/mobile
flutter run                  # Launch app

# Terminal 3: Monitor (optional)
cd /mnt/data/tahaatrko/backend
tail -f logs/combined.log    # Watch logs
```

---

## Expected Output

### Mock Server Start
```
[✓] Mock Backend Server running on port 3000
[✓] Health endpoint: GET /health
[✓] Auth endpoints: POST /auth/phone/verify, /auth/register
[✓] Skills endpoint: GET /skills
[✓] Swaps endpoint: POST /swaps
```

### Mobile App
```
✓ Screens loaded: 14/14
✓ Connected to: http://localhost:3000
✓ Ready for: Login → Browse → Swap → Rate
```

---

## Testing Quick Flow

```
1. Open mobile app
2. Phone entry: 09121234567
3. OTP: 123456 (any value for mock)
4. Profile: علی محمدی
5. Skills: تعمیر موبایل
6. Home: Browse skills
7. Create swap
8. Rate provider
```

---

## Troubleshooting (60 seconds)

| Problem | Solution |
|---------|----------|
| Port 3000 in use | `lsof -i :3000` then `kill -9 <PID>` |
| Mobile can't connect | Change BASE_URL in api_client.dart to your IP |
| Tests fail | Check logs: `tail -f logs/error.log` |
| Need help | See DAY_25_LAUNCH_CHECKLIST.md |

---

## Success Indicators ✅

- [ ] Mock server responds to `curl http://localhost:3000/health`
- [ ] All 5 test endpoints pass
- [ ] Mobile app opens and connects
- [ ] Can register new account
- [ ] Can browse skills
- [ ] Can create swap request

**When all checked: Ready for launch! 🚀**

---

## For More Details

- **Persian Guide**: `DAY_25_LAUNCH_CHECKLIST.md`
- **English Guide**: `DAY_25_LAUNCH_CHECKLIST_EN.md`
- **Full Report**: `DAY_25_READINESS_REPORT.md`

---

**You're ready. Launch now!** 🎯

