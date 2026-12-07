// ============ API Endpoints ============

class ApiEndpoints {
  // Base URLs
  static const String baseUrl = 'http://localhost:3000/api/v1';
  static const String healthUrl = 'http://localhost:3000/health';

  // Auth endpoints
  static const String authRequestOtp = '/auth/request-otp';
  static const String authVerifyOtp = '/auth/verify-otp';
  static const String authVerifyNationalId = '/auth/verify-national-id';
  static const String authLogin = '/auth/login';
  static const String authLogout = '/auth/logout';
  static const String authRefreshToken = '/auth/refresh-token';

  // User endpoints
  static const String usersProfile = '/users/profile';
  static const String usersUpdateProfile = '/users/profile';
  static const String usersUploadAvatar = '/users/avatar';
  static const String usersUploadIdDocument = '/users/id-document';
  static const String usersBalance = '/users/balance';
  static const String usersTransactionHistory = '/users/transaction-history';
  static const String usersNearbyProviders = '/users/nearby-providers';
  static const String usersSkills = '/users/skills';
  static const String usersAddSkill = '/users/skills';
  static const String usersUpdateSkill = '/users/skills/:skillId';
  static const String usersDeleteSkill = '/users/skills/:skillId';
  static const String usersVerification = '/users/verification';
  static const String usersUpdateVerification = '/users/verification';

  // Skill endpoints
  static const String skillsAll = '/skills';
  static const String skillsSearch = '/skills/search';
  static const String skillDetails = '/skills/:skillId';
  static const String skillCategories = '/skills/categories';
  static const String skillNeighborhoodPricing = '/skills/:skillId/neighborhood-pricing';
  static const String skillRecommendations = '/skills/recommendations';

  // Swap endpoints
  static const String swapsCreate = '/swaps';
  static const String swapsList = '/swaps';
  static const String swapsDetails = '/swaps/:swapId';
  static const String swapsAccept = '/swaps/:swapId/accept';
  static const String swapsReject = '/swaps/:swapId/reject';
  static const String swapsComplete = '/swaps/:swapId/complete';
  static const String swapsCancel = '/swaps/:swapId/cancel';
  static const String swapsCalculateRate = '/swaps/calculate-rate';

  // Rating endpoints
  static const String ratingsCreate = '/ratings';
  static const String ratingsList = '/ratings';
  static const String ratingsUser = '/ratings/user/:userId';
  static const String ratingsSkill = '/ratings/skill/:skillId';

  // Conversation endpoints
  static const String conversationsList = '/conversations';
  static const String conversationsCreate = '/conversations';
  static const String conversationsDetails = '/conversations/:conversationId';
  static const String conversationsDelete = '/conversations/:conversationId';
  static const String conversationsSearch = '/conversations/search';

  // Message endpoints
  static const String messagesSend = '/conversations/:conversationId/messages';
  static const String messagesGet = '/conversations/:conversationId/messages';
  static const String messagesMarkRead = '/conversations/:conversationId/messages/mark-read';
  static const String messagesMarkAllRead = '/conversations/:conversationId/messages/mark-all-read';
  static const String messagesUnreadCount = '/conversations/:conversationId/messages/unread-count';
  static const String messagesSearch = '/conversations/:conversationId/messages/search';

  // Notification endpoints
  static const String notificationsAll = '/notifications';
  static const String notificationsCreate = '/notifications';
  static const String notificationsMarkRead = '/notifications/mark-read';
  static const String notificationsMarkAllRead = '/notifications/mark-all-read';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static const String notificationsDelete = '/notifications/:notificationId';

  // Badge endpoints
  static const String badgesAll = '/badges';
  static const String badgesUser = '/badges/user/:userId';
  static const String badgesLeaderboard = '/badges/leaderboard';

  // Dispute endpoints
  static const String disputesCreate = '/disputes';
  static const String disputesGet = '/disputes/:disputeId';
  static const String disputesResolve = '/disputes/:disputeId/resolve';
  static const String disputesAddEvidence = '/disputes/:disputeId/evidence';

