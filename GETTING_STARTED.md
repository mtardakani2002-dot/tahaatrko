# تهاترکو - شروع کار (Getting Started)

## فوری شروع

### 1. Environment Setup

```bash
cd tahaatrko/backend

# Copy environment file
cp .env.example .env

# Edit .env with your settings
nano .env
```

**ضروری متغیرها:**
```env
NODE_ENV=development
PORT=3000
DATABASE_URL=postgresql://user:password@localhost:5432/tahaatrko
JWT_SECRET=your-super-secret-key-change-this
OTP_EXPIRY=600
MAX_COIN_BALANCE=-100
```

### 2. Database Setup

```bash
# PostgreSQL باید نصب و اجرا شده باشد
# PostgreSQL نصب کنید:
# macOS: brew install postgresql@15
# Ubuntu: sudo apt install postgresql postgresql-contrib

# Database ایجاد کنید
psql -U postgres -c "CREATE DATABASE tahaatrko;"

# Schema را load کنید
psql -U postgres -d tahaatrko -f database/schema.sql

# یا automated CLI استفاده کنید:
npm run migrate:up
npm run seed
```

### 3. Dependencies Install

```bash
# npm modules نصب کریں
npm install

# اگر network issue ہے:
npm install --no-save --verbose
```

### 4. Start Development Server

```bash
# Hot reload کے ساتھ شروع کریں
npm run dev

# Output میں دیکھیں:
# 🚀 Server running on http://localhost:3000
# 📦 Database connected
```

## Project Structure

```
tahaatrko/
├── backend/                          # Express.js + Node.js
│   ├── src/
│   │   ├── app.ts                   # Main Express app
│   │   ├── server.ts                # Server entry point
│   │   ├── config/                  # Configuration
│   │   ├── middleware/              # Auth, validation, error handling, upload
│   │   ├── routes/                  # API routes (9 modules)
│   │   ├── controllers/             # Route handlers (9 controllers)
│   │   ├── services/                # Business logic (11 services)
│   │   ├── types/                   # TypeScript interfaces
│   │   └── database/                # Migrations, seeding, CLI
│   ├── dist/                        # Compiled JavaScript
│   ├── uploads/                     # File upload directory
│   ├── package.json                 # Dependencies
│   ├── tsconfig.json                # TypeScript config
│   ├── .env.example                 # Environment template
│   └── README.md                    # API documentation
├── database/
│   └── schema.sql                   # PostgreSQL schema (22 tables)
├── mobile/                          # Flutter app (بعد میں)
├── docs/                            # Documentation (بعد میں)
├── README.md                        # Project overview
└── PROGRESS.md                      # Detailed progress tracking
```

## API Testing

### Health Check

```bash
curl http://localhost:3000/health
# Expected: { "status": "ok" }
```

### Authentication Flow

```bash
# 1. Request OTP
curl -X POST http://localhost:3000/api/v1/auth/request-otp \
  -H "Content-Type: application/json" \
  -d '{"mobile_number": "09123456789"}'

# 2. Verify OTP (from logs or test)
curl -X POST http://localhost:3000/api/v1/auth/verify-otp \
  -H "Content-Type: application/json" \
  -d '{
    "mobile_number": "09123456789",
    "otp_code": "123456"
  }'

# Response: { "token": "jwt_token", "user": {...} }

# 3. Use token in future requests
curl http://localhost:3000/api/v1/users/profile \
  -H "Authorization: Bearer jwt_token"
```

### Sample Skills Request

```bash
# Skills list
curl http://localhost:3000/api/v1/skills

# Search skills
curl "http://localhost:3000/api/v1/skills/search?q=برنامه&category=programming"

# Neighborhood pricing
curl "http://localhost:3000/api/v1/skills/neighborhood/pricing?neighborhoodId=uuid"
```

## npm Scripts

```bash
# Development
npm run dev                 # ts-node with hot reload

# Building
npm run build              # Compile TypeScript to dist/
npm run start              # Run compiled dist/server.js

# Database
npm run migrate:up         # Run pending migrations
npm run migrate:down       # Rollback last migration
npm run migrate:status     # Check migration status
npm run seed               # Seed database
npm run seed:clear         # Clear all data
npm run seed:refresh       # Full reset (clear + migrate + seed)

# Code quality
npm run lint               # ESLint check
npm run test               # Run tests (jest)
```

