#!/bin/bash

# ============================================
# TahatrKo Production Setup Script
# روز 26: راهنمای نصب Production
# ============================================

set -e

echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║   🚀 TahatrKo Production Setup - Supabase + DigitalOcean      ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================
# Step 1: Check Prerequisites
# ============================================

echo -e "${BLUE}📋 مرحله 1: بررسی پیش‌نیازها...${NC}"
echo ""

# Check Node.js
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js یافت نشد. لطفاً Node.js 18+ را نصب کنید.${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Node.js: $(node --version)${NC}"

# Check npm
if ! command -v npm &> /dev/null; then
    echo -e "${RED}❌ npm یافت نشد.${NC}"
    exit 1
fi
echo -e "${GREEN}✅ npm: $(npm --version)${NC}"

# Check Docker (optional for local testing)
if ! command -v docker &> /dev/null; then
    echo -e "${YELLOW}⚠️  Docker یافت نشد. اختیاری است، اما برای local testing توصیه می‌شود.${NC}"
else
    echo -e "${GREEN}✅ Docker: $(docker --version)${NC}"
fi

echo ""

# ============================================
# Step 2: Install Dependencies
# ============================================

echo -e "${BLUE}📦 مرحله 2: نصب Dependencies...${NC}"
echo ""

cd "$(dirname "$0")"

if [ ! -d "node_modules" ]; then
    echo "نصب npm packages..."
    npm install
    echo -e "${GREEN}✅ Dependencies نصب شد${NC}"
else
    echo -e "${GREEN}✅ Dependencies قبلاً نصب شده است${NC}"
fi

echo ""

# ============================================
# Step 3: Build TypeScript
# ============================================

echo -e "${BLUE}🔨 مرحله 3: Compile TypeScript...${NC}"
echo ""

npm run build
echo -e "${GREEN}✅ TypeScript compile شد${NC}"

echo ""

# ============================================
# Step 4: Check Environment
# ============================================

echo -e "${BLUE}🔐 مرحله 4: بررسی Environment Variables...${NC}"
echo ""

if [ ! -f ".env" ]; then
    echo -e "${YELLOW}⚠️  .env فایل یافت نشد${NC}"
    echo "لطفاً اطلاعات Supabase را در .env وارد کنید:"
    echo ""
    echo "DATABASE_URL=postgresql://..."
    echo "JWT_SECRET=... (تولید شده)"
    echo ""
    exit 1
fi

# Check required variables
required_vars=("DATABASE_URL" "JWT_SECRET")
for var in "${required_vars[@]}"; do
    if grep -q "^$var=" .env; then
        echo -e "${GREEN}✅ $var تعریف شده است${NC}"
    else
        echo -e "${RED}❌ $var تعریف نشده است${NC}"
        exit 1
    fi
done

echo ""

# ============================================
# Step 5: Test Database Connection
# ============================================

echo -e "${BLUE}🗄️  مرحله 5: تست Database Connection...${NC}"
echo ""

# This would need actual implementation to test PG connection
echo -e "${YELLOW}⚠️  لطفاً Database Connection را دستی تست کنید${NC}"
echo "npm run migrate:status"

echo ""

# ============================================
# Step 6: Docker Build (Optional)
# ============================================

echo -e "${BLUE}🐳 مرحله 6: Docker Build (اختیاری)...${NC}"
echo ""

if command -v docker &> /dev/null; then
    read -p "آیا می‌خواهید Docker image بسازید؟ (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Docker image ساخته می‌شود..."
        docker build -t tahaatrko-backend:latest .
        echo -e "${GREEN}✅ Docker image ساخته شد${NC}"
        echo ""
        echo "برای تست local:"
        echo "docker run -p 3000:3000 --env-file .env tahaatrko-backend:latest"
    fi
else
    echo -e "${YELLOW}⚠️  Docker نصب نشده است. ترک می‌شود.${NC}"
fi

echo ""

# ============================================
# Step 7: Summary
# ============================================

echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║                   ✅ Setup تکمیل شد!                          ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo ""

echo -e "${GREEN}✅ Backend آماده است برای Production${NC}"
echo ""
echo "مراحل بعدی:"
echo "1️⃣  Supabase: https://supabase.com"
echo "   - ساخت Project"
echo "   - دریافت DATABASE_URL"
echo "   - Run migrations"
echo ""
echo "2️⃣  DigitalOcean: https://digitalocean.com"
echo "   - Connect GitHub repository"
echo "   - Configure environment variables"
echo "   - Deploy"
echo ""
echo "3️⃣  Test:"
echo "   curl https://your-app.ondigitalocean.app/api/health"
echo ""

echo -e "${BLUE}📝 نوتس:${NC}"
echo "- .env.production مثال موجود است"
echo "- docker-compose.prod.yml برای local testing"
echo "- تمام 45+ endpoints باید کار کند"
echo ""

echo -e "${YELLOW}⏱️  بعدی: Supabase Setup (5 دقیقه)${NC}"