  // File upload endpoints
  static const String uploadAvatar = '/users/avatar';
  static const String uploadIdDocument = '/users/id-document';
  static const String uploadPortfolio = '/users/portfolio';
}

// ============ Storage Keys ============

class StorageKeys {
  // User data
  static const String userId = 'user_id';
  static const String userToken = 'user_token';
  static const String userRefreshToken = 'user_refresh_token';
  static const String userProfile = 'user_profile';
  static const String userPhoneNumber = 'user_phone_number';

  // Settings
  static const String theme = 'theme_mode';
  static const String language = 'language';
  static const String fontSize = 'font_size';
  static const String notificationsEnabled = 'notifications_enabled';
  static const String soundEnabled = 'sound_enabled';
  static const String vibrationEnabled = 'vibration_enabled';

  // Preferences
  static const String lastLocation = 'last_location';
  static const String selectedNeighborhood = 'selected_neighborhood';
  static const String recentSearches = 'recent_searches';
  static const String favoriteSkills = 'favorite_skills';
  static const String favoriteProviders = 'favorite_providers';

  // Cache
  static const String skillsCache = 'skills_cache';
  static const String usersCache = 'users_cache';
  static const String ratingsCache = 'ratings_cache';

  // App data
  static const String firstLaunch = 'first_launch';
  static const String appVersion = 'app_version';
  static const String lastUpdateCheck = 'last_update_check';
}

// ============ Network Constants ============

class NetworkConstants {
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  static const int sendTimeout = 30000; // 30 seconds

  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  static const String contentTypeJson = 'application/json';
  static const String contentTypeMultipart = 'multipart/form-data';

  static const int maxUploadSize = 52428800; // 50 MB
  static const int maxImageSize = 10485760; // 10 MB
  static const int maxAvatarSize = 5242880; // 5 MB

  static const String userAgent = 'TahaatRoko/1.0.0 (Flutter)';
}

// ============ UI Constants ============

class UiConstants {
  // Spacing
  static const double spacingXs = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXl = 32.0;
  static const double spacingXxl = 48.0;

  // Radius
  static const double radiusXs = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusCircle = 50.0;

  // Elevation
  static const double elevationS = 1.0;
  static const double elevationM = 4.0;
  static const double elevationL = 8.0;

  // Animation durations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // Icon sizes
  static const double iconSizeXs = 16.0;
  static const double iconSizeS = 20.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXl = 48.0;

  // Button sizes
  static const double buttonHeightSmall = 32.0;
  static const double buttonHeightMedium = 40.0;
  static const double buttonHeightLarge = 48.0;
  static const double buttonHeightXlarge = 56.0;

  // Text field height
  static const double textFieldHeight = 48.0;

  // Card sizes
  static const double cardMinWidth = 100.0;
  static const double cardMinHeight = 80.0;

  // Dialog
  static const double dialogMaxWidth = 320.0;
  static const double dialogBorderRadius = 12.0;

  // Bottom sheet
  static const double bottomSheetCornerRadius = 20.0;
}

// ============ Time Constants ============

class TimeConstants {
  static const Duration tokenRefreshThreshold = Duration(minutes: 5);
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration debounceDelay = Duration(milliseconds: 500);
  static const Duration throttleDelay = Duration(milliseconds: 300);
  static const Duration splashScreenDuration = Duration(seconds: 3);
  static const Duration messageCacheExpiry = Duration(hours: 24);
  static const Duration dataCacheExpiry = Duration(hours: 2);
}

// ============ Validation Constants ============

class ValidationConstants {
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 50;
  static const int minSkillNameLength = 3;
  static const int maxSkillNameLength = 100;
  static const int minDescriptionLength = 10;
  static const int maxDescriptionLength = 1000;
  static const int phoneNumberLength = 11;
  static const int nationalIdLength = 10;
  static const int otpLength = 6;

  static const String phoneNumberPattern = r'(0|\+98)?9\d{9}';
  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String urlPattern = r'https?://[^\s]+';
}

// ============ Coin Economy Constants ============

