## 🚀 DAY 23 QUICK START - DEPLOYMENT COMMANDS

```bash
# Navigate to backend
cd /mnt/data/tahaatrko/backend

# Build TypeScript
npm run build

# Start mock server (MVP phase - Day 23)
npm run start:mock

# Output:
# [✓] Mock Backend Server running on port 3000
# [✓] Health check: http://localhost:3000/health
```

---

## ✅ VERIFY DEPLOYMENT

```bash
# In another terminal:
curl http://localhost:3000/health
# Response: {"success":true,"status":"running","timestamp":"..."}

# Test auth endpoint
curl -X POST http://localhost:3000/api/auth/phone/verify
# Response: {"success":true,"message":"OTP verified"}

# Test skills endpoint
curl http://localhost:3000/api/skills
# Response: {"success":true,"data":[]}
```

---

## 🔄 TRANSITION TO PRODUCTION (Day 25+)

```bash
# When dependencies available:
pnpm install
npm run start

# Full server with database, Redis, Socket.io, etc.
```

---

## 📱 MOBILE INTEGRATION

Update Flutter API endpoint in `mobile/lib/services/api_client.dart`:

```dart
static const String baseUrl = 'http://localhost:3000'; // or deployed URL
```

---

**Status**: Ready for Day 23 MVP Launch ✅  
**Next Step**: `npm run start:mock`
