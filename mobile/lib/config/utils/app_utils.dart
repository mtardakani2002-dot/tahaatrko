import 'package:intl/intl.dart' as intl;

// ============ Validators ============

class AppValidators {
  /// Validate phone number
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'شماره تلفن الزامی است';
    }
    final normalized = value.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^(0|\+98)?9\d{9}$').hasMatch(normalized)) {
      return 'شماره تلفن نامعتبر است';
    }
    return null;
  }

  /// Validate OTP
  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'کد تایید الزامی است';
    }
    if (value.length != 6 || !value.isNumeric) {
      return 'کد تایید باید 6 رقم باشد';
    }
    return null;
  }

  /// Validate national ID
  static String? validateNationalId(String? value) {
    if (value == null || value.isEmpty) {
      return 'شماره ملی الزامی است';
    }
    final normalized = value.replaceAll(RegExp(r'\D'), '');
    if (normalized.length != 10) {
      return 'شماره ملی باید 10 رقم باشد';
    }
    return null;
  }

  /// Validate email
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'ایمیل الزامی است';
    }
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(value)) {
      return 'ایمیل نامعتبر است';
    }
    return null;
  }

  /// Validate password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'رمز عبور الزامی است';
    }
    if (value.length < 8) {
      return 'رمز عبور باید حداقل 8 کاراکتر باشد';
    }
    if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(value)) {
      return 'رمز عبور باید شامل حروف بزرگ، کوچک و اعداد باشد';
    }
    return null;
  }

  /// Validate required field
  static String? validateRequired(String? value, {String fieldName = 'فیلد'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName الزامی است';
    }
    return null;
  }

  /// Validate URL
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return 'آدرس URL الزامی است';
    }
    if (!Uri.tryParse(value)?.hasAbsolutePath ?? false) {
      return 'آدرس URL نامعتبر است';
    }
    return null;
  }

  /// Validate minimum length
  static String? validateMinLength(String? value, int minLength) {
    if (value == null || value.isEmpty) {
      return 'این فیلد الزامی است';
    }
    if (value.length < minLength) {
      return 'حداقل $minLength کاراکتر مجاز است';
    }
    return null;
  }

  /// Validate maximum length
  static String? validateMaxLength(String? value, int maxLength) {
    if (value != null && value.length > maxLength) {
      return 'حداکثر $maxLength کاراکتر مجاز است';
    }
    return null;
  }

  /// Validate range
  static String? validateRange(String? value, int min, int max) {
    if (value == null || value.isEmpty) {
      return 'این فیلد الزامی است';
    }
    final num = int.tryParse(value);
    if (num == null) {
      return 'مقدار باید عددی باشد';
    }
    if (num < min || num > max) {
      return 'مقدار باید بین $min و $max باشد';
    }
    return null;
  }
}

// ============ Formatters ============

class AppFormatters {
  /// Format phone number
  static String formatPhoneNumber(String phoneNumber) {
    var normalized = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (normalized.startsWith('+98')) {
      normalized = '0' + normalized.substring(3);
    } else if (normalized.startsWith('98')) {
      normalized = '0' + normalized.substring(2);
    }
    
    if (normalized.length == 11) {
      return '${normalized.substring(0, 4)} ${normalized.substring(4, 7)} ${normalized.substring(7)}';
    }
    return phoneNumber;
  }

  /// Format national ID
  static String formatNationalId(String nationalId) {
    final normalized = nationalId.replaceAll(RegExp(r'\D'), '');
    if (normalized.length == 10) {
      return '${normalized.substring(0, 3)}-${normalized.substring(3, 6)}-${normalized.substring(6, 9)}-${normalized.substring(9)}';
    }
    return nationalId;
  }

  /// Format currency (تومان)
  static String formatCurrency(num amount) {
    return intl.NumberFormat('#,##0', 'fa_IR').format(amount) + ' تومان';
  }

  /// Format number with comma separator
  static String formatNumber(num number) {
    return intl.NumberFormat('#,##0.##', 'fa_IR').format(number);
  }

  /// Format date to Persian format
  static String formatPersianDate(DateTime date) {
    return intl.DateFormat('yyyy/MM/dd', 'fa_IR').format(date);
  }

  /// Format date and time to Persian format
  static String formatPersianDateTime(DateTime dateTime) {
    return intl.DateFormat('yyyy/MM/dd HH:mm', 'fa_IR').format(dateTime);
  }

  /// Format duration
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  /// Convert English digits to Persian
  static String toPersianDigits(String input) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    
    var result = input;
    for (int i = 0; i < 10; i++) {
      result = result.replaceAll(english[i], persian[i]);
    }
    return result;
  }

  /// Convert Persian digits to English
  static String toEnglishDigits(String input) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    
    var result = input;
    for (int i = 0; i < 10; i++) {
      result = result.replaceAll(persian[i], english[i]);
    }
    return result;
  }

  /// Format file size
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}

// ============ Utilities ============

class AppUtils {
  /// Generate UUID (simple version)
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Get user initials
  static String getInitials(String firstName, String lastName) {
    return (firstName.isNotEmpty ? firstName[0].toUpperCase() : '') +
        (lastName.isNotEmpty ? lastName[0].toUpperCase() : '');
  }

