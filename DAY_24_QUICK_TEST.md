# Day 24 — Quick Test Commands (فوری فوری)

**What you can do RIGHT NOW** — No PostgreSQL needed!

---

## 🚀 Start Mock Server

```bash
cd /mnt/data/tahaatrko/backend

# Terminal 1: Start Mock Server
npm run start:mock

# Output:
# [✓] Mock Backend Server running on port 3000
# [✓] Health check: http://localhost:3000/health
```

---

## ✅ Test All 5 Endpoints (Terminal 2)

### 1. **Health Check**
```bash
curl http://localhost:3000/health
```
**Response**: `{"success":true,"status":"running","timestamp":"..."}`

### 2. **Phone Verification**
```bash
curl -X POST http://localhost:3000/auth/phone/verify \
  -H "Content-Type: application/json" \
  -d '{"phone":"09121234567","otp":"123456"}'
```
**Response**: `{"success":true,"user":{"id":"user-1","phone":"09121234567"},"token":"token-..."}`

### 3. **Register User**
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "phone":"09121234567",
    "fullName":"علی محمدی",
    "neighborhood":"دروازه دولت",
    "skills":["تعمیر موبایل","برق کاری"]
  }'
```
**Response**: User object with ID and token

### 4. **List Skills**
```bash
curl http://localhost:3000/skills \
  -H "Authorization: Bearer token-123"
```
**Response**: `{"success":true,"data":[...],"total":50}`

### 5. **Create Swap**
```bash
curl -X POST http://localhost:3000/swaps \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer token-123" \
  -d '{
    "offeringSkillId":"skill-1",
    "requestingSkillId":"skill-2",
    "requestedUserId":"user-2",
    "description":"میخواهم آنجا تعمیر کنم"
  }'
```
**Response**: Swap object with ID and status

---

## 📊 Expected Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/health` | Server status |
| POST | `/auth/phone/verify` | OTP verification |
| POST | `/auth/register` | Register new user |
| GET | `/skills` | List skills |
| POST | `/swaps` | Create swap request |

---

## 🎯 For Mobile Testing

### Connect Flutter to Mock Server

**File**: `mobile/lib/services/api_client.dart`

```dart
// Change BASE_URL:
static const String BASE_URL = 'http://localhost:3000';  // Local
// or for real device:
static const String BASE_URL = 'http://<YOUR_IP>:3000';  // Network IP
```

### Then:
```bash
cd /mnt/data/tahaatrko/mobile
flutter run
```

---

## 🔧 Troubleshooting

### "Port 3000 already in use"
```bash
# Find process
lsof -i :3000

# Kill it
kill -9 <PID>

# Then restart
npm run start:mock
```

### "Cannot find module..."
```bash
# Rebuild
npm run build

# Then restart
npm run start:mock
```

### "Connection refused"
```bash
# Check server is running
curl http://localhost:3000/health

# If fails, check output for errors
npm run start:mock  # (run again to see errors)
```

---

## 📱 What This Enables

✅ Full mobile app testing (without real database)  
✅ All 14 screens can interact with backend  
✅ Verify user flows and UI/UX  
✅ Performance testing (response times)  
✅ Integration testing (before Day 25)  

---

## ⏭️ Next: PostgreSQL Setup

When ready, run:
```bash
# Option A: Cloud (Railway.app)
DATABASE_URL="postgresql://..." npm run start

# Option B: Local (if sudo available)
sudo apt-get install postgresql postgis
psql -U postgres -c "CREATE DATABASE tahaatrko;"
npm run migrate:up
npm run start
```

---

**Status**: ✅ **Ready for Day 25 Mobile Testing with Mock Server**

No PostgreSQL needed to validate the app.  
Full production setup when database is ready.