## Database Management

### Initialize Fresh Database

```bash
# Step 1: Create PostgreSQL database
psql -U postgres -c "CREATE DATABASE tahaatrko;"

# Step 2: Run migrations
npm run migrate:up

# Step 3: Seed test data
npm run seed
```

### Reset Database

```bash
npm run seed:refresh
# This runs: seed:clear → migrate:down (all) → migrate:up → seed
```

### Check Migration Status

```bash
npm run migrate:status
# Output:
# ✅ 001_initial_schema
# ✅ 002_add_notifications
# ⏳ 003_new_migration
```

## Socket.io Real-time (Ready to Integrate)

```javascript
// Client side
const socket = io('http://localhost:3000', {
  auth: { token: jwtToken }
});

// Join conversation
socket.emit('join_conversation', { conversationId: 'uuid' });

// Send message
socket.emit('send_message', {
  conversationId: 'uuid',
  content: 'سلام'
});

// Listen to events
socket.on('message_received', (msg) => console.log(msg));
socket.on('notification', (notif) => console.log(notif));
socket.on('user_online', (userId) => console.log(userId));
```

## File Upload

### Avatar Upload

```bash
curl -X POST http://localhost:3000/api/v1/users/avatar \
  -H "Authorization: Bearer token" \
  -F "file=@/path/to/avatar.jpg"

# Max 5MB, formats: JPEG, PNG, WebP
```

### ID Document Upload

```bash
curl -X POST http://localhost:3000/api/v1/users/id-document \
  -H "Authorization: Bearer token" \
  -F "file=@/path/to/id.pdf"

# Max 10MB, formats: JPEG, PNG, PDF
```

## Common Issues

### Port Already in Use

```bash
# Kill existing process
lsof -i :3000
kill -9 <PID>

# Or use different port
PORT=3001 npm run dev
```

### Database Connection Error

```bash
# Check PostgreSQL is running
psql -U postgres -c "SELECT version();"

# Verify DATABASE_URL in .env
# Format: postgresql://user:password@localhost:5432/tahaatrko
```

### npm install Fails

```bash
# Clear cache
npm cache clean --force

# Install with verbose
npm install --verbose

# Try specific version
npm install --legacy-peer-deps
```

## Verification Checklist

- [ ] PostgreSQL installed and running
- [ ] Database created: `tahaatrko`
- [ ] Schema loaded: `npm run migrate:up`
- [ ] `.env` file copied and configured
- [ ] Dependencies installed: `npm install`
- [ ] Server starts: `npm run dev`
- [ ] Health check passes: `curl /health`
- [ ] Can request OTP: `curl /api/v1/auth/request-otp`

## Next Steps

1. **Frontend Development**: Flutter mobile app scaffolding
2. **Socket.io Integration**: Real-time messaging
3. **FCM Push Notifications**: Mobile alerts
4. **Testing**: Unit + integration tests
5. **Deployment**: Docker + CI/CD

## Useful Commands Reference

```bash
# View logs
tail -f logs/application.log

# Database backup
pg_dump tahaatrko > backup.sql

# Database restore
psql tahaatrko < backup.sql

# Run specific migration
npm run migrate:up -- --version=001

# View all users (database)
psql -d tahaatrko -c "SELECT id, name, mobile_number FROM users;"

# Test endpoint
npm test -- test/api.test.ts
```

## Documentation Links

- **API Docs**: `tahaatrko/backend/README.md`
- **Database Schema**: `tahaatrko/database/schema.sql`
- **Progress Tracking**: `tahaatrko/PROGRESS.md`
- **Project Overview**: `tahaatrko/README.md`

## Support & Debugging

### Enable Debug Logging

```bash
# In .env
DEBUG=tahaatrko:*
LOG_LEVEL=debug

# Then run
npm run dev
```

### Database Query Testing

```bash
psql -d tahaatrko
# Then:
SELECT COUNT(*) FROM users;
SELECT * FROM skills WHERE category = 'programming';
```

---

**نکتہ**: اگر کوئی مسئلہ آئے، پہلے logs کو check کریں:

```bash
tail -100 logs/application.log
```

تمام logs `tahaatrko/backend/logs/` میں save ہوتے ہیں۔
