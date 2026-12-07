import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/constants/app_config_constants.dart';
import '../../config/extensions/app_extensions.dart';
import '../../config/localization/localization.dart';
import '../../config/theme/app_theme.dart';
import '../../config/ui/app_widgets.dart';
import '../../config/utils/app_utils.dart';
import '../../providers/app_providers.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String phoneNumber;

  const OtpVerificationScreen({
    Key? key,
    required this.phoneNumber,
  }) : super(key: key);

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  late List<TextEditingController> _otpControllers;
  late List<FocusNode> _otpFocusNodes;
  bool _isLoading = false;
  String? _errorMessage;
  int _secondsRemaining = 120;
  late DateTime _expiryTime;

  @override
  void initState() {
    super.initState();
    _otpControllers =
        List.generate(ValidationConstants.otpLength, (_) => TextEditingController());
    _otpFocusNodes =
        List.generate(ValidationConstants.otpLength, (_) => FocusNode());
    _expiryTime = DateTime.now().add(const Duration(seconds: 120));
    _startCountdown();
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _otpFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _secondsRemaining--;
          if (_secondsRemaining <= 0) {
            _secondsRemaining = 0;
          } else {
            _startCountdown();
          }
        });
      }
    });
  }

  Future<void> _handleOtpChange(int index, String value) async {
    setState(() => _errorMessage = null);

    if (value.isNotEmpty && index < ValidationConstants.otpLength - 1) {
      _otpFocusNodes[index + 1].requestFocus();
    }

    // Check if all fields are filled
    if (index == ValidationConstants.otpLength - 1 && value.isNotEmpty) {
      _handleVerifyOtp();
    }
  }

  Future<void> _handleVerifyOtp() async {
    final otp =
        _otpControllers.map((c) => c.text).join().trim();

    // Validate
    final validation = AppValidators.validateOtp(otp);
    if (validation != null) {
      setState(() => _errorMessage = validation);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepository = ref.read(authRepositoryProvider);
      final result = await authRepository.verifyOtp(
        phoneNumber: widget.phoneNumber,
        otp: otp,
      );

      if (result) {
        // Navigate to national ID verification
        if (mounted) {
          context.pushNamed(
            'national_id_verification',
            extra: {'phoneNumber': widget.phoneNumber},
          );
        }
      } else {
        setState(() => _errorMessage = 'کد تایید نامعتبر است');
        // Clear OTP fields
        for (var controller in _otpControllers) {
          controller.clear();
        }
        _otpFocusNodes[0].requestFocus();
      }
    } catch (e) {
      setState(() => _errorMessage = AppUtils.parseErrorMessage(e));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleResendOtp() async {
    setState(() => _isLoading = true);

    try {
      final authRepository = ref.read(authRepositoryProvider);
      final result = await authRepository.requestOtp(widget.phoneNumber);

      if (result) {
        // Reset countdown
        setState(() {
          _secondsRemaining = 120;
          _expiryTime = DateTime.now().add(const Duration(seconds: 120));
        });
        _startCountdown();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('کد جدید ارسال شد'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppUtils.parseErrorMessage(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final isExpired = _secondsRemaining == 0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(UiConstants.spacingL.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 20.h),

              // Header
              Text(
                loc.verifyPhone,
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colorScheme.onBackground,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                'کد ۶ رقمی را وارد کنید',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                AppFormatters.formatPhoneNumber(widget.phoneNumber),
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 48.h),

              // OTP Input fields
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  ValidationConstants.otpLength,
                  (index) => SizedBox(
                    width: 48.w,
                    height: 56.h,
                    child: TextField(
                      controller: _otpControllers[index],
                      focusNode: _otpFocusNodes[index],
                      enabled: !_isLoading,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      decoration: InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(UiConstants.radiusM.w),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(UiConstants.radiusM.w),
                          borderSide: BorderSide(
                            color: context.colorScheme.outlineVariant,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(UiConstants.radiusM.w),
                          borderSide: BorderSide(
                            color: context.colorScheme.primary,
                            width: 2,
                          ),
                        ),
                      ),
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      onChanged: (value) => _handleOtpChange(index, value),
                      onBackspace: index > 0
                          ? () {
                              _otpFocusNodes[index - 1].requestFocus();
                            }
                          : null,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24.h),

              // Error message
              if (_errorMessage != null) ...[
                Container(
                  padding: EdgeInsets.all(UiConstants.spacingM.w),
                  decoration: BoxDecoration(
                    color: context.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(UiConstants.radiusM.w),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: context.colorScheme.error,
                        size: UiConstants.iconSizeM.w,
                      ),
                      SizedBox(width: UiConstants.spacingM.w),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
              ],

              // Timer
              Text(
                isExpired
                    ? 'کد منقضی شد'
                    : 'کد در ${(_secondsRemaining ~/ 60).toString().padLeft(2, '0')}:${(_secondsRemaining % 60).toString().padLeft(2, '0')} منقضی می‌شود',
                style: context.textTheme.bodySmall?.copyWith(
                  color: isExpired
                      ? context.colorScheme.error
                      : context.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 48.h),

              // Resend button
              AppTextButton(
                onPressed: isExpired && !_isLoading ? _handleResendOtp : null,
                child: Text(
                  'ارسال دوباره کد',
                  style: TextStyle(
                    color: isExpired && !_isLoading
                        ? context.colorScheme.primary
                        : context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),

              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }
}

extension on TextField {
  void Function()? get onBackspace {
    // Placeholder - actual implementation depends on input handling
    return null;
  }
}
