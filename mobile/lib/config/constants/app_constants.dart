class ApiConstants {
  static const String baseUrl = 'http://localhost:3000/api/v1';
  
  // Auth endpoints
  static const String requestOtp = '/auth/request-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String verifyNationalId = '/auth/verify-national-id';
  static const String completeProfile = '/auth/complete-profile';
  static const String resendOtp = '/auth/resend-otp';
  
  // User endpoints
  static const String userProfile = '/users/profile';
  static const String userSkills = '/users/skills';
  static const String userBalance = '/users/balance';
  static const String userTransactions = '/users/transactions';
  static const String nearbyProviders = '/users/nearby-providers';
  static const String neighborhood = '/users/neighborhood';
  
  // Swap endpoints
  static const String swaps = '/swaps';
  static const String swapsPending = '/swaps/pending';
  static const String swapsHistory = '/swaps/history';
  static const String swapCalculateRate = '/swaps/calculate-rate';
  
  // Skills endpoints
  static const String skills = '/skills';
  static const String skillsSearch = '/skills/search';
  static const String skillsRecommend = '/skills/recommend';
  
  // Conversations endpoints
  static const String conversations = '/conversations';
  static const String messages = '/conversations/{id}/messages';
  
  // Ratings endpoints
  static const String ratings = '/ratings';
  static const String ratingsBySwap = '/ratings/swap';
  
  // Notifications endpoints
  static const String notifications = '/notifications';
  
  // Badges endpoints
  static const String badges = '/badges';
  
  // Disputes endpoints
  static const String disputes = '/disputes';
  static const String disputesBySwap = '/disputes/swap';
  
  // Health check
  static const String health = '/health';
}

class AppConstants {
  // Coin system
  static const double defaultCoinLimit = -100;
  static const double coinMultiplier = 1.0;
  
  // Swap system
  static const int maxReviewLength = 500;
  static const int minReviewLength = 10;
  
  // Proficiency multipliers
  static const double apprenticeMultiplier = 0.7;
  static const double intermediateMultiplier = 1.0;
  static const double expertMultiplier = 1.3;
  static const double masterMultiplier = 1.5;
  
  // Age groups
  static const List<String> ageGroups = [
    'children', // 6-12
    'teens',    // 13-17
    'adults',   // 18-65
    'elderly',  // 65+
  ];
  
  // Rating limits
  static const int minRating = 1;
  static const int maxRating = 5;
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Distance
  static const double maxSearchDistance = 50.0; // km
  
  // Swap status
  static const String swapStatusPending = 'pending';
  static const String swapStatusActive = 'active';
  static const String swapStatusCompleted = 'completed';
  static const String swapStatusRejected = 'rejected';
  static const String swapStatusCanceled = 'canceled';
}

class StringConstants {
  // Auth
  static const String phoneRequired = 'شماره تلفن الزامی است';
  static const String invalidPhone = 'شماره تلفن نامعتبر است';
  static const String otpSent = 'کد تایید برای شما ارسال شد';
  static const String otpVerified = 'شماره تلفن تایید شد';
  static const String nationalIdRequired = 'شناسه ملی الزامی است';
  
  // General
  static const String loading = 'در حال بارگیری...';
  static const String error = 'خطایی رخ داد';
  static const String retry = 'تلاش مجدد';
  static const String cancel = 'انصراف';
  static const String confirm = 'تأیید';
  static const String delete = 'حذف';
  static const String edit = 'ویرایش';
  static const String save = 'ذخیره';
  
  // Skills
  static const String noSkills = 'مهارتی یافت نشد';
  static const String selectSkill = 'مهارت را انتخاب کنید';
  
  // Swaps
  static const String createSwap = 'ایجاد تبادل';
  static const String acceptSwap = 'پذیرش تبادل';
  static const String rejectSwap = 'رد تبادل';
  static const String completeSwap = 'تکمیل تبادل';
  
  // Chat
  static const String noMessages = 'پیامی موجود نیست';
  static const String typeMessage = 'پیام خود را بنویسید...';
  
  // Profile
  static const String myProfile = 'پروفایل من';
  static const String editProfile = 'ویرایش پروفایل';
  static const String mySkills = 'مهارت‌های من';
  static const String myBadges = 'نشان‌های من';
  static const String coinBalance = 'موجودی سکه';
}
