#!/bin/bash

# تاهاترکو - Launch Script
# روز ۲۵ - Automated Deployment

set -e

# رنگ‌ها
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# متغیرها
BACKEND_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$BACKEND_DIR/logs"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_FILE="$LOG_DIR/launch_$TIMESTAMP.log"

# ایجاد پوشه لاگ
mkdir -p "$LOG_DIR"

# تابع‌های کمکی
log() {
    echo -e "$1" | tee -a "$LOG_FILE"
}

success() {
    log "${GREEN}✓ $1${NC}"
}

error() {
    log "${RED}✗ $1${NC}"
}

warning() {
    log "${YELLOW}⚠ $1${NC}"
}

info() {
    log "${CYAN}ℹ $1${NC}"
}

header() {
    log "${BLUE}╔════════════════════════════════════════╗${NC}"
    log "${BLUE}║ $1${NC}"
    log "${BLUE}╚════════════════════════════════════════╝${NC}"
}

# شروع
clear
header " تاهاترکو - Deployment Day 25 "
log ""
log "⏰ شروع: $(date '+%Y-%m-%d %H:%M:%S')"
log "📁 مسیر: $BACKEND_DIR"
log "📝 لاگ: $LOG_FILE"
log ""

# Phase 1: Pre-flight checks
header " Phase 1: Pre-flight Checks "

log "🔍 بررسی Node.js..."
if ! command -v node &> /dev/null; then
    error "Node.js نصب نشده است"
    exit 1
fi
NODE_VERSION=$(node -v)
success "Node.js: $NODE_VERSION"

log "🔍 بررسی npm..."
if ! command -v npm &> /dev/null; then
    error "npm نصب نشده است"
    exit 1
fi
NPM_VERSION=$(npm -v)
success "npm: $NPM_VERSION"

log "🔍 بررسی پوشه dist..."
if [ ! -d "$BACKEND_DIR/dist" ]; then
    warning "پوشه dist یافت نشد - نیاز به ساخت"
    BUILD_NEEDED=true
else
    success "پوشه dist موجود است"
    BUILD_NEEDED=false
fi

log "🔍 بررسی فایل env..."
if [ ! -f "$BACKEND_DIR/.env" ]; then
    warning ".env یافت نشد - استفاده از پیش‌فرض‌ها"
else
    success ".env موجود است"
fi

log ""

# Phase 2: Build
header " Phase 2: Build Backend "

if [ "$BUILD_NEEDED" = true ] || [ "$1" = "--force-build" ]; then
    log "🔨 ساخت..."
    cd "$BACKEND_DIR"
    if npm run build >> "$LOG_FILE" 2>&1; then
        success "ساخت موفق"
    else
        error "ساخت ناموفق"
        exit 1
    fi
else
    info "بناء نیازی نیست (استفاده از --force-build برای اجبار)"
fi

log ""

# Phase 3: Pre-launch tests
header " Phase 3: Pre-launch Tests "

log "🧪 اجرای تست‌ها..."
if [ -f "$BACKEND_DIR/test-mock-server.sh" ]; then
    if bash "$BACKEND_DIR/test-mock-server.sh" >> "$LOG_FILE" 2>&1; then
        success "تمام تست‌ها موفق"
    else
        warning "برخی تست‌ها ناموفق - ادامه می‌دهید"
    fi
else
    warning "فایل تست یافت نشد"
fi

log ""

# Phase 4: Deployment choice
header " Phase 4: Choose Deployment "

log ""
log "${CYAN}گزینه‌های راه‌اندازی:${NC}"
log ""
log "  1) ${GREEN}Mock Server${NC} (فوری، تست‌کردن موبایل)"
log "  2) ${GREEN}Production${NC} (PostgreSQL، تولید کامل)"
log "  3) ${YELLOW}Cancel${NC} (لغو)"
log ""

read -p "انتخاب کنید (1/2/3): " DEPLOY_CHOICE

case $DEPLOY_CHOICE in
    1)
        MODE="mock"
        ;;
    2)
        MODE="production"
        ;;
    3)
        log "${YELLOW}راه‌اندازی لغو شد${NC}"
        exit 0
        ;;
    *)
        error "انتخاب نامعتبر"
        exit 1
        ;;
esac

log ""

# Phase 5: Pre-deployment
header " Phase 5: Pre-deployment Setup "

log "📂 ایجاد پوشه‌های پیش‌نیاز..."
mkdir -p "$LOG_DIR"
mkdir -p "$BACKEND_DIR/tmp"
success "پوشه‌ها آماده شدند"

log "🔐 بررسی اجازات..."
if [ -w "$BACKEND_DIR" ]; then
    success "اجازات نوشتن موجود است"
else
    error "اجازات نوشتن موجود نیست"
    exit 1
fi

if [ "$MODE" = "production" ]; then
    log "🗄️ بررسی DATABASE_URL..."
    if [ -z "$DATABASE_URL" ]; then
        warning "DATABASE_URL تعریف نشده است"
        read -p "DATABASE_URL وارد کنید: " DATABASE_URL
        if [ -z "$DATABASE_URL" ]; then
            error "DATABASE_URL الزامی است"
            exit 1
        fi
    fi
    success "DATABASE_URL تأیید شد"
fi

log ""

# Phase 6: Launch
header " Phase 6: Launch "

log "🚀 شروع سرور..."
log ""

cd "$BACKEND_DIR"

if [ "$MODE" = "mock" ]; then
    log "${CYAN}Mode: Mock Server${NC}"
    log "Port: 3000"
    log "Endpoints: 5 (health, auth, skills, swaps, ...)"
    log ""
    log "برای متوقف کردن، Ctrl+C را فشار دهید"
    log ""
    npm run start:mock >> "$LOG_FILE" 2>&1
else
    log "${CYAN}Mode: Production${NC}"
    log "Port: 3000"
    log "Database: PostgreSQL"
    log ""
    log "برای متوقف کردن، Ctrl+C را فشار دهید"
    log ""
    npm run start >> "$LOG_FILE" 2>&1
fi

