import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import '../localization/localization.dart';

// ============ BuildContext Extensions ============

extension BuildContextX on BuildContext {
  /// Get AppLocalizations
  AppLocalizations get loc => AppLocalizations.of(this);

  /// Get media query data
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Get screen size
  Size get screenSize => mediaQuery.size;

  /// Get screen width
  double get screenWidth => screenSize.width;

  /// Get screen height
  double get screenHeight => screenSize.height;

  /// Get device padding
  EdgeInsets get devicePadding => mediaQuery.padding;

  /// Get device view insets (like keyboard height)
  EdgeInsets get viewInsets => mediaQuery.viewInsets;

  /// Get keyboard height
  double get keyboardHeight => viewInsets.bottom;

  /// Check if keyboard is visible
  bool get isKeyboardVisible => keyboardHeight > 0;

  /// Get text scale factor
  double get textScale => mediaQuery.textScaleFactor;

  /// Check if device is in landscape mode
  bool get isLandscape => screenSize.width > screenSize.height;

  /// Check if device is in portrait mode
  bool get isPortrait => !isLandscape;

  /// Get theme data
  ThemeData get theme => Theme.of(this);

  /// Get text theme
  TextTheme get textTheme => theme.textTheme;

  /// Get color scheme
  ColorScheme get colorScheme => theme.colorScheme;

  /// Check if dark mode is enabled
  bool get isDarkMode => theme.brightness == Brightness.dark;

  /// Pop with result
  void popWithResult<T>(T result) => Navigator.pop(this, result);

  /// Go to route
  Future<T?> goTo<T>(Widget page) async {
    return Navigator.push<T>(
      this,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  /// Go to route and replace
  Future<T?> goToReplacement<T>(Widget page) async {
    return Navigator.pushReplacement<T, T>(
      this,
      MaterialPageRoute(builder: (_) => page),
    );
  }
}

// ============ String Extensions ============

extension StringX on String {
  /// Check if string is empty or null
  bool get isEmpty => trim().isEmpty;

  /// Check if string is not empty
  bool get isNotEmpty => trim().isNotEmpty;

  /// Capitalize first letter
  String get capitalize {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }

  /// Convert to title case
  String get toTitleCase {
    return split(' ')
        .map((word) => word.capitalize)
        .join(' ');
  }

  /// Remove all whitespaces
  String get removeWhitespaces {
    return replaceAll(RegExp(r'\s+'), '');
  }

  /// Check if string is a valid email
  bool get isValidEmail {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(this);
  }

  /// Check if string is a valid phone number (Iranian format)
  bool get isValidPhoneNumber {
    return RegExp(r'^(0|\+98)?9\d{9}$').hasMatch(removeWhitespaces);
  }

  /// Normalize phone number (convert to 0989xxxxxx format)
  String get normalizePhoneNumber {
    var normalized = removeWhitespaces;
    if (normalized.startsWith('+98')) {
      normalized = '0' + normalized.substring(3);
    } else if (normalized.startsWith('98')) {
      normalized = '0' + normalized.substring(2);
    }
    return normalized;
  }

  /// Check if string is a valid national ID
  bool get isValidNationalId {
    return RegExp(r'^\d{10}$').hasMatch(removeWhitespaces);
  }

  /// Check if string contains only digits
  bool get isNumeric {
    return RegExp(r'^[0-9]+$').hasMatch(this);
  }

  /// Check if string is a URL
  bool get isUrl {
    return Uri.tryParse(this)?.hasAbsolutePath ?? false;
  }

  /// Truncate string to max length
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    return substring(0, maxLength - suffix.length) + suffix;
  }

  /// Get initials (e.g., "John Doe" -> "JD")
  String get initials {
    return split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase())
        .join()
        .substring(0, 2.clamp(0, 2));
  }
}

// ============ Int Extensions ============

extension IntX on int {
  /// Format as currency (تومان)
  String get toCurrency {
    return intl.NumberFormat('#,##0', 'fa_IR').format(this) + ' تومان';
  }

  /// Format with comma separator
  String get formatted {
    return intl.NumberFormat('#,##0', 'fa_IR').format(this);
  }

  /// Convert to Persian digits
  String get toPersianDigits {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    
    var result = toString();
    for (int i = 0; i < 10; i++) {
      result = result.replaceAll(english[i], persian[i]);
    }
    return result;
  }

  /// Check if number is positive
  bool get isPositive => this > 0;

  /// Check if number is negative
  bool get isNegative => this < 0;

