import 'package:flutter/material.dart';

class AppLocalizations {
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  // ============ Home Strings ============
  String get home => 'خانه';
  String get quickActions => 'عملیات سریع';
  String get confirmLogout => 'آیا می‌خواهید خارج شوید؟';

  // ============ Auth Strings ============
  String get appName => 'تهاترکو';
  String get appSubtitle => 'تبادل مهارت در محله';
  
  String get welcome => 'خوش آمدید';
  String get phoneNumber => 'شماره تلفن';
  String get enterPhoneNumber => 'شماره تلفن خود را وارد کنید';
  String get otp => 'کد تایید';
  String get enterOtp => 'کد 6 رقمی را وارد کنید';
  String get resendOtp => 'ارسال مجدد کد';
  String get verifyPhone => 'تایید شماره تلفن';
  String get nationalId => 'شماره ملی';
  String get enterNationalId => 'شماره ملی خود را وارد کنید';
  String get verifyNationalId => 'تایید شماره ملی';
  String get continueText => 'ادامه';
  String get skip => 'رد کردن';
  String get login => 'ورود';
  String get logout => 'خروج';
  String get signup => 'ثبت نام';

  // ============ Profile Strings ============
  String get profile => 'پروفایل';
  String get editProfile => 'ویرایش پروفایل';
  String get name => 'نام';
  String get lastName => 'نام خانوادگی';
  String get bio => 'درباره من';
  String get age => 'سن';
  String get gender => 'جنسیت';
  String get location => 'موقعیت';
  String get neighborhood => 'محله';
  String get district => 'منطقه';
  String get city => 'شهر';
  String get country => 'کشور';
  String get avatar => 'عکس پروفایل';
  String get idDocument => 'سند شناسایی';
  String get uploadPhoto => 'آپلود عکس';
  String get changePhoto => 'تغییر عکس';
  String get removePhoto => 'حذف عکس';
  String get camera => 'دوربین';
  String get gallery => 'گالری';

  // ============ Skills Strings ============
  String get skills => 'مهارت‌ها';
  String get mySkills => 'مهارت‌های من';
  String get addSkill => 'افزودن مهارت';
  String get editSkill => 'ویرایش مهارت';
  String get deleteSkill => 'حذف مهارت';
  String get skillName => 'نام مهارت';
  String get skillCategory => 'دسته مهارت';
  String get skillDescription => 'توضیح';
  String get skillDetails => 'جزئیات مهارت';
  String get skillInfo => 'اطلاعات مهارت';
  String get providedSkills => 'مهارت‌های فراهم‌شده';
  String get requestSkill => 'درخواست مهارت';
  String get proficiency => 'سطح تخصص';
  String get apprentice => 'شاگرد';
  String get intermediate => 'متوسط';
  String get expert => 'استاد';
  String get masterExpert => 'استادکار';
  String get yearsOfExperience => 'سال تجربه';
  String get portfolio => 'نمونه کار';
  String get certification => 'گواهینامه';
  String get verified => 'تایید شده';
  String get pending => 'در انتظار';
  String get rejected => 'رد شده';
  String get provider => 'فراهم‌دهنده';
  String get reviews => 'نظرات';
  String get noResults => 'نتیجه‌ای یافت نشد';
  String get noSkills => 'مهارتی وجود ندارد';
  String get all => 'همه';

  // ============ Swap Strings ============
  String get swaps => 'تبادل‌ها';
  String get requestSwap => 'درخواست تبادل';
  String get mySwaps => 'تبادل‌های من';
  String get activeSwaps => 'تبادل‌های فعال';
  String get completedSwaps => 'تبادل‌های تکمیل شده';
  String get canceledSwaps => 'تبادل‌های لغو شده';
  String get requestedSkill => 'مهارت درخواستی';
  String get offeredSkill => 'مهارت پیشنهادی';
  String get coinRate => 'نرخ سکه';
  String get requesterCoins => 'سکه متقاضی';
  String get providerCoins => 'سکه ارائه‌دهنده';
  String get proposalTime => 'زمان پیشنهاد';
  String get acceptedTime => 'زمان پذیرش';
  String get completedTime => 'زمان اتمام';
  String get accept => 'پذیرش';
  String get reject => 'رد کردن';
  String get complete => 'اتمام';
  String get cancel => 'لغو';
  String get reason => 'دلیل';
  String get swapStatus => 'وضعیت تبادل';
  String get pending => 'در انتظار';
  String get accepted => 'پذیرفته شده';
  String get completed => 'تکمیل شده';
  String get rejected => 'رد شده';
  String get canceled => 'لغو شده';

