-- ============================================
-- تهاترکو (SwapSkill) - Database Schema
-- PostgreSQL 15+ with PostGIS Extension
-- ============================================

-- Enable PostGIS for geographic queries
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- 1. USERS TABLE (کاربران)
-- ============================================
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Basic Info
    mobile_number VARCHAR(15) UNIQUE NOT NULL,
    national_id VARCHAR(10) UNIQUE NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    
    -- Authentication
    password_hash VARCHAR(255) NOT NULL,
    is_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Demographics
    birth_date DATE NOT NULL,
    gender VARCHAR(10) CHECK (gender IN ('male', 'female', 'other')),
    age_group VARCHAR(20) CHECK (age_group IN ('child', 'teen', 'adult', 'elderly')),
    
    -- Profile
    avatar_url VARCHAR(500),
    bio TEXT,
    
    -- Geographic Location
    neighborhood_id UUID REFERENCES neighborhoods(id),
    location GEOGRAPHY(Point, 4326), -- PostGIS point
    address TEXT,
    
    -- Coin Balance
    coin_balance INTEGER DEFAULT 0,
    coin_limit_negative INTEGER DEFAULT -100, -- Can go into debt
    
    -- Verification Status
    id_verified BOOLEAN DEFAULT FALSE,
    id_verification_date TIMESTAMP,
    id_document_url VARCHAR(500),
    
    -- Parental Control (for minors)
    parent_user_id UUID REFERENCES users(id),
    requires_parental_approval BOOLEAN DEFAULT FALSE,
    
    -- Stats
    total_swaps_given INTEGER DEFAULT 0,
    total_swaps_received INTEGER DEFAULT 0,
    average_rating DECIMAL(3,2) DEFAULT 0.00,
    total_ratings INTEGER DEFAULT 0,
    
    -- Trust Score (0-100)
    trust_score INTEGER DEFAULT 50,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP,
    
    -- Soft Delete
    deleted_at TIMESTAMP
);

-- Indexes for users
CREATE INDEX idx_users_mobile ON users(mobile_number);
CREATE INDEX idx_users_national_id ON users(national_id);
CREATE INDEX idx_users_neighborhood ON users(neighborhood_id);
CREATE INDEX idx_users_location ON users USING GIST(location);
CREATE INDEX idx_users_age_group ON users(age_group);
CREATE INDEX idx_users_deleted ON users(deleted_at);

-- ============================================
-- 2. GEOGRAPHIC HIERARCHY (ساختار جغرافیایی)
-- ============================================