  /// Check if number is zero
  bool get isZero => this == 0;

  /// Convert seconds to duration string
  String get toTimeDuration {
    final duration = Duration(seconds: this);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }
}

// ============ Double Extensions ============

extension DoubleX on double {
  /// Format as currency (تومان)
  String get toCurrency {
    return intl.NumberFormat('#,##0.00', 'fa_IR').format(this) + ' تومان';
  }

  /// Format with comma separator
  String get formatted {
    return intl.NumberFormat('#,##0.00', 'fa_IR').format(this);
  }

  /// Convert to Persian digits
  String get toPersianDigits {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    
    var result = toString();
    for (int i = 0; i < 10; i++) {
      result = result.replaceAll(english[i], persian[i]);
    }
    return result;
  }

  /// Round to decimal places
  double roundToDecimal(int places) {
    final mod = 10.0 ^ places;
    return (this * mod).round().toDouble() / mod;
  }
}

// ============ DateTime Extensions ============

extension DateTimeX on DateTime {
  /// Format as relative time (e.g., "2 hours ago")
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} سال پیش';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} ماه پیش';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} روز پیش';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ساعت پیش';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} دقیقه پیش';
    } else if (difference.inSeconds > 0) {
      return '${difference.inSeconds} ثانیه پیش';
    } else {
      return 'همین الان';
    }
  }

  /// Format as Persian date (e.g., "۱۴۰۳/۰۹/۱۵")
  String get toPersianDate {
    return intl.DateFormat('yyyy/MM/dd', 'fa_IR').format(this);
  }

  /// Format as Persian date and time
  String get toPersianDateTime {
    return intl.DateFormat('yyyy/MM/dd HH:mm', 'fa_IR').format(this);
  }

  /// Format as day of week
  String get dayOfWeek {
    const days = ['شنبه', 'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنج‌شنبه', 'جمعه'];
    return days[weekday % 7];
  }

  /// Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  /// Check if date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year && month == tomorrow.month && day == tomorrow.day;
  }
}

// ============ List Extensions ============

extension ListX<T> on List<T> {
  /// Check if list is empty
  bool get isEmpty => length == 0;

  /// Check if list is not empty
  bool get isNotEmpty => length > 0;

  /// Get first element or null
  T? get firstOrNull => isNotEmpty ? first : null;

  /// Get last element or null
  T? get lastOrNull => isNotEmpty ? last : null;

  /// Remove duplicates
  List<T> get unique {
    return toSet().toList();
  }

  /// Split list into chunks
  List<List<T>> chunk(int size) {
    final chunks = <List<T>>[];
    for (var i = 0; i < length; i += size) {
      chunks.add(sublist(i, i + size > length ? length : i + size));
    }
    return chunks;
  }
}

// ============ Map Extensions ============

extension MapX<K, V> on Map<K, V> {
  /// Convert map to query string
  String toQueryString() {
    return entries
        .map((e) => '${Uri.encodeComponent(e.key.toString())}=${Uri.encodeComponent(e.value.toString())}')
        .join('&');
  }

  /// Merge with another map
  Map<K, V> merge(Map<K, V> other) {
    final result = Map<K, V>.from(this);
    result.addAll(other);
    return result;
  }
}

// ============ Num Extensions ============

extension NumX on num {
  /// Check if number is in range
  bool inRange(num min, num max) {
    return this >= min && this <= max;
  }

  /// Clamp number to range
  num clamp(num min, num max) {
    if (this < min) return min;
    if (this > max) return max;
    return this;
  }

  /// Convert to Kelvin from Celsius
  double get celsiusToKelvin => (this as double) + 273.15;

  /// Convert to Fahrenheit from Celsius
  double get celsiusToFahrenheit => ((this as double) * 9 / 5) + 32;
}

// ============ Iterable Extensions ============

extension IterableX<T> on Iterable<T> {
  /// Find first matching element or return null
  T? findOrNull(bool Function(T) predicate) {
    try {
      return firstWhere(predicate);
    } catch (e) {
      return null;
    }
  }

  /// Map to list (shorthand)
  List<R> mapToList<R>(R Function(T) toElement) {
    return map(toElement).toList();
  }

  /// Join iterable to string with custom mapper
  String joinToString<R>({
    R Function(T)? mapper,
    String separator = ', ',
    String prefix = '',
    String suffix = '',
  }) {
    final mapped = mapper != null ? map(mapper).toList() : toList();
    return prefix + mapped.join(separator) + suffix;
  }
}
