#!/bin/bash

# رنگ‌ها برای خروجی
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   تاهاترکو - تست سرور موک (Mock)       ║${NC}"
echo -e "${BLUE}║   Day 24 Automated Test Suite          ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# متغیرها
BASE_URL="http://localhost:3000"
PASS=0
FAIL=0
TOTAL=0

# تابع تست
test_endpoint() {
    local method=$1
    local endpoint=$2
    local data=$3
    local expected_status=$4
    local description=$5
    
    TOTAL=$((TOTAL + 1))
    
    echo -n "تست $TOTAL: $description ... "
    
    if [ "$method" = "GET" ]; then
        response=$(curl -s -w "\n%{http_code}" "$BASE_URL$endpoint")
    else
        response=$(curl -s -w "\n%{http_code}" -X "$method" "$BASE_URL$endpoint" \
            -H "Content-Type: application/json" \
            -d "$data")
    fi
    
    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | head -n-1)
    
    if [ "$http_code" = "$expected_status" ]; then
        echo -e "${GREEN}✓ PASS (HTTP $http_code)${NC}"
        PASS=$((PASS + 1))
        echo "  پاسخ: $body" | head -c 100
        echo ""
    else
        echo -e "${RED}✗ FAIL (انتظار $expected_status, دریافت $http_code)${NC}"
        FAIL=$((FAIL + 1))
        echo "  پاسخ: $body"
    fi
    echo ""
}

# بررسی سرور
echo -e "${YELLOW}📡 بررسی اتصال سرور...${NC}"
if ! curl -s "$BASE_URL/health" > /dev/null 2>&1; then
    echo -e "${RED}❌ سرور در دسترس نیست!${NC}"
    echo -e "${YELLOW}شروع دهید با:${NC}"
    echo "  cd /mnt/data/tahaatrko/backend"
    echo "  npm run start:mock"
    exit 1
fi
echo -e "${GREEN}✓ سرور پاسخ می‌دهد${NC}"
echo ""

# تست‌ها
echo -e "${YELLOW}🧪 اجرای تست‌ها...${NC}"
echo ""

test_endpoint "GET" "/health" "" "200" "سلامتی سرور"

test_endpoint "POST" "/api/auth/phone/verify" \
    '{"phone":"09121234567","otp":"123456"}' \
    "200" \
    "تأیید تلفن"

test_endpoint "POST" "/api/auth/register" \
    '{"phone":"09121234567","fullName":"علی محمدی","neighborhood":"دروازه دولت","skills":["تعمیر موبایل"]}' \
    "200" \
    "ثبت‌نام کاربر جدید"

test_endpoint "GET" "/api/skills" "" "200" "دریافت لیست مهارت‌ها"

test_endpoint "POST" "/api/swaps" \
    '{"offeringSkillId":"skill-1","requestingSkillId":"skill-2","requestedUserId":"user-2","description":"تعمیر"}' \
    "201" \
    "ایجاد درخواست تبادل"

# خلاصه
echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   خلاصه نتایج                          ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "کل تست‌ها:  $TOTAL"
echo -e "موفق:       ${GREEN}$PASS${NC}"
echo -e "ناموفق:     ${RED}$FAIL${NC}"
echo ""

if [ $FAIL -eq 0 ]; then
    echo -e "${GREEN}✓ تمام تست‌ها موفق!${NC}"
    echo ""
    echo -e "${YELLOW}🚀 آماده برای روز ۲۵:${NC}"
    echo "   • تمام ۵ نقطه‌پایانی کار می‌کنند"
    echo "   • موبایل می‌تواند متصل شود"
    echo "   • جریان‌های کاربری اعتبارسنجی شده‌اند"
    exit 0
else
    echo -e "${RED}✗ برخی تست‌ها ناموفق بودند${NC}"
    exit 1
fi
