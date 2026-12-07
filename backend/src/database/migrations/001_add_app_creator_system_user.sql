-- ============================================
-- Migration: Add App Creator System User
-- Description: Creates system user 'app-creator' for receiving app fees
-- ============================================

-- Insert system user for app creator
INSERT INTO users (
    id,
    mobile_number,
    national_id,
    first_name,
    last_name,
    password_hash,
    is_verified,
    is_active,
    birth_date,
    gender,
    coin_balance,
    id_verified,
    trust_score,
    created_at,
    updated_at
) VALUES (
    'app-creator',
    '+98-APP-CREATOR',
    '0000000000',
    'تهاترکو',
    'سیستم',
    '$2b$10$placeholder', -- placeholder hash, this user won't login
    true,
    true,
    '1990-01-01',
    'other',
    0,
    true,
    100,
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
)
ON CONFLICT (id) DO NOTHING; -- Idempotent: won't fail if already exists
