// User Types
export interface User {
  id: string;
  mobile_number: string;
  national_id: string;
  first_name: string;
  last_name: string;
  password_hash?: string;
  is_verified: boolean;
  is_active: boolean;
  birth_date: Date;
  gender: 'male' | 'female' | 'other';
  age_group: 'child' | 'teen' | 'adult' | 'elderly';
  avatar_url?: string;
  bio?: string;
  neighborhood_id?: string;
  coin_balance: number;
  average_rating: number;
  total_ratings: number;
  trust_score: number;
  total_swaps_given: number;
  total_swaps_received: number;
  id_verified: boolean;
  parent_user_id?: string;
  created_at: Date;
  updated_at: Date;
}

// Skill Types
export interface Skill {
  id: string;
  category_id: string;
  name_fa: string;
  name_en: string;
  description_fa?: string;
  description_en?: string;
  base_rate_per_hour: number;
  tool_cost_multiplier: number;
  min_age: number;
  max_age?: number;
  requires_certification: boolean;
  requires_portfolio: boolean;
  requires_test: boolean;
  is_active: boolean;
}

export type ProficiencyLevel = 'apprentice' | 'intermediate' | 'master' | 'grandmaster';

export interface UserSkill {
  id: string;
  user_id: string;
  skill_id: string;
  proficiency_level: ProficiencyLevel;
  proficiency_multiplier: number;
  is_verified: boolean;
  verified_by?: string;
  verified_at?: Date;
  portfolio_url?: string;
  certificate_urls?: string[];
  description?: string;
  custom_rate_per_hour?: number;
  total_swaps: number;
  average_rating: number;
  is_active: boolean;
  created_at: Date;
  updated_at: Date;
}

// Swap Types
export type SwapStatus = 'pending' | 'negotiating' | 'accepted' | 'in_progress' | 'completed' | 'cancelled' | 'disputed';

export interface Swap {
  id: string;
  requester_id: string;
  provider_id: string;
  skill_id: string;
  duration_hours: number;
  coin_amount: number;
  coin_per_hour: number;
  system_suggested_rate?: number;
  provider_proposed_rate?: number;
  final_agreed_rate?: number;
  status: SwapStatus;
  description?: string;
  location_type?: string;
  location_address?: string;
  scheduled_at?: Date;
  started_at?: Date;
  completed_at?: Date;
  requester_rated: boolean;
  provider_rated: boolean;
  created_at: Date;
  updated_at: Date;
}

// Transaction Types
export type TransactionType = 'swap_payment' | 'swap_refund' | 'system_bonus' | 'penalty' | 'adjustment' | 'initial_balance';

export interface Transaction {
  id: string;
  from_user_id?: string;
  to_user_id?: string;
  amount: number;
  transaction_type: TransactionType;
  swap_id?: string;
  from_user_balance_after?: number;
  to_user_balance_after?: number;
  description?: string;
  metadata?: Record<string, any>;
  created_at: Date;
}

// Rating Types
export interface Rating {
  id: string;
  swap_id: string;
  rater_id: string;
  rated_id: string;
  rated_skill_id: string;
  rating: number;
  quality_rating: number;
  punctuality_rating: number;
  communication_rating: number;
  review_text?: string;
  response_text?: string;
  is_visible: boolean;
  created_at: Date;
}

// Message Types
export interface Message {
  id: string;
  conversation_id: string;
  sender_id: string;
  message_type: 'text' | 'image' | 'file' | 'system';
  content: string;
  attachment_url?: string;
  is_read: boolean;
  read_at?: Date;
  created_at: Date;
}

export interface Conversation {
  id: string;
  user1_id: string;
  user2_id: string;
  swap_id?: string;
  last_message_at?: Date;
  last_message_preview?: string;
  user1_unread_count: number;
  user2_unread_count: number;
  is_active: boolean;
  created_at: Date;
}

// Neighborhood Types
export interface Neighborhood {
  id: string;
  district_id: string;
  name_fa: string;
  name_en: string;
  total_users: number;
  active_users: number;
  total_swaps: number;
  created_at: Date;
}

// Request/Response Types
export interface AuthPayload {
  id: string;
  mobile_number: string;
  age_group: string;
  neighborhood_id?: string;
}

export interface ApiResponse<T> {
  success: boolean;
  message?: string;
  data?: T;
  error?: string;
  timestamp: Date;
}

export interface PaginationParams {
  page: number;
  limit: number;
  offset: number;
}

export interface PaginatedResponse<T> {
  data: T[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    pages: number;
  };
}

// Dispute Types
export type DisputeType = 'quality' | 'no_show' | 'pricing' | 'behavior' | 'other';
export type DisputeStatus = 'pending' | 'under_review' | 'mediation' | 'resolved' | 'closed';
export type ResolutionType = 'refund_full' | 'refund_partial' | 'no_refund' | 'compromise' | 'other';

export interface Dispute {
  id: string;
  swap_id: string;
  complainant_id: string;
  defendant_id: string;
  dispute_type: DisputeType;
  description: string;
  status: DisputeStatus;
  resolution_type?: ResolutionType;
  resolved_at?: Date;
  complainant_coin_adjustment: number;
  defendant_coin_adjustment: number;
  created_at: Date;
  updated_at: Date;
}
