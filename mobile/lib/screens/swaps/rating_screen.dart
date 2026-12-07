import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gen_l10n/app_localizations.dart';

import '../../config/constants/app_constants.dart';
import '../../config/theme/app_theme.dart';
import '../../config/ui/app_widgets.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';

class RatingScreen extends ConsumerStatefulWidget {
  final String swapId;
  final String ratedUserId;
  final String ratedUserName;
  final String? ratedUserAvatar;
  final String? skillName;

  const RatingScreen({
    super.key,
    required this.swapId,
    required this.ratedUserId,
    required this.ratedUserName,
    this.ratedUserAvatar,
    this.skillName,
  });

  @override
  ConsumerState<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends ConsumerState<RatingScreen> {
  late int _selectedRating;
  late TextEditingController _commentController;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedRating = 0;
    _commentController = TextEditingController();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitRating() async {
    if (_selectedRating == 0) {
      setState(() {
        _errorMessage = 'لطفاً تعداد ستاره را انتخاب کنید';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ratingRepository = ref.read(ratingRepositoryProvider);

      await ratingRepository.submitRating(
        swapId: widget.swapId,
        ratedUserId: widget.ratedUserId,
        stars: _selectedRating,
        comment: _commentController.text.isEmpty
            ? null
            : _commentController.text,
      );

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'امتیاز با موفقیت ثبت شد! +1 سکه دریافت کردید',
              textDirection: TextDirection.rtl,
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        // Navigate back
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            context.pop();
          }
        });
      }
    } catch (error) {
      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc?.rating ?? 'ثبت امتیاز'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // User Info Card
              AppCard(
                child: Column(
                  children: [
                    if (widget.ratedUserAvatar != null)
                      CircleAvatar(
                        radius: 40,
                        backgroundImage:
                            NetworkImage(widget.ratedUserAvatar!),
                      )
                    else
                      CircleAvatar(
                        radius: 40,
                        child: Text(
                          widget.ratedUserName.isNotEmpty
                              ? widget.ratedUserName[0].toUpperCase()
                              : '؟',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      widget.ratedUserName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (widget.skillName != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'مهارت: ${widget.skillName}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Star Rating Section
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      loc?.ratingPrompt ?? 'چقدر راضی بودید؟',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    // Star Picker
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final star = index + 1;
                        final isSelected = _selectedRating >= star;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedRating =
                                  _selectedRating == star ? 0 : star;
                            });
                          },
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8),
                            child: AnimatedScale(
                              scale: isSelected ? 1.2 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                isSelected
                                    ? Icons.star
                                    : Icons.star_outline,
                                color: isSelected
                                    ? Colors.amber
                                    : Colors.grey,
                                size: 40,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    if (_selectedRating > 0) ...[
                      const SizedBox(height: 16),
                      Text(
                        _getRatingLabel(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _getRatingColor(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Comment Section
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc?.comment ?? 'نظر (اختیاری)',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _commentController,
                      maxLines: 4,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      decoration: InputDecoration(
                        hintText: loc?.commentPlaceholder ??
                            'نظرات خود را درباره این تبادل بنویسید...',
                        hintTextDirection: TextDirection.rtl,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: isDark
                                ? Colors.grey[700]!
                                : Colors.grey[300]!,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: isDark
                                ? Colors.grey[700]!
                                : Colors.grey[300]!,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppTheme.primary,
                          ),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Error Message
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red[700],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: Colors.red[700],
                            fontSize: 13,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                    ],
                  ),
                ),
              if (_errorMessage != null) const SizedBox(height: 20),

              // Submit Button
              AppElevatedButton(
                onPressed: _isLoading ? null : _submitRating,
                isLoading: _isLoading,
                label: loc?.submitRating ?? 'ثبت امتیاز',
              ),
              const SizedBox(height: 16),

              // Info Text
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        loc?.ratingInfo ??
                            'امتیاز دهی به طرف تبادل، او را بهتر می‌شناسانید و اعتماد در شبکه را افزایش می‌دهید.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.primary,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRatingLabel() {
    switch (_selectedRating) {
      case 1:
        return 'بسیار ناراضی';
      case 2:
        return 'ناراضی';
      case 3:
        return 'متوسط';
      case 4:
        return 'راضی';
      case 5:
        return 'بسیار راضی';
      default:
        return '';
    }
  }

  Color _getRatingColor() {
    switch (_selectedRating) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.amber;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