class CoinConstants {
  static const double defaultRate = 100.0; // Base rate
  static const double minimumRate = 10.0;
  static const double maximumRate = 10000.0;

  // Proficiency multipliers
  static const double apprenticeMultiplier = 0.7;
  static const double intermediateMultiplier = 1.0;
  static const double expertMultiplier = 1.3;
  static const double masterMultiplier = 1.5;

  // Coin balance limits
  static const double defaultNegativeLimit = -100.0;
  static const double maximumNegativeLimit = -500.0;

  // Market factors
  static const double minDemandFactor = -0.3; // -30%
  static const double maxDemandFactor = 0.5; // +50%

  // Rating factor
  static const double minRatingMultiplier = 0.8;
  static const double maxRatingMultiplier = 1.3;

  // Tool/material multipliers
  static const double toolMultiplierLow = 0.9;
  static const double toolMultiplierMedium = 1.1;
  static const double toolMultiplierHigh = 1.3;
}

// ============ Pagination Constants ============

class PaginationConstants {
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  static const int minPageSize = 5;
  static const int initialPage = 1;
}

// ============ Location Constants ============

class LocationConstants {
  // Iran coordinates
  static const double iranLatitude = 32.4279;
  static const double iranLongitude = 53.6880;

  // Geolocation
  static const double defaultLocationAccuracy = 100.0;
  static const double minLocationAccuracy = 50.0;
  static const double maxSearchRadius = 50.0; // km
  static const double defaultSearchRadius = 5.0; // km

  // Map
  static const double defaultMapZoom = 15.0;
  static const double minMapZoom = 5.0;
  static const double maxMapZoom = 20.0;
}

// ============ Image Constants ============

class ImageConstants {
  static const int avatarSize = 400;
  static const int avatarQuality = 80;

  static const int portfolioWidth = 800;
  static const int portfolioHeight = 600;
  static const int portfolioQuality = 75;

  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp'
  ];
  static const List<String> allowedDocumentExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png'
  ];
}

// ============ Badge Constants ============

class BadgeConstants {
  static const int minSwapsForExperiencedBadge = 10;
  static const int minRatingForTrustedBadge = 4.5;
  static const int minSwapsForPowerUserBadge = 50;
  static const int minSkillsForSpecialistBadge = 5;

  static const Map<String, String> badgeDescriptions = {
    'experienced': 'تعداد تعاملات ۱۰ یا بیشتر',
    'trusted': 'امتیاز ۴.۵ یا بیشتر',
    'power_user': 'تعداد تعاملات ۵۰ یا بیشتر',
    'specialist': 'تعداد مهارت‌ها ۵ یا بیشتر',
  };
}

// ============ Error Constants ============

class ErrorConstants {
  static const String unknownError = 'خطای نامشخص رخ داد';
  static const String networkError = 'خطای اتصال به شبکه';
  static const String timeoutError = 'درخواست به مدت زمان مشخصی پاسخ نداد';
  static const String unauthorizedError = 'عدم دسترسی - لطفاً دوباره وارد شوید';
  static const String forbiddenError = 'دسترسی به این منبع ممنوع است';
  static const String notFoundError = 'منبع مورد نظر یافت نشد';
  static const String validationError = 'اطلاعات وارد شده نامعتبر است';
  static const String serverError = 'خطای سرور - لطفاً بعداً امتحان کنید';
}

// ============ Feature Flags ============

class FeatureFlags {
  static const bool enableNotifications = true;
  static const bool enableChat = true;
  static const bool enableRatings = true;
  static const bool enableDisputes = true;
  static const bool enableBadges = true;
  static const bool enableLocation = true;
  static const bool enableOfflineMode = false; // Planned for future
  static const bool enableVideoCall = false; // Planned for future
  static const bool enableAI = false; // Planned for future
}

// ============ Debug Constants ============

class DebugConstants {
  static const bool enableLogging = true;
  static const bool enableNetworkLogging = true;
  static const bool enablePerformanceLogging = true;
  static const bool mockApiResponses = false;
  static const String mockApiDelay = '500'; // milliseconds
}
