# 🚀 روز 26: Quick Reference Card

## ⏱️ Timeline: 40 دقیقه

```
Phase          Duration    Status
─────────────────────────────────────
Setup Local    5 min       ⬜ TODO
Supabase       5 min       ⬜ TODO
Backend Config 10 min      ⬜ TODO
GitHub Push    5 min       ⬜ TODO
DigitalOcean   15 min      ⬜ TODO
Test & Verify  10 min      ⬜ TODO
─────────────────────────────────────
TOTAL          40 min
```

---

## 🎯 کلیدی تصمیمات

| عنصر | انتخاب |
|------|--------|
| **Database** | Supabase (PostgreSQL) |
| **Backend Server** | DigitalOcean App Platform |
| **Cost** | $22-32/month |
| **Build** | Docker |
| **CI/CD** | GitHub Auto-Deploy |
| **HTTPS** | Auto (DigitalOcean) |

---

## 📌 مهمترین URLs

```
Supabase:        https://supabase.com
DigitalOcean:    https://digitalocean.com
GitHub:          https://github.com/new
Your Backend:    https://tahaatrko-xxxx.ondigitalocean.app
```

---

## 🔐 Credentials to Generate/Save

```
1. Supabase:
   [ ] Project Name: tahaatrko-prod
   [ ] DB Password: [RANDOM]
   [ ] Database URL: postgres://...

2. Backend:
   [ ] JWT_SECRET: [node -e "..." command]
   [ ] API_PORT: 3000

3. DigitalOcean:
   [ ] Project Name: tahaatrko-prod
   [ ] GitHub Auth: [AUTHORIZE]
   [ ] App URL: https://tahaatrko-xxxx.ondigitalocean.app
```

---

## 📋 Files Created Today

```
backend/
├── Dockerfile                 ✨ نو (Production build)
├── .dockerignore              ✨ نو
├── .env.production            ✨ نو (Template)
├── docker-compose.prod.yml    ✨ نو (Local testing)
├── setup-production.sh        ✨ نو (Setup script)
└── [rest unchanged]

tahaatrko/
├── DAY_26_PRODUCTION_SETUP.md ✨ نو
├── DAY_26_CHECKLIST.md        ✨ نو
└── [rest unchanged]
```

---

## 🔧 Essential Commands

### Local Setup
```bash
cd backend
bash setup-production.sh
npm run build
npm start
```

### Database Test
```bash
npm run migrate:status
```

### Generate JWT Secret
```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

### Docker Local Test
```bash
docker build -t tahaatrko-backend .
docker run -p 3000:3000 --env-file .env tahaatrko-backend
```

### Test Production Backend
```bash
BACKEND_URL="https://tahaatrko-xxxx.ondigitalocean.app"
curl $BACKEND_URL/api/health
```

### Full Test Suite
```bash
bash test-mock-server.sh $BACKEND_URL
```

---

## 🌐 API Endpoints to Test

```
GET  /api/health              ← Health check
POST /api/auth/register       ← Create account
POST /api/auth/login          ← Login
GET  /api/skills?city=Tehran  ← Browse skills
GET  /api/users/profile       ← User profile (protected)
```

---

## 📊 Expected Outcomes

```
✅ Supabase Project: 1 created
✅ Database Tables: 22 migrated
✅ DigitalOcean App: Deployed
✅ Container Registry: 1 image
✅ Domain: tahaatrko-xxxx.ondigitalocean.app
✅ HTTPS Certificate: Auto-generated
✅ Endpoints Tested: 5+ verified
```

---

## ⚠️ Common Issues & Fixes

| Issue | Solution |
|-------|----------|
| Database timeout | Whitelist DigitalOcean IP in Supabase |
| Build fails | Check Docker logs: `docker build .` locally first |
| 404 errors | Verify routes exist in backend/src/routes |
| Slow responses | Check database indexes, query optimization |
| CORS errors | Ensure CORS_ORIGIN=* in .env |

---

## 📞 Support Resources

| Resource | Link |
|----------|------|
| Backend Code | `/mnt/data/tahaatrko/backend/` |
| Setup Guide | `DAY_26_PRODUCTION_SETUP.md` |
| Full Checklist | `DAY_26_CHECKLIST.md` |
| Database Schema | `backend/src/database/schema.sql` |
| Mock Tests | `backend/test-mock-server.sh` |

---

## ✨ Next Steps (Day 28)

```
[ ] APK Build
[ ] IPA Build  
[ ] Device Testing
[ ] Store Submission Prep
```

---

## 🎯 Success Criteria

- [x] Code compiles locally
- [ ] Supabase database ready
- [ ] Backend deployed to DigitalOcean
- [ ] All 45+ endpoints respond
- [ ] Database mutations work
- [ ] Auth flow complete
- [ ] Mobile API_URL updated

---

**Start Here:** 👉 DAY_26_CHECKLIST.md