  // ============ Coin System Strings ============
  String get coins => 'سکه';
  String get balance => 'موجودی';
  String get totalEarned => 'کل درآمد';
  String get totalSpent => 'کل هزینه';
  String get myBalance => 'موجودی من';
  String get transactions => 'تراکنش‌ها';
  String get transactionHistory => 'تاریخچه تراکنش‌ها';
  String get earned => 'درآمد';
  String get spent => 'هزینه';
  String get transfer => 'انتقال';
  String get received => 'دریافت';

  // ============ Chat Strings ============
  String get messages => 'پیام‌ها';
  String get conversations => 'گفتگو‌ها';
  String get chat => 'چت';
  String get sendMessage => 'ارسال پیام';
  String get typeMessage => 'پیام خود را بنویسید...';
  String get messageSent => 'پیام ارسال شد';
  String get messageFailed => 'ارسال ناموفق';
  String get deleteMessage => 'حذف پیام';
  String get editMessage => 'ویرایش پیام';
  String get unreadMessages => 'پیام‌های خوانده نشده';
  String get markAsRead => 'علامت‌گذاری به عنوان خوانده شده';
  String get online => 'آنلاین';
  String get offline => 'آفلاین';
  String get typing => 'در حال تایپ...';
  String get newMessage => 'پیام جدید';

  // ============ Notifications Strings ============
  String get notifications => 'اطلاعات';
  String get noNotifications => 'اطلاعی نیست';
  String get markAllAsRead => 'علامت‌گذاری تمام به عنوان خوانده شده';
  String get clearAll => 'پاک‌سازی همه';

  // ============ Badges Strings ============
  String get badges => 'نشان‌ها';
  String get achievements => 'دستاورد‌ها';
  String get newBadge => 'نشان جدید!';
  String get badgeEarned => 'شما نشان {badge} را کسب کردید';

  // ============ Rating Strings ============
  String get rating => 'امتیاز';
  String get rateUser => 'امتیازدهی کاربر';
  String get rateSkill => 'امتیازدهی مهارت';
  String get rateExperience => 'تجربه‌تان را ارزیابی کنید';
  String get submitRating => 'ارسال امتیاز';
  String get averageRating => 'میانگین امتیاز';
  String get ratingsCount => '{count} امتیاز';
  String get noRatings => 'بدون امتیاز';

  // ============ Errors Strings ============
  String get error => 'خطا';
  String get errorOccurred => 'خطایی رخ داد';
  String get tryAgain => 'تلاش مجدد';
  String get invalidPhoneNumber => 'شماره تلفن نامعتبر';
  String get invalidOtp => 'کد تایید نامعتبر';
  String get invalidNationalId => 'شماره ملی نامعتبر';
  String get networkError => 'خطای شبکه';
  String get serverError => 'خطای سرور';
  String get unauthorized => 'غیر مجاز';
  String get permissionDenied => 'دسترسی رد شد';
  String get fieldRequired => 'این فیلد الزامی است';
  String get invalidEmail => 'ایمیل نامعتبر';
  String get passwordMismatch => 'رمز عبور مطابقت ندارد';
  String get insufficientBalance => 'موجودی کافی نیست';
  String get userNotFound => 'کاربر یافت نشد';
  String get skillNotFound => 'مهارت یافت نشد';

  // ============ Common Strings ============
  String get loading => 'در حال بارگذاری...';
  String get success => 'موفقیت‌آمیز';
  String get failed => 'ناموفق';
  String get confirm => 'تایید';
  String get cancel => 'لغو';
  String get delete => 'حذف';
  String get save => 'ذخیره';
  String get close => 'بستن';
  String get back => 'بازگشت';
  String get next => 'بعدی';
  String get previous => 'قبلی';
  String get search => 'جستجو';
  String get filter => 'فیلتر';
  String get sort => 'مرتب‌سازی';
  String get settings => 'تنظیمات';
  String get help => 'کمک';
  String get about => 'درباره';
  String get privacyPolicy => 'خط‌مشی حریم خصوصی';
  String get termsOfService => 'شرایط خدمات';
  String get language => 'زبان';
  String get theme => 'تم';
  String get darkMode => 'حالت تاریک';
  String get lightMode => 'حالت روشن';
  String get version => 'نسخه';
  String get builtWith => 'ساخته شده با';

  // ============ Location Strings ============
  String get selectLocation => 'انتخاب موقعیت';
  String get currentLocation => 'موقعیت فعلی';
  String get useCurrentLocation => 'استفاده از موقعیت فعلی';
  String get distance => 'فاصله';
  String get kilometers => 'کیلومتر';
  String get nearby => 'نزدیک‌ترین';
  String get mapView => 'نمای نقشه';
  String get listView => 'نمای لیست';

  // ============ Gender Strings ============
  String get male => 'مرد';
  String get female => 'زن';
  String get other => 'سایر';
  String get preferNotToSay => 'ترجیح می‌دهم نگویم';

