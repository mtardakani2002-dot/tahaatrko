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

class PhoneEntryScreen extends ConsumerStatefulWidget {
  const PhoneEntryScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends ConsumerState<PhoneEntryScreen> {
  late TextEditingController _phoneController;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleRequestOtp() async {
    final phoneNumber = _phoneController.text.trim();

    // Clear previous error
    setState(() => _errorMessage = null);

    // Validate
    final validation = AppValidators.validatePhoneNumber(phoneNumber);
    if (validation != null) {
      setState(() => _errorMessage = validation);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepository = ref.read(authRepositoryProvider);
      final result = await authRepository.requestOtp(phoneNumber);

      if (result) {
        // Navigate to OTP verification screen
        if (mounted) {
          context.pushNamed(
            'otp_verification',
            extra: {'phoneNumber': AppFormatters.toEnglishDigits(phoneNumber)},
          );
        }
      } else {
        setState(() => _errorMessage = 'خطا در ارسال کد تایید');
      }
    } catch (e) {
      setState(() => _errorMessage = AppUtils.parseErrorMessage(e));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(UiConstants.spacingL.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 40.h),

              // Header
              Text(
                loc.welcome,
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colorScheme.onBackground,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                loc.enterPhoneNumber,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 48.h),

              // Phone input
              AppTextField(
                controller: _phoneController,
                hintText: '09xxxxxxxxx',
                label: loc.phoneNumber,
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                enabled: !_isLoading,
                onChanged: (_) => setState(() => _errorMessage = null),
              ),
              SizedBox(height: 16.h),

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
                SizedBox(height: 16.h),
              ],

              SizedBox(height: 24.h),

              // Send OTP button
              AppElevatedButton(
                onPressed: _isLoading ? null : _handleRequestOtp,
                isLoading: _isLoading,
                child: Text(loc.sendCode),
              ),

              SizedBox(height: 48.h),

              // Info section
              Container(
                padding: EdgeInsets.all(UiConstants.spacingM.w),
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(UiConstants.radiusM.w),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.informationTitle,
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'تا ۲ دقیقه کد تایید را دریافت خواهید کرد.',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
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
