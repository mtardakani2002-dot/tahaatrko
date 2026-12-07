import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../config/constants/app_config_constants.dart';
import '../../config/extensions/app_extensions.dart';
import '../../config/localization/localization.dart';
import '../../config/theme/app_theme.dart';
import '../../config/ui/app_widgets.dart';
import '../../config/utils/app_utils.dart';
import '../../providers/app_providers.dart';

class NationalIdVerificationScreen extends ConsumerStatefulWidget {
  final String phoneNumber;

  const NationalIdVerificationScreen({
    Key? key,
    required this.phoneNumber,
  }) : super(key: key);

  @override
  ConsumerState<NationalIdVerificationScreen> createState() =>
      _NationalIdVerificationScreenState();
}

class _NationalIdVerificationScreenState
    extends ConsumerState<NationalIdVerificationScreen> {
  late TextEditingController _nationalIdController;
  File? _frontImage;
  File? _backImage;
  bool _isLoading = false;
  String? _errorMessage;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nationalIdController = TextEditingController();
  }

  @override
  void dispose() {
    _nationalIdController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isFront) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: ImageConstants.portfolioWidth.toDouble(),
        maxHeight: ImageConstants.portfolioHeight.toDouble(),
        imageQuality: ImageConstants.portfolioQuality,
      );

      if (pickedFile != null) {
        setState(() {
          if (isFront) {
            _frontImage = File(pickedFile.path);
          } else {
            _backImage = File(pickedFile.path);
          }
          _errorMessage = null;
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'خطا در انتخاب تصویر');
    }
  }

  Future<void> _handleVerifyNationalId() async {
    final nationalId = _nationalIdController.text.trim();

    // Validate
    final validation = AppValidators.validateNationalId(nationalId);
    if (validation != null) {
      setState(() => _errorMessage = validation);
      return;
    }

    if (_frontImage == null || _backImage == null) {
      setState(
          () => _errorMessage = 'لطفاً هر دو طرف شناسه ملی را آپلود کنید');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepository = ref.read(authRepositoryProvider);
      final result = await authRepository.verifyNationalId(
        phoneNumber: widget.phoneNumber,
        nationalId: nationalId,
        frontImage: _frontImage!,
        backImage: _backImage!,
      );

      if (result) {
        // Navigate to profile setup
        if (mounted) {
          context.pushNamed(
            'profile_setup',
            extra: {
              'phoneNumber': widget.phoneNumber,
              'nationalId': nationalId,
            },
          );
        }
      } else {
        setState(() => _errorMessage = 'خطا در تایید شناسه ملی');
      }
    } catch (e) {
      setState(() => _errorMessage = AppUtils.parseErrorMessage(e));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildImagePickerCard(
    bool isFront,
    File? image,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: _isLoading ? null : onTap,
      child: Container(
        height: 180.h,
        decoration: BoxDecoration(
          border: Border.all(
            color: image == null
                ? context.colorScheme.outlineVariant
                : context.colorScheme.primary,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(UiConstants.radiusM.w),
          color: image == null
              ? context.colorScheme.surfaceVariant.withOpacity(0.3)
              : null,
        ),
        child: image == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt,
                    size: UiConstants.iconSizeL.w,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    isFront ? 'عکس روبروی کارت' : 'عکس پشت کارت',
                    style: context.textTheme.bodyMedium,
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(UiConstants.radiusM.w - 2),
                    child: Image.file(
                      image,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8.w,
                    right: 8.w,
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: context.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check,
                        color: context.colorScheme.onPrimary,
                        size: UiConstants.iconSizeM.w,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),

              // Header
              Text(
                'تایید شناسه ملی',
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colorScheme.onBackground,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'برای احراز هویت، شناسه ملی خود را وارد کنید',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 32.h),

              // National ID input
              AppTextField(
                controller: _nationalIdController,
                hintText: '۰۰۰۰۰۰۰۰۰۰',
                label: 'شماره شناسه ملی',
                prefixIcon: Icons.credit_card,
                keyboardType: TextInputType.number,
                enabled: !_isLoading,
                onChanged: (_) => setState(() => _errorMessage = null),
              ),
              SizedBox(height: 32.h),

              // ID Card images section
              Text(
                'تصاویر شناسه ملی',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16.h),

              // Front image
              _buildImagePickerCard(
                true,
                _frontImage,
                () => _pickImage(true),
              ),
              SizedBox(height: 16.h),

              // Back image
              _buildImagePickerCard(
                false,
                _backImage,
                () => _pickImage(false),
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

              // Info box
              Container(
                padding: EdgeInsets.all(UiConstants.spacingM.w),
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(UiConstants.radiusM.w),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: context.colorScheme.onPrimaryContainer,
                      size: UiConstants.iconSizeM.w,
                    ),
                    SizedBox(width: UiConstants.spacingM.w),
                    Expanded(
                      child: Text(
                        'تصاویر باید شفاف و کامل باشند',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 48.h),

              // Continue button
              AppElevatedButton(
                onPressed: _isLoading ? null : _handleVerifyNationalId,
                isLoading: _isLoading,
                child: Text(loc.continueButton),
              ),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