-- Countries (کشورها)
CREATE TABLE countries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name_fa VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    code VARCHAR(3) UNIQUE NOT NULL, -- IR, US, etc.
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Cities (شهرها)
CREATE TABLE cities (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    country_id UUID REFERENCES countries(id),
    name_fa VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    location GEOGRAPHY(Point, 4326),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Districts (مناطق)
CREATE TABLE districts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    city_id UUID REFERENCES cities(id),
    name_fa VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    district_number INTEGER,
    boundary GEOGRAPHY(Polygon, 4326),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Neighborhoods (محله‌ها)
CREATE TABLE neighborhoods (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    district_id UUID REFERENCES districts(id),
    name_fa VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    boundary GEOGRAPHY(Polygon, 4326),
    center_point GEOGRAPHY(Point, 4326),
    
    -- Stats
    total_users INTEGER DEFAULT 0,
    active_users INTEGER DEFAULT 0,
    total_swaps INTEGER DEFAULT 0,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for geographic tables
CREATE INDEX idx_neighborhoods_district ON neighborhoods(district_id);
CREATE INDEX idx_districts_city ON districts(city_id);
CREATE INDEX idx_cities_country ON cities(country_id);
CREATE INDEX idx_neighborhoods_boundary ON neighborhoods USING GIST(boundary);
CREATE INDEX idx_neighborhoods_center ON neighborhoods USING GIST(center_point);

-- ============================================
-- 3. SKILLS (مهارت‌ها)
-- ============================================

-- Skill Categories (دسته‌بندی مهارت‌ها)
CREATE TABLE skill_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name_fa VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    icon VARCHAR(50),
    description_fa TEXT,
    description_en TEXT,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Skills (مهارت‌های اصلی)
CREATE TABLE skills (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_id UUID REFERENCES skill_categories(id),
    
    name_fa VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    description_fa TEXT,
    description_en TEXT,
    
    -- Default Pricing (نرخ پایه بازار)
    base_rate_per_hour INTEGER NOT NULL, -- in coins
    
    -- Tool cost factor (ضریب هزینه ابزار)
    tool_cost_multiplier DECIMAL(3,2) DEFAULT 1.00,
    
    -- Age restrictions
    min_age INTEGER DEFAULT 18,
    max_age INTEGER,
    requires_certification BOOLEAN DEFAULT FALSE,
    
    -- Verification requirements
    requires_portfolio BOOLEAN DEFAULT FALSE,
    requires_test BOOLEAN DEFAULT FALSE,
    
    icon VARCHAR(50),
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INTEGER DEFAULT 0,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for skills
CREATE INDEX idx_skills_category ON skills(category_id);
CREATE INDEX idx_skills_active ON skills(is_active);

-- ============================================
-- 4. USER SKILLS (مهارت‌های کاربران)
-- ============================================

CREATE TABLE user_skills (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    skill_id UUID REFERENCES skills(id),
    
    -- Proficiency Level (سطح مهارت)
    proficiency_level VARCHAR(20) CHECK (proficiency_level IN ('apprentice', 'intermediate', 'master', 'grandmaster')),
    proficiency_multiplier DECIMAL(3,2) DEFAULT 1.00, -- 0.7, 1.0, 1.3, 1.5
    
    -- Verification
    is_verified BOOLEAN DEFAULT FALSE,
    verified_by UUID REFERENCES users(id),
    verified_at TIMESTAMP,
    
    -- Portfolio
    portfolio_url VARCHAR(500),
    certificate_urls TEXT[], -- Array of URLs
    description TEXT,
    
    -- Pricing for this user-skill combination
    custom_rate_per_hour INTEGER, -- Override if needed
    
    -- Stats
    total_swaps INTEGER DEFAULT 0,
    average_rating DECIMAL(3,2) DEFAULT 0.00,
    total_ratings INTEGER DEFAULT 0,
    
    -- Availability
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(user_id, skill_id)
);

-- Indexes for user_skills
CREATE INDEX idx_user_skills_user ON user_skills(user_id);
CREATE INDEX idx_user_skills_skill ON user_skills(skill_id);
CREATE INDEX idx_user_skills_verified ON user_skills(is_verified);
CREATE INDEX idx_user_skills_active ON user_skills(is_active);

-- ============================================
-- 5. SWAPS (تهاترها)
-- ============================================

CREATE TABLE swaps (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Parties
    requester_id UUID REFERENCES users(id), -- کسی که درخواست می‌کنه
    provider_id UUID REFERENCES users(id),  -- کسی که خدمت ارائه می‌کنه
    
    -- Service Details
    skill_id UUID REFERENCES skills(id),
    
    -- Pricing
    duration_hours DECIMAL(4,2) NOT NULL, -- e.g., 2.5 hours
    coin_amount INTEGER NOT NULL, -- Total coins for this swap
    coin_per_hour INTEGER NOT NULL, -- Rate used
    
    -- Negotiation
    system_suggested_rate INTEGER, -- What system calculated
    provider_proposed_rate INTEGER, -- What provider wants
    final_agreed_rate INTEGER, -- What they agreed on
    
    -- Status
    status VARCHAR(20) CHECK (status IN (
        'pending',      -- درخواست شده
        'negotiating',  -- در حال مذاکره
        'accepted',     -- قبول شده
        'in_progress',  -- در حال انجام
        'completed',    -- تکمیل شده
        'cancelled',    -- لغو شده
        'disputed'      -- اختلاف
    )) DEFAULT 'pending',
    
    -- Details
    description TEXT,
    location_type VARCHAR(20) CHECK (location_type IN ('provider_place', 'requester_place', 'online', 'other')),
    location_address TEXT,
    location_point GEOGRAPHY(Point, 4326),
    
    -- Scheduling
    scheduled_at TIMESTAMP,
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    
    -- Ratings (after completion)
    requester_rated BOOLEAN DEFAULT FALSE,
    provider_rated BOOLEAN DEFAULT FALSE,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cancelled_at TIMESTAMP,
    cancelled_by UUID REFERENCES users(id),
    cancellation_reason TEXT
);

-- Indexes for swaps
CREATE INDEX idx_swaps_requester ON swaps(requester_id);
CREATE INDEX idx_swaps_provider ON swaps(provider_id);
CREATE INDEX idx_swaps_skill ON swaps(skill_id);
CREATE INDEX idx_swaps_status ON swaps(status);
CREATE INDEX idx_swaps_scheduled ON swaps(scheduled_at);
CREATE INDEX idx_swaps_created ON swaps(created_at);

-- ============================================
-- 6. TRANSACTIONS (تراکنش‌های سکه)
-- ============================================

CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Parties
    from_user_id UUID REFERENCES users(id), -- Can be NULL for system transactions
    to_user_id UUID REFERENCES users(id),   -- Can be NULL for system transactions
    
    -- Amount
    amount INTEGER NOT NULL, -- Positive = credit, Negative = debit
    
    -- Type
    transaction_type VARCHAR(30) CHECK (transaction_type IN (
        'swap_payment',      -- پرداخت بابت تهاتر
        'swap_refund',       -- بازگشت سکه
        'system_bonus',      -- پاداش سیستم
        'penalty',           -- جریمه
        'adjustment',        -- تعدیل
        'initial_balance'    -- موجودی اولیه
    )),
    
    -- Reference
    swap_id UUID REFERENCES swaps(id),
    
    -- Balances after transaction
    from_user_balance_after INTEGER,
    to_user_balance_after INTEGER,
    
    -- Details
    description TEXT,
    metadata JSONB, -- Additional data
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for transactions
CREATE INDEX idx_transactions_from ON transactions(from_user_id);
CREATE INDEX idx_transactions_to ON transactions(to_user_id);
CREATE INDEX idx_transactions_swap ON transactions(swap_id);
CREATE INDEX idx_transactions_type ON transactions(transaction_type);
CREATE INDEX idx_transactions_created ON transactions(created_at);

-- ============================================
-- 7. RATINGS & REVIEWS (رِیت و نظرات)
-- ============================================

CREATE TABLE ratings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    swap_id UUID REFERENCES swaps(id) ON DELETE CASCADE,
    
    -- Who rated whom
    rater_id UUID REFERENCES users(id), -- کسی که رِیت می‌ده
    rated_id UUID REFERENCES users(id), -- کسی که رِیت می‌گیره
    rated_skill_id UUID REFERENCES skills(id), -- مهارت مورد نظر
    
    -- Rating (1-5)
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    
    -- Detailed ratings
    quality_rating INTEGER CHECK (quality_rating >= 1 AND quality_rating <= 5),
    punctuality_rating INTEGER CHECK (punctuality_rating >= 1 AND punctuality_rating <= 5),
    communication_rating INTEGER CHECK (communication_rating >= 1 AND communication_rating <= 5),
    
    -- Review
    review_text TEXT,
    
    -- Response
    response_text TEXT,
    response_at TIMESTAMP,
    
    -- Moderation
    is_flagged BOOLEAN DEFAULT FALSE,
    is_visible BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(swap_id, rater_id) -- Each user can rate once per swap
);

-- Indexes for ratings
CREATE INDEX idx_ratings_swap ON ratings(swap_id);
CREATE INDEX idx_ratings_rater ON ratings(rater_id);
CREATE INDEX idx_ratings_rated ON ratings(rated_id);
CREATE INDEX idx_ratings_skill ON ratings(rated_skill_id);
CREATE INDEX idx_ratings_visible ON ratings(is_visible);

-- ============================================
-- 8. MESSAGES (پیام‌ها)
-- ============================================

CREATE TABLE conversations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Participants
    user1_id UUID REFERENCES users(id),
    user2_id UUID REFERENCES users(id),
    
    -- Related swap
    swap_id UUID REFERENCES swaps(id),
    
    -- Last message
    last_message_at TIMESTAMP,
    last_message_preview TEXT,
    
    -- Unread counts
    user1_unread_count INTEGER DEFAULT 0,
    user2_unread_count INTEGER DEFAULT 0,
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(user1_id, user2_id, swap_id)
);

CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE,
    
    sender_id UUID REFERENCES users(id),
    
    -- Content
    message_type VARCHAR(20) CHECK (message_type IN ('text', 'image', 'file', 'system')),
    content TEXT NOT NULL,
    
    -- Attachments
    attachment_url VARCHAR(500),
    attachment_type VARCHAR(50),
    
    -- Read status
    is_read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMP,
    
    -- Moderation
    is_flagged BOOLEAN DEFAULT FALSE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for messages
CREATE INDEX idx_conversations_user1 ON conversations(user1_id);
CREATE INDEX idx_conversations_user2 ON conversations(user2_id);
CREATE INDEX idx_conversations_swap ON conversations(swap_id);
CREATE INDEX idx_messages_conversation ON messages(conversation_id);
CREATE INDEX idx_messages_sender ON messages(sender_id);
CREATE INDEX idx_messages_created ON messages(created_at);

-- ============================================
-- 9. DISPUTES (اختلافات)
-- ============================================

CREATE TABLE disputes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    swap_id UUID REFERENCES swaps(id) ON DELETE CASCADE,
    
    -- Parties
    complainant_id UUID REFERENCES users(id), -- شاکی
    defendant_id UUID REFERENCES users(id),   -- متهم
    
    -- Dispute details
    dispute_type VARCHAR(30) CHECK (dispute_type IN (
        'quality',          -- کیفیت کار
        'no_show',          -- نیامدن
        'pricing',          -- اختلاف قیمت
        'behavior',         -- رفتار
        'other'
    )),
    
    description TEXT NOT NULL,
    evidence_urls TEXT[], -- Screenshots, photos, etc.
    
    -- Status
    status VARCHAR(20) CHECK (status IN (
        'pending',          -- در انتظار
        'under_review',     -- در حال بررسی
        'mediation',        -- میانجیگری
        'resolved',         -- حل شده
        'closed'            -- بسته شده
    )) DEFAULT 'pending',
    
    -- Resolution
    resolution_type VARCHAR(30) CHECK (resolution_type IN (
        'refund_full',      -- بازگشت کامل
        'refund_partial',   -- بازگشت جزئی
        'no_refund',        -- بدون بازگشت
        'compromise',       -- سازش
        'other'
    )),
    resolution_description TEXT,
    resolved_by UUID REFERENCES users(id), -- Mediator/Admin
    resolved_at TIMESTAMP,
    
    -- Coin adjustments
    complainant_coin_adjustment INTEGER DEFAULT 0,
    defendant_coin_adjustment INTEGER DEFAULT 0,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for disputes
CREATE INDEX idx_disputes_swap ON disputes(swap_id);
CREATE INDEX idx_disputes_complainant ON disputes(complainant_id);
CREATE INDEX idx_disputes_defendant ON disputes(defendant_id);
CREATE INDEX idx_disputes_status ON disputes(status);

-- ============================================
-- 10. NOTIFICATIONS (اعلانات)
-- ============================================

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    
    -- Type
    notification_type VARCHAR(30) CHECK (notification_type IN (
        'swap_request',
        'swap_accepted',
        'swap_rejected',
        'swap_completed',
        'swap_cancelled',
        'new_message',
        'rating_received',
        'coin_received',
        'dispute_opened',
        'dispute_resolved',
        'system_announcement'
    )),
    
    -- Content
    title VARCHAR(200) NOT NULL,
    body TEXT NOT NULL,
    
    -- Related entities
    related_user_id UUID REFERENCES users(id),
    related_swap_id UUID REFERENCES swaps(id),
    related_message_id UUID REFERENCES messages(id),
    
    -- Action
    action_url VARCHAR(500),
    
    -- Status
    is_read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMP,
    
    -- Push notification
    push_sent BOOLEAN DEFAULT FALSE,
    push_sent_at TIMESTAMP,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for notifications
CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_type ON notifications(notification_type);
CREATE INDEX idx_notifications_read ON notifications(is_read);
CREATE INDEX idx_notifications_created ON notifications(created_at);

-- ============================================
-- 11. PARENTAL CONTROLS (کنترل والدین)
-- ============================================

CREATE TABLE parental_approvals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    child_id UUID REFERENCES users(id) ON DELETE CASCADE,
    parent_id UUID REFERENCES users(id),
    swap_id UUID REFERENCES swaps(id),
    
    -- Status
    status VARCHAR(20) CHECK (status IN ('pending', 'approved', 'rejected')) DEFAULT 'pending',
    
    -- Response
    response_message TEXT,
    responded_at TIMESTAMP,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE trusted_contacts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    child_id UUID REFERENCES users(id) ON DELETE CASCADE,
    trusted_user_id UUID REFERENCES users(id),
    
    added_by UUID REFERENCES users(id), -- Parent who added
    
    is_active BOOLEAN DEFAULT TRUE,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX idx_parental_approvals_child ON parental_approvals(child_id);
CREATE INDEX idx_parental_approvals_parent ON parental_approvals(parent_id);
CREATE INDEX idx_trusted_contacts_child ON trusted_contacts(child_id);

-- ============================================
-- 12. PRICING HISTORY (تاریخچه قیمت‌گذاری)
-- ============================================

CREATE TABLE neighborhood_skill_pricing (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    neighborhood_id UUID REFERENCES neighborhoods(id),
    skill_id UUID REFERENCES skills(id),
    
    -- Week identification
    year INTEGER NOT NULL,
    week_number INTEGER NOT NULL,
    
    -- Calculated rates
    base_rate INTEGER NOT NULL,
    supply_demand_factor DECIMAL(3,2) DEFAULT 1.00,
    final_rate INTEGER NOT NULL,
    
    -- Stats for this period
    total_swaps INTEGER DEFAULT 0,
    total_providers INTEGER DEFAULT 0,
    total_requests INTEGER DEFAULT 0,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(neighborhood_id, skill_id, year, week_number)
);

-- Indexes
CREATE INDEX idx_pricing_neighborhood ON neighborhood_skill_pricing(neighborhood_id);
CREATE INDEX idx_pricing_skill ON neighborhood_skill_pricing(skill_id);
CREATE INDEX idx_pricing_period ON neighborhood_skill_pricing(year, week_number);

-- ============================================
-- 13. GAMIFICATION (بازی‌وارسازی)
-- ============================================

CREATE TABLE badges (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    name_fa VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    description_fa TEXT,
    description_en TEXT,
    
    icon_url VARCHAR(500),
    
    -- Requirements
    requirement_type VARCHAR(30) CHECK (requirement_type IN (
        'swaps_count',
        'rating_threshold',
        'skill_mastery',
        'community_contribution',
        'other'
    )),
    requirement_value INTEGER,
    
    -- Rarity
    rarity VARCHAR(20) CHECK (rarity IN ('common', 'rare', 'epic', 'legendary')),
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_badges (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    badge_id UUID REFERENCES badges(id),
    
    earned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(user_id, badge_id)
);

-- Indexes
CREATE INDEX idx_user_badges_user ON user_badges(user_id);
CREATE INDEX idx_user_badges_badge ON user_badges(badge_id);

-- ============================================
-- 14. NOTIFICATIONS (اطلاع‌رسانی‌ها)
-- ============================================

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    
    -- Notification Type
    type VARCHAR(50) CHECK (type IN (
        'swap_proposal',
        'swap_accepted',
        'swap_rejected',
        'swap_completed',
        'rating_received',
        'message_received',
        'dispute_opened',
        'dispute_resolved',
        'badge_earned',
        'skill_verified',
        'new_match',
        'general'
    )) NOT NULL,
    
    -- Content
    title_fa VARCHAR(200) NOT NULL,
    title_en VARCHAR(200) NOT NULL,
    body_fa TEXT NOT NULL,
    body_en TEXT NOT NULL,
    
    -- Relationship
    related_id UUID, -- ID of related swap, message, badge, etc.
    related_type VARCHAR(50), -- 'swap', 'message', 'badge', 'dispute', 'rating'
    
    -- Status
    is_read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMP,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_type ON notifications(type);
CREATE INDEX idx_notifications_is_read ON notifications(user_id, is_read);
CREATE INDEX idx_notifications_created ON notifications(created_at);
CREATE INDEX idx_notifications_related ON notifications(related_id, related_type);

-- ============================================
-- 15. SYSTEM SETTINGS (تنظیمات سیستم)
-- ============================================

CREATE TABLE system_settings (
    key VARCHAR(100) PRIMARY KEY,
    value TEXT NOT NULL,
    value_type VARCHAR(20) CHECK (value_type IN ('string', 'integer', 'boolean', 'json')),
    description TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default settings
INSERT INTO system_settings (key, value, value_type, description) VALUES
('coin_limit_negative_default', '-100', 'integer', 'Default negative coin limit for new users'),
('min_rating_for_verification', '4.0', 'string', 'Minimum rating needed for skill verification'),
('dispute_resolution_days', '7', 'integer', 'Days to resolve disputes'),
('parental_approval_timeout_hours', '48', 'integer', 'Hours for parent to approve/reject'),
('neighborhood_radius_km', '3', 'integer', 'Default neighborhood radius in km');

-- ============================================
-- VIEWS (ویوها)
-- ============================================

-- Active users with their primary skills
CREATE VIEW active_users_with_skills AS
SELECT 
    u.id,
    u.first_name,
    u.last_name,
    u.mobile_number,
    u.coin_balance,
    u.average_rating,
    u.neighborhood_id,
    n.name_fa as neighborhood_name,
    COUNT(us.id) as total_skills,
    u.total_swaps_given + u.total_swaps_received as total_swaps
FROM users u
LEFT JOIN neighborhoods n ON u.neighborhood_id = n.id
LEFT JOIN user_skills us ON u.id = us.user_id AND us.is_active = TRUE
WHERE u.is_active = TRUE AND u.deleted_at IS NULL
GROUP BY u.id, n.name_fa;

-- Skill demand by neighborhood
CREATE VIEW neighborhood_skill_demand AS
SELECT 
    n.id as neighborhood_id,
    n.name_fa as neighborhood_name,
    s.id as skill_id,
    s.name_fa as skill_name,
    COUNT(DISTINCT sw.requester_id) as unique_requesters,
    COUNT(sw.id) as total_requests,
    COUNT(DISTINCT us.user_id) as available_providers,
    CASE 
        WHEN COUNT(DISTINCT us.user_id) = 0 THEN 0
        ELSE COUNT(sw.id)::DECIMAL / COUNT(DISTINCT us.user_id)
    END as demand_supply_ratio
FROM neighborhoods n
CROSS JOIN skills s
LEFT JOIN swaps sw ON sw.skill_id = s.id
LEFT JOIN users u_req ON sw.requester_id = u_req.id AND u_req.neighborhood_id = n.id
LEFT JOIN user_skills us ON us.skill_id = s.id
LEFT JOIN users u_prov ON us.user_id = u_prov.id AND u_prov.neighborhood_id = n.id AND us.is_active = TRUE
WHERE sw.created_at > NOW() - INTERVAL '30 days' OR sw.created_at IS NULL
GROUP BY n.id, n.name_fa, s.id, s.name_fa;

-- ============================================
-- FUNCTIONS (توابع)
-- ============================================

-- Function to calculate user's trust score
CREATE OR REPLACE FUNCTION calculate_trust_score(user_id_param UUID)
RETURNS INTEGER AS $$
DECLARE
    trust_score INTEGER := 50; -- Start at 50
    avg_rating DECIMAL;
    total_swaps INTEGER;
    completion_rate DECIMAL;
    dispute_count INTEGER;
BEGIN
    -- Get user stats
    SELECT average_rating, (total_swaps_given + total_swaps_received)
    INTO avg_rating, total_swaps
    FROM users WHERE id = user_id_param;
    
    -- Rating contribution (0-30 points)
    IF avg_rating IS NOT NULL THEN
        trust_score := trust_score + ((avg_rating - 3) * 10)::INTEGER;
    END IF;
    
    -- Experience contribution (0-20 points)
    trust_score := trust_score + LEAST(total_swaps, 20);
    
    -- Completion rate contribution (0-20 points)
    SELECT 
        CASE 
            WHEN COUNT(*) = 0 THEN 0
            ELSE (COUNT(*) FILTER (WHERE status = 'completed')::DECIMAL / COUNT(*) * 20)::INTEGER
        END
    INTO completion_rate
    FROM swaps WHERE provider_id = user_id_param OR requester_id = user_id_param;
    
    trust_score := trust_score + completion_rate;
    
    -- Dispute penalty (-5 per dispute)
    SELECT COUNT(*) INTO dispute_count
    FROM disputes WHERE defendant_id = user_id_param;
    
    trust_score := trust_score - (dispute_count * 5);
    
    -- Cap between 0-100
    trust_score := GREATEST(0, LEAST(100, trust_score));
    
    RETURN trust_score;
END;
$$ LANGUAGE plpgsql;

-- Function to find nearby users with a skill
CREATE OR REPLACE FUNCTION find_nearby_providers(
    skill_id_param UUID,
    location_param GEOGRAPHY,
    max_distance_km DECIMAL DEFAULT 5.0,
    limit_param INTEGER DEFAULT 20
)
RETURNS TABLE (
    user_id UUID,
    full_name VARCHAR,
    distance_km DECIMAL,
    rating DECIMAL,
    hourly_rate INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        u.id,
        (u.first_name || ' ' || u.last_name)::VARCHAR,
        (ST_Distance(u.location, location_param) / 1000)::DECIMAL as distance_km,
        u.average_rating,
        COALESCE(us.custom_rate_per_hour, s.base_rate_per_hour) as hourly_rate
    FROM users u
    INNER JOIN user_skills us ON u.id = us.user_id
    INNER JOIN skills s ON us.skill_id = s.id
    WHERE us.skill_id = skill_id_param
        AND us.is_active = TRUE
        AND us.is_verified = TRUE
        AND u.is_active = TRUE
        AND u.deleted_at IS NULL
        AND ST_DWithin(u.location, location_param, max_distance_km * 1000)
    ORDER BY distance_km ASC, u.average_rating DESC
    LIMIT limit_param;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- TRIGGERS (تریگرها)
-- ============================================

-- Update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_skills_updated_at BEFORE UPDATE ON skills
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_swaps_updated_at BEFORE UPDATE ON swaps
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Update user stats after rating
CREATE OR REPLACE FUNCTION update_user_rating_stats()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE users SET
        average_rating = (
            SELECT AVG(rating)::DECIMAL(3,2)
            FROM ratings
            WHERE rated_id = NEW.rated_id AND is_visible = TRUE
        ),
        total_ratings = (
            SELECT COUNT(*)
            FROM ratings
            WHERE rated_id = NEW.rated_id AND is_visible = TRUE
        )
    WHERE id = NEW.rated_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_rating_insert AFTER INSERT ON ratings
    FOR EACH ROW EXECUTE FUNCTION update_user_rating_stats();

-- Update neighborhood user count
CREATE OR REPLACE FUNCTION update_neighborhood_user_count()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        UPDATE neighborhoods SET
            total_users = (SELECT COUNT(*) FROM users WHERE neighborhood_id = NEW.neighborhood_id AND deleted_at IS NULL),
            active_users = (SELECT COUNT(*) FROM users WHERE neighborhood_id = NEW.neighborhood_id AND is_active = TRUE AND deleted_at IS NULL)
        WHERE id = NEW.neighborhood_id;
    END IF;
    
    IF TG_OP = 'DELETE' OR (TG_OP = 'UPDATE' AND OLD.neighborhood_id != NEW.neighborhood_id) THEN
        UPDATE neighborhoods SET
            total_users = (SELECT COUNT(*) FROM users WHERE neighborhood_id = OLD.neighborhood_id AND deleted_at IS NULL),
            active_users = (SELECT COUNT(*) FROM users WHERE neighborhood_id = OLD.neighborhood_id AND is_active = TRUE AND deleted_at IS NULL)
        WHERE id = OLD.neighborhood_id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_user_neighborhood_change AFTER INSERT OR UPDATE OR DELETE ON users
    FOR EACH ROW EXECUTE FUNCTION update_neighborhood_user_count();

-- ============================================
-- SAMPLE DATA (داده‌های نمونه)
-- ============================================

-- Insert Iran
INSERT INTO countries (name_fa, name_en, code) VALUES ('ایران', 'Iran', 'IR');

-- Insert Tehran
INSERT INTO cities (country_id, name_fa, name_en, location)
SELECT id, 'تهران', 'Tehran', ST_GeogFromText('POINT(51.4231 35.7219)')
FROM countries WHERE code = 'IR';

-- Insert some districts
INSERT INTO districts (city_id, name_fa, name_en, district_number)
SELECT id, 'منطقه ۱', 'District 1', 1 FROM cities WHERE name_en = 'Tehran';

-- Insert a sample neighborhood (Niavaran)
INSERT INTO neighborhoods (district_id, name_fa, name_en, center_point)
SELECT id, 'نیاوران', 'Niavaran', ST_GeogFromText('POINT(51.4703 35.8156)')
FROM districts WHERE name_en = 'District 1';

-- Insert skill categories
INSERT INTO skill_categories (name_fa, name_en, icon, sort_order) VALUES
('فناوری اطلاعات', 'IT & Technology', 'computer', 1),
('خدمات فنی', 'Technical Services', 'tools', 2),
('زیبایی و سلامت', 'Beauty & Health', 'scissors', 3),
('آموزش', 'Education', 'book', 4),
('خانه و باغبانی', 'Home & Garden', 'home', 5),
('هنر و طراحی', 'Art & Design', 'palette', 6);

-- Insert some skills
INSERT INTO skills (category_id, name_fa, name_en, base_rate_per_hour, tool_cost_multiplier, min_age) VALUES
-- IT
((SELECT id FROM skill_categories WHERE name_en = 'IT & Technology'), 'برنامه‌نویسی', 'Programming', 38, 1.20, 16),
((SELECT id FROM skill_categories WHERE name_en = 'IT & Technology'), 'طراحی وب', 'Web Design', 30, 1.15, 16),
((SELECT id FROM skill_categories WHERE name_en = 'IT & Technology'), 'تعمیر کامپیوتر', 'Computer Repair', 25, 1.10, 18),
-- Technical
((SELECT id FROM skill_categories WHERE name_en = 'Technical Services'), 'لوله‌کشی', 'Plumbing', 22, 1.25, 20),
((SELECT id FROM skill_categories WHERE name_en = 'Technical Services'), 'برق‌کاری', 'Electrical Work', 24, 1.25, 20),
((SELECT id FROM skill_categories WHERE name_en = 'Technical Services'), 'نجاری', 'Carpentry', 20, 1.20, 18),
-- Beauty
((SELECT id FROM skill_categories WHERE name_en = 'Beauty & Health'), 'آرایشگری', 'Hairdressing', 10, 1.15, 18),
((SELECT id FROM skill_categories WHERE name_en = 'Beauty & Health'), 'آرایش و زیبایی', 'Makeup', 15, 1.15, 18),
-- Education
((SELECT id FROM skill_categories WHERE name_en = 'Education'), 'تدریس ریاضی', 'Math Tutoring', 15, 1.00, 16),
((SELECT id FROM skill_categories WHERE name_en = 'Education'), 'تدریس زبان انگلیسی', 'English Tutoring', 15, 1.00, 16),
-- Home
((SELECT id FROM skill_categories WHERE name_en = 'Home & Garden'), 'نظافت منزل', 'House Cleaning', 8, 1.05, 18),
((SELECT id FROM skill_categories WHERE name_en = 'Home & Garden'), 'آشپزی خانگی', 'Home Cooking', 10, 1.05, 16),
((SELECT id FROM skill_categories WHERE name_en = 'Home & Garden'), 'باغبانی', 'Gardening', 10, 1.10, 16),
-- Art
((SELECT id FROM skill_categories WHERE name_en = 'Art & Design'), 'طراحی گرافیک', 'Graphic Design', 28, 1.15, 16),
((SELECT id FROM skill_categories WHERE name_en = 'Art & Design'), 'عکاسی', 'Photography', 25, 1.30, 16);

-- ============================================
-- END OF SCHEMA
-- ============================================

COMMENT ON DATABASE postgres IS 'تهاترکو - Skill Bartering Platform';