  // ============ Age Groups Strings ============
  String get ageGroup6_12 => '۶ تا ۱۲ سال';
  String get ageGroup13_17 => '۱۳ تا ۱۷ سال';
  String get ageGroup18_65 => '۱۸ تا ۶۵ سال';
  String get ageGroupOver65 => 'بیش از ۶۵ سال';

  // ============ Swap Workflow - Phase 4 ============
  // CreateSwapScreen
  String get createSwap => 'ایجاد تبادل';
  String get createSwapTitle => 'درخواست تبادل مهارت';
  String get selectedSkill => 'مهارت انتخاب‌شده';
  String get providerInfo => 'اطلاعات ارائه‌دهنده';
  String get providerName => 'نام ارائه‌دهنده';
  String get providerRating => 'امتیاز ارائه‌دهنده';
  String get duration => 'مدت زمان';
  String get durationHours => 'مدت (ساعات)';
  String get enterDuration => 'مدت زمان را وارد کنید';
  String get hours => 'ساعت';
  String get priceCalculation => 'محاسبه قیمت';
  String get baseRate => 'نرخ پایه';
  String get proficiencyMultiplier => 'ضریب تخصص';
  String get demandFactor => 'عامل تقاضا';
  String get ratingMultiplier => 'ضریب امتیاز';
  String get toolCost => 'هزینه ابزار/مواد';
  String get totalCost => 'هزینه کل';
  String get priceBreakdown => 'تفکیک قیمت';
  String get notes => 'یادداشت‌ها';
  String get enterNotes => 'توضیحات (اختیاری)';
  String get counterOffer => 'تبادل متقابل';
  String get selectCounterSkill => 'انتخاب مهارت در ازای مهارت';
  String get submitProposal => 'ارسال پیشنهاد';
  String get proposalSubmitted => 'پیشنهاد با موفقیت ارسال شد';
  String get proposalFailed => 'ارسال پیشنهاد ناموفق';

  // SwapDetailScreen
  String get swapDetail => 'جزئیات تبادل';
  String get swapDetails => 'جزئیات تبادل';
  String get requestedSkillInfo => 'اطلاعات مهارت درخواستی';
  String get offeredSkillInfo => 'اطلاعات مهارت پیشنهادی';
  String get requesterInfo => 'اطلاعات متقاضی';
  String get swapTimeline => 'خط‌زمانی تبادل';
  String get createdAt => 'ایجاد شده در';
  String get acceptedAt => 'پذیرفته شده در';
  String get completedAt => 'تکمیل شده در';
  String get rejectedAt => 'رد شده در';
  String get canceledAt => 'لغو شده در';
  String get swapStatus => 'وضعیت تبادل';
  String get statusPending => 'در انتظار پذیرش';
  String get statusActive => 'فعال';
  String get statusCompleted => 'تکمیل شده';
  String get statusRejected => 'رد شده';
  String get statusCanceled => 'لغو شده';
  String get acceptSwap => 'پذیرش تبادل';
  String get rejectSwap => 'رد کردن تبادل';
  String get completeSwap => 'تکمیل تبادل';
  String get cancelSwap => 'لغو تبادل';
  String get confirmCancelSwap => 'آیا می‌خواهید این تبادل را لغو کنید؟';
  String get cancelReason => 'دلیل لغو';
  String get contactProvider => 'تماس با ارائه‌دهنده';
  String get reportProblem => 'گزارش مشکل';
  String get proofPhotos => 'عکس‌های اثبات';
  String get uploadProof => 'آپلود عکس اثبات';
  String get swapReviews => 'نظرات این تبادل';
  String get swapNotFound => 'تبادل یافت نشد';
  String get swapCanceled => 'تبادل لغو شد';
  String get swapCompleted => 'تبادل با موفقیت تکمیل شد';
  String get swapRejected => 'تبادل رد شد';
  String get swapActions => 'اقدامات';
  String get timeline => 'خط‌زمانی';
  String get uploadProofPhotos => 'آپلود عکس‌های اثبات';
  String get viewRatings => 'مشاهده امتیازات';
  String get swapProof => 'اثبات تبادل';
  String get noProofYet => 'هیچ اثبات‌ی هنوز آپلود نشده';
  String get confirmAcceptSwap => 'آیا می‌خواهید این تبادل را پذیرفته بفرمایید؟';
  String get confirmRejectSwap => 'آیا می‌خواهید این تبادل را رد کنید؟';
  String get confirmCompleteSwap => 'آیا می‌خواهید این تبادل را تکمیل کنید؟';
  String get swapAcceptedSuccessfully => 'تبادل با موفقیت پذیرفته شد';
  String get swapRejectedSuccessfully => 'تبادل با موفقیت رد شد';
  String get swapCompletedSuccessfully => 'تبادل با موفقیت تکمیل شد';