  /// Get age group label
  static String getAgeGroupLabel(int age) {
    if (age >= 6 && age <= 12) {
      return 'کودک (۶-۱۲)';
    } else if (age >= 13 && age <= 17) {
      return 'نوجوان (۱۳-۱۷)';
    } else if (age >= 18 && age <= 65) {
      return 'بزرگسال (۱۸-۶۵)';
    } else if (age > 65) {
      return 'سالمند (۶۵+)';
    }
    return 'نامشخص';
  }

  /// Get proficiency label
  static String getProficiencyLabel(String proficiency) {
    switch (proficiency) {
      case 'apprentice':
        return 'شاگرد';
      case 'intermediate':
        return 'متوسط';
      case 'expert':
        return 'استاد';
      case 'master':
        return 'استادکار';
      default:
        return proficiency;
    }
  }

  /// Get proficiency multiplier
  static double getProficiencyMultiplier(String proficiency) {
    switch (proficiency) {
      case 'apprentice':
        return 0.7;
      case 'intermediate':
        return 1.0;
      case 'expert':
        return 1.3;
      case 'master':
        return 1.5;
      default:
        return 1.0;
    }
  }

  /// Get skill category icon
  static String getSkillCategoryIcon(String category) {
    const icons = {
      'تعمیرات': '🔧',
      'آموزش': '📚',
      'سلامت': '⚕️',
      'هنر': '🎨',
      'ورزش': '⚽',
      'آشپزی': '👨‍🍳',
      'حمل‌ونقل': '🚗',
      'نظافت': '🧹',
      'باغبانی': '🌱',
      'برق': '⚡',
      'لوله‌کشی': '🚰',
      'نجاری': '🪵',
      'صیانت': '🏠',
      'سایر': '📌',
    };
    return icons[category] ?? '📌';
  }

  /// Get rating color
  static String getRatingColor(double rating) {
    if (rating >= 4.5) {
      return '🟢'; // Green
    } else if (rating >= 3.5) {
      return '🟡'; // Yellow
    } else if (rating >= 2.5) {
      return '🟠'; // Orange
    } else {
      return '🔴'; // Red
    }
  }

  /// Get swap status label
  static String getSwapStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'در انتظار';
      case 'accepted':
        return 'پذیرفته شده';
      case 'completed':
        return 'تکمیل شده';
      case 'rejected':
        return 'رد شده';
      case 'canceled':
        return 'لغو شده';
      default:
        return status;
    }
  }

  /// Get gender label
  static String getGenderLabel(String? gender) {
    switch (gender) {
      case 'male':
        return 'مرد';
      case 'female':
        return 'زن';
      case 'other':
        return 'سایر';
      case 'prefer_not_to_say':
        return 'ترجیح می‌دهم نگویم';
      default:
        return 'نامشخص';
    }
  }

  /// Calculate distance in km between two coordinates
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }

  /// Parse error message from exception
  static String parseErrorMessage(dynamic error) {
    if (error is String) {
      return error;
    } else if (error is Exception) {
      return error.toString();
    } else {
      return 'خطای نامشخص رخ داد';
    }
  }

  /// Retry async operation
  static Future<T> retry<T>({
    required Future<T> Function() operation,
    int maxAttempts = 3,
    Duration delay = const Duration(seconds: 1),
  }) async {
    int attempts = 0;
    while (true) {
      try {
        return await operation();
      } catch (e) {
        attempts++;
        if (attempts >= maxAttempts) {
          rethrow;
        }
        await Future.delayed(delay);
      }
    }
  }

  /// Debounce function
  static Future<void> debounce(
    Future<void> Function() operation, {
    Duration delay = const Duration(milliseconds: 500),
  }) async {
    await Future.delayed(delay);
    await operation();
  }

  /// Check if string is Farsi
  static bool isFarsi(String text) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  }

  /// Check if string is English
  static bool isEnglish(String text) {
    return RegExp(r'[a-zA-Z]').hasMatch(text);
  }
}

// ============ Constants Helpers ============

class AppConstantsHelpers {
  /// Get proficiency levels
  static const List<String> proficiencyLevels = [
    'apprentice',
    'intermediate',
    'expert',
    'master',
  ];

  /// Get genders
  static const List<String> genders = [
    'male',
    'female',
    'other',
    'prefer_not_to_say',
  ];

  /// Get swap statuses
  static const List<String> swapStatuses = [
    'pending',
    'accepted',
    'completed',
    'rejected',
    'canceled',
  ];

  /// Get skill categories
  static const List<String> skillCategories = [
    'تعمیرات',
    'آموزش',
    'سلامت',
    'هنر',
    'ورزش',
    'آشپزی',
    'حمل‌ونقل',
    'نظافت',
    'باغبانی',
    'برق',
    'لوله‌کشی',
    'نجاری',
    'صیانت',
    'سایر',
  ];

  /// Get age groups
  static const List<Map<String, dynamic>> ageGroups = [
    {'label': 'کودک (۶-۱۲)', 'min': 6, 'max': 12},
    {'label': 'نوجوان (۱۳-۱۷)', 'min': 13, 'max': 17},
    {'label': 'بزرگسال (۱۸-۶۵)', 'min': 18, 'max': 65},
    {'label': 'سالمند (۶۵+)', 'min': 66, 'max': 150},
  ];
}
