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

class ProfileSetupScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String nationalId;

  const ProfileSetupScreen({
    Key? key,
    required this.phoneNumber,
    required this.nationalId,
  }) : super(key: key);

  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _bioController;
  String? _selectedGender;
  String? _selectedAgeGroup;
  File? _avatarImage;
  bool _isLoading = false;
  String? _errorMessage;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _bioController = TextEditingController();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: ImageConstants.avatarWidth.toDouble(),
        maxHeight: ImageConstants.avatarHeight.toDouble(),
        imageQuality: ImageConstants.avatarQuality,
      );

      if (pickedFile != null) {
        setState(() {
          _avatarImage = File(pickedFile.path);
          _errorMessage = null;
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'خطا در انتخاب تصویر');
    }
  }

  Future<void> _handleCompleteProfile() async {
    // Validate inputs
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final bio = _bioController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty) {
      setState(() => _errorMessage = 'لطفاً نام و نام خانوادگی را وارد کنید');
      return;
    }

    if (_selectedGender == null) {
      setState(() => _errorMessage = 'لطفاً جنسیت را انتخاب کنید');
      return;
    }

    if (_selectedAgeGroup == null) {
      setState(() => _errorMessage = 'لطفاً گروه سنی را انتخاب کنید');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepository = ref.read(authRepositoryProvider);
      final result = await authRepository.completeProfile(
        firstName: firstName,
        lastName: lastName,
        bio: bio,
        gender: _selectedGender!,
        ageGroup: _selectedAgeGroup!,
        avatar: _avatarImage,
      );

      if (result) {
        // Profile complete, navigate to home
        if (mounted) {
          context.goNamed('home');
        }
      } else {
        setState(() => _errorMessage = 'خطا در تکمیل پروفایل');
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
                'تکمیل پروفایل',
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colorScheme.onBackground,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'اطلاعات پروفایل خود را وارد کنید',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 32.h),

              // Avatar picker
              Center(
                child: GestureDetector(
                  onTap: _isLoading ? null : _pickAvatar,
                  child: Container(
                    width: 120.w,
                    height: 120.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _avatarImage == null
                            ? context.colorScheme.outlineVariant
                            : context.colorScheme.primary,
                        width: 2,
                      ),
                      color: context.colorScheme.surfaceVariant,
                    ),
                    child: _avatarImage == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.camera_alt,
                                size: UiConstants.iconSizeL.w,
                                color: context.colorScheme.onSurfaceVariant,
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'عکس پروفایل',
                                style: context.textTheme.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipOval(
                                child: Image.file(
                                  _avatarImage!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: EdgeInsets.all(4.w),
                                  decoration: BoxDecoration(
                                    color: context.colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.edit,
                                    color: context.colorScheme.onPrimary,
                                    size: UiConstants.iconSizeS.w,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              SizedBox(height: 32.h),

              // Name inputs
              AppTextField(
                controller: _firstNameController,
                hintText: 'علی',
                label: 'نام',
                prefixIcon: Icons.person,
                enabled: !_isLoading,
                onChanged: (_) => setState(() => _errorMessage = null),
              ),
              SizedBox(height: 16.h),
              AppTextField(
                controller: _lastNameController,
                hintText: 'محمدی',
                label: 'نام خانوادگی',
                prefixIcon: Icons.person,
                enabled: !_isLoading,
                onChanged: (_) => setState(() => _errorMessage = null),
              ),
              SizedBox(height: 16.h),

              // Bio
              AppTextField(
                controller: _bioController,
                hintText: 'درباره خود بنویسید...',
                label: 'معرفی شخصی (اختیاری)',
                prefixIcon: Icons.info_outline,
                enabled: !_isLoading,
                maxLines: 3,
                onChanged: (_) => setState(() => _errorMessage = null),
              ),
              SizedBox(height: 24.h),

              // Gender selection
              Text(
                'جنسیت',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12.h),
              Wrap(
                spacing: UiConstants.spacingM.w,
                runSpacing: UiConstants.spacingM.w,
                children: [
                  _buildGenderOption('آقا', 'male'),
                  _buildGenderOption('خانم', 'female'),
                  _buildGenderOption('نمی‌خواهم اظهار کنم', 'other'),
                ],
              ),
              SizedBox(height: 24.h),

              // Age group selection
              Text(
                'گروه سنی',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12.h),
              Wrap(
                spacing: UiConstants.spacingM.w,
                runSpacing: UiConstants.spacingM.w,
                children: [
                  _buildAgeGroupOption('۱۳-۱۰ سال', 'child'),
                  _buildAgeGroupOption('۲۰-۱۳ سال', 'teen'),
                  _buildAgeGroupOption('۶۵-۲۰ سال', 'adult'),
                  _buildAgeGroupOption('۶۵+ سال', 'senior'),
                ],
              ),
              SizedBox(height: 32.h),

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

              // Complete button
              AppElevatedButton(
                onPressed: _isLoading ? null : _handleCompleteProfile,
                isLoading: _isLoading,
                child: Text('تکمیل و ورود'),
              ),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderOption(String label, String value) {
    final isSelected = _selectedGender == value;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: _isLoading
          ? null
          : (_) {
              setState(() {
                _selectedGender = value;
                _errorMessage = null;
              });
            },
      backgroundColor: context.colorScheme.surfaceVariant,
      selectedColor: context.colorScheme.primaryContainer,
      labelStyle: context.textTheme.bodyMedium?.copyWith(
        color: isSelected
            ? context.colorScheme.onPrimaryContainer
            : context.colorScheme.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildAgeGroupOption(String label, String value) {
    final isSelected = _selectedAgeGroup == value;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: _isLoading
          ? null
          : (_) {
              setState(() {
                _selectedAgeGroup = value;
                _errorMessage = null;
              });
            },
      backgroundColor: context.colorScheme.surfaceVariant,
      selectedColor: context.colorScheme.primaryContainer,
      labelStyle: context.textTheme.bodyMedium?.copyWith(
        color: isSelected
            ? context.colorScheme.onPrimaryContainer
            : context.colorScheme.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
}