  // RatingScreen
  String get rateSwap => 'امتیازدهی تبادل';
  String get ratingTitle => 'نظر شما را به اشتراک بگذارید';
  String get ratingDescription => 'تجربه‌تان را ارزیابی کنید';
  String get yourRating => 'امتیاز شما';
  String get selectRating => 'امتیاز را انتخاب کنید';
  String get ratingExcellent => 'عالی';
  String get ratingGood => 'خوب';
  String get ratingAverage => 'متوسط';
  String get ratingPoor => 'ضعیف';
  String get ratingVeryPoor => 'بسیار ضعیف';
  String get reviewComment => 'نظر';
  String get enterReview => 'نظر خود را بنویسید (اختیاری)';
  String get characterCount => '{current}/{max} کاراکتر';
  String get tags => 'برچسب‌ها';
  String get tagOnTime => 'به موقع';
  String get tagRecommended => 'پیشنهادی';
  String get tagPolite => 'رفتار مناسب';
  String get tagExplained => 'توضیح کامل';
  String get submitReview => 'ارسال نظر';
  String get skipRating => 'نه اکنون';
  String get ratingSubmitted => 'نظر شما با موفقیت ثبت شد';
  String get ratingFailed => 'ثبت نظر ناموفق';
  String get editReview => 'ویرایش نظر';
  String get deleteReview => 'حذف نظر';
  String get yourReview => 'نظر شما';
  String get reviewedBy => 'نظر از {name}';
  String get replyToReview => 'پاسخ به نظر';

  // SwapHistoryScreen
  String get swapHistory => 'تاریخچه تبادل‌ها';
  String get swapHistoryTitle => 'تمام تبادل‌های شما';
  String get swapFilter => 'فیلتر تبادل‌ها';
  String get swapSort => 'مرتب‌سازی';
  String get filterByStatus => 'فیلتر براساس وضعیت';
  String get filterByType => 'فیلتر براساس نوع';
  String get filterByDate => 'فیلتر براساس تاریخ';
  String get swapTypeGiven => 'تبادل‌های داده‌شده';
  String get swapTypeReceived => 'تبادل‌های دریافت‌شده';
  String get swapTypeAll => 'همه تبادل‌ها';
  String get sortNewest => 'جدیدترین';
  String get sortOldest => 'قدیمی‌ترین';
  String get sortHighestCoin => 'بیشترین سکه';
  String get sortLowestCoin => 'کمترین سکه';
  String get noSwapHistory => 'تاریخ تبادل خالی است';
  String get swapDate => 'تاریخ تبادل';
  String get swapAmount => 'مبلغ';
  String get searchSwaps => 'جستجو در تبادل‌ها';
  String get thisMonth => 'این ماه';
  String get thisYear => 'این سال';
  String get allTime => 'تمام دوره';
  String get noSwapsFound => 'تبادلی یافت نشد';
  String get searchBySkillName => 'جستجو براساس نام مهارت';
  String get status => 'وضعیت';
  String get type => 'نوع';
  String get sort => 'مرتب‌سازی';
  String get clearFilters => 'حذف فیلترها';
  String get given => 'داده‌شده';
  String get received => 'دریافت‌شده';
  String get loadMore => 'بارگذاری بیشتر';
  String get proposed => 'پیشنهاد شده';
  String get accepted => 'پذیرفته شده';
  String get completed => 'تکمیل شده';
  String get cancelled => 'لغو شده';
  String get newest => 'جدیدترین';
  String get oldest => 'قدیمی‌ترین';
  String get hours => 'ساعت';
  String get coin => 'سکه';
  String get noSwapsFoundSubtitle => 'تبادلی براساس معیارهای انتخاب‌شده یافت نشد';
  
  // CreateSwapScreen - Additional
  String get proposedCoins => 'سکه‌های پیشنهادی';
  String get finalCoins => 'سکه‌های نهایی';
  String get hour => 'ساعت';
  String get swapProposalSent => 'پیشنهاد تبادل ارسال شد';
  String get errorSubmittingProposal => 'خطا در ارسال پیشنهاد';
  String get enterValidDuration => 'مدت‌زمان معتبر وارد کنید';
  String get enterCoin => 'مقدار سکه را وارد کنید';
  String get errorCalculatingRate => 'خطا در محاسبه نرخ';
  String get swapNotFound => 'تبادل یافت نشد';


}\n\nclass _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {\n  const _AppLocalizationsDelegate();\n\n  @override\n  bool isSupported(Locale locale) {\n    return locale.languageCode == 'fa';\n  }\n\n  @override\n  Future<AppLocalizations> load(Locale locale) async {\n    return AppLocalizations();\n  }\n\n  @override\n  bool shouldReload(_AppLocalizationsDelegate old) {\n    return false;\n  }\n}\n\nextension AppLocalizationsX on BuildContext {\n  AppLocalizations get loc => AppLocalizations.of(this);\n}\n