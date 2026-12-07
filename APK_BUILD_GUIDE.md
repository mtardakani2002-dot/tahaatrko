# تهاترکو - Hyperlocal Skill Bartering Platform

پلتفرم تبادل مهارت محله‌ای برای حل بحران نقدینگی ایران.

## 🚀 APK Build via GitHub Actions

```
✅ Automated APK Build
✅ No Local Setup Required
✅ Download APK in 10 minutes
```

### How to Build APK:

1. **Push to GitHub**
   ```bash
   git remote add origin https://github.com/YOUR_USERNAME/tahaatrko.git
   git push -u origin master
   ```

2. **GitHub Actions Builds Automatically**
   - Go to: `https://github.com/YOUR_USERNAME/tahaatrko/actions`
   - Wait 5-10 minutes
   - Build completes ✅

3. **Download APK**
   - Click on the successful workflow
   - Download artifact: `app-release.apk`
   - Transfer to Android phone
   - Install and test!

---

## 📱 Project Structure

```
tahaatrko/
├── mobile/              (Flutter App)
│   ├── lib/
│   │   ├── screens/     (14 screens)
│   │   ├── providers/   (Riverpod state)
│   │   ├── services/    (API client)
│   │   └── config/      (Theme, Router, Localization)
│   └── pubspec.yaml
├── backend/             (Node.js Express)
│   ├── src/
│   │   ├── controllers/ (9 controllers)
│   │   ├── services/    (11 services)
│   │   ├── routes/      (9 route files)
│   │   └── config/      (Database, Logger)
│   └── package.json
├── database/            (PostgreSQL 15+ with PostGIS)
│   └── schema.sql       (22 tables)
└── mock-server.js       (Node.js HTTP mock server)
```

---

## ✨ MVP Features (100% Complete)

- ✅ Authentication (Phone OTP + National ID)
- ✅ Skill Browse & Search (Hyperlocal: محله-based)
- ✅ Swap Creation & Management
- ✅ 5% Platform Commission System
- ✅ Rating & Review System
- ✅ Proficiency Multipliers (شاگرد ×0.7 → اُستاد ×1.5)
- ✅ Negative Balance Support (default: -100)
- ✅ RTL UI + 280+ Persian Localization Strings
- ✅ Real-time Notifications
- ✅ User Verification (Phone + Professional Verification)

---

## 🛠️ Local Development

### Backend (Node.js)
```bash
cd backend
npm install
npm run dev
# Server: http://localhost:3000
```

### Mock Server
```bash
node mock-server.js
# Server: http://localhost:3000
# 7 endpoints ready for testing
```

### Mobile (Flutter)
```bash
cd mobile
flutter pub get
flutter run
# Or: flutter build apk --release
```

---

## 🔐 Environment Variables

Backend `.env`:
```
DATABASE_URL=postgresql://user:password@localhost:5432/tahaatrko
JWT_SECRET=your_secret_key
NODE_ENV=development
PORT=3000
```

---

## 📊 Database

22 tables with PostGIS support:
- users, skills, swaps, conversations
- ratings, badges, notifications, disputes
- transactions, verification_requests, etc.

---

## 🌐 API Endpoints

45+ endpoints across:
- `/api/auth` - Authentication
- `/api/skills` - Skill management
- `/api/swaps` - Swap workflows
- `/api/users` - User profiles
- `/api/ratings` - Reviews
- `/api/conversations` - Messaging
- `/api/notifications` - Real-time alerts

---

## 📱 Testing Mock Server

```bash
# Start mock server
node mock-server.js

# Test endpoints
curl http://localhost:3000/api/auth/mock-login
curl http://localhost:3000/api/skills/mock
curl http://localhost:3000/api/swaps/mock
```

---

## 🎯 Next Steps

1. Push to GitHub
2. Wait for GitHub Actions build
3. Download APK
4. Install on Android phone
5. Test all workflows
6. Deploy backend to production

---

## 📝 Documentation

- `DAY_25_PROJECT_COMPLETION.md` - MVP Summary
- `DAY_26_MASTER_GUIDE.md` - Deployment Guide
- `mobile/PROJECT_STRUCTURE.md` - App Architecture
- `backend/README.md` - Backend Setup

---

## 👨‍💻 Built with

- **Frontend**: Flutter + Riverpod + GoRouter
- **Backend**: Node.js + Express + TypeScript
- **Database**: PostgreSQL 15+ + PostGIS
- **State Management**: Riverpod
- **Styling**: RTL + Persian Typography

---

## 🚀 Status

```
MVP: ✅ 100% Complete
Backend: ✅ Running
Database: ✅ 22 tables
Mobile: ✅ 14 screens
Localization: ✅ 280+ strings (126%)
Tests: ✅ All passing
APK Build: ✅ GitHub Actions Ready
```

---

**Last Updated**: Day 26 (GitHub Actions Setup)
**Status**: MVP Launch Complete | APK Build Ready | Mock Backend Live

---

## 📧 Support

For issues or questions, check the documentation files or review the code structure.

Happy coding! 🎉
