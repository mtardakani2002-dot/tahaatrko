import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/app_providers.dart';
import '../../config/localization/localization.dart';
import '../../config/theme/app_theme.dart';
import '../../config/ui/app_widgets.dart';
import '../../config/constants/app_constants.dart';
import '../../models/models.dart';

class CreateSwapScreen extends ConsumerStatefulWidget {
  final String skillId;
  final String providerId;

  const CreateSwapScreen({
    Key? key,
    required this.skillId,
    required this.providerId,
  }) : super(key: key);

  @override
  ConsumerState<CreateSwapScreen> createState() => _CreateSwapScreenState();
}

class _CreateSwapScreenState extends ConsumerState<CreateSwapScreen> {
  late TextEditingController _durationController;
  late TextEditingController _counterOfferController;
  double _selectedDuration = 1.0;
  bool _showCounterOffer = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _durationController = TextEditingController(text: '1');
    _counterOfferController = TextEditingController();
  }

  @override
  void dispose() {
    _durationController.dispose();
    _counterOfferController.dispose();
    super.dispose();
  }

  void _updateDuration(double value) {
    setState(() {
      _selectedDuration = value;
      _durationController.text = value.toStringAsFixed(1);
    });
  }

  Future<void> _submitProposal(double calculatedRate) async {
    final loc = context.loc;
    
    if (_selectedDuration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.enterValidDuration ?? 'مدت زمان معتبر وارد کنید')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final swapData = {
        'skill_id': widget.skillId,
        'provider_id': widget.providerId,
        'hours': _selectedDuration,
        'base_cost': calculatedRate,
        'proposed_cost': _showCounterOffer && _counterOfferController.text.isNotEmpty
            ? double.tryParse(_counterOfferController.text) ?? calculatedRate
            : calculatedRate,
        'description': 'درخواست تبادل مهارت',
      };

      await ref.read(swapRepositoryProvider).createSwapProposal(swapData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.swapProposalSent ?? 'پیشنهاد تبادل ارسال شد')),
        );
        context.go('/swaps/history');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(loc.errorSubmittingProposal ?? 'خطا در ارسال پیشنهاد')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final theme = Theme.of(context);

    // دریافت اطلاعات مهارت و فروشنده
    final skillAsync = ref.watch(
      skillsRepositoryProvider.select(
        (repo) => repo.getSkillDetail(widget.skillId),
      ),
    );

    final providerAsync = ref.watch(
      userRepositoryProvider.select(
        (repo) => repo.getUserProfile(widget.providerId),
      ),
    );

    // محاسبه نرخ
    final rateAsync = ref.watch(
      swapRateProvider({
        'skillId': widget.skillId,
        'providerId': widget.providerId,
        'hours': _selectedDuration,
      }),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.createSwap ?? 'ایجاد تبادل'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ============ بخش مهارت انتخاب شده ============
              skillAsync.when(
                data: (skill) {
                  return AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.selectedSkill ?? 'مهارت انتخاب شده',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    skill.name,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    skill.category,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGreen.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${skill.averageRating.toStringAsFixed(1)} ⭐',
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const AppLoader(),
                error: (err, stack) => AppErrorWidget(
                  error: err.toString(),
                  onRetry: () => ref.refresh(skillsRepositoryProvider),
                ),
              ),

              const SizedBox(height: 20),

              // ============ بخش فروشنده ============
              providerAsync.when(
                data: (provider) {
                  return AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.providerInfo ?? 'اطلاعات فروشنده',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundImage: provider.avatarUrl != null
                                  ? NetworkImage(provider.avatarUrl!)
                                  : null,
                              child: provider.avatarUrl == null
                                  ? const Icon(Icons.person)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${provider.firstName} ${provider.lastName}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    provider.bio ?? 'بدون توضیح',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const AppLoader(),
                error: (err, stack) => AppErrorWidget(
                  error: err.toString(),
                  onRetry: () => ref.refresh(userRepositoryProvider),
                ),
              ),

              const SizedBox(height: 20),

              // ============ بخش مدت زمان ============
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          loc.duration ?? 'مدت زمان',
                          style: theme.textTheme.labelLarge,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${_selectedDuration.toStringAsFixed(1)} ${loc.hour ?? 'ساعت'}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Slider برای انتخاب مدت زمان
                    Slider(
                      value: _selectedDuration,
                      min: 0.5,
                      max: 24,
                      divisions: 47, // 0.5 ساعت تا 24 ساعت
                      onChanged: _updateDuration,
                      activeColor: AppTheme.primaryGreen,
                      inactiveColor: Colors.grey.shade200,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '0.5 ${loc.hour ?? 'ساعت'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '24 ${loc.hour ?? 'ساعت'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ============ بخش محاسبه نرخ ============
              rateAsync.when(
                data: (rate) {
                  final totalCost = rate * _selectedDuration;

                  return AppCard(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: AppTheme.primaryGreen.withOpacity(0.05),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.priceCalculation ?? 'محاسبه قیمت',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 16),

                        // نرخ پایه
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              loc.baseRate ?? 'نرخ پایه',
                              style: theme.textTheme.bodyMedium,
                            ),
                            Text(
                              '${rate.toStringAsFixed(2)} سکه',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // مدت زمان
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              loc.duration ?? 'مدت زمان',
                              style: theme.textTheme.bodyMedium,
                            ),
                            Text(
                              '${_selectedDuration.toStringAsFixed(1)} ${loc.hour ?? 'ساعت'}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),

                        const Divider(height: 24),

                        // کل
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              loc.totalCost ?? 'کل هزینه',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGreen,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${totalCost.toStringAsFixed(2)} سکه',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                loading: () => AppCard(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: const CircularProgressIndicator(),
                    ),
                  ),
                ),
                error: (err, stack) => AppCard(
                  backgroundColor: Colors.red.withOpacity(0.05),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      loc.errorCalculatingRate ?? 'خطا در محاسبه نرخ',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.red,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ============ بخش پیشنهاد مقابل (Optional) ============
              if (!_showCounterOffer)
                InkWell(
                  onTap: () {
                    setState(() => _showCounterOffer = true);
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.add_circle_outline, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        loc.counterOffer ?? 'پیشنهاد مقابل',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                )
              else
                AppCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            loc.counterOffer ?? 'پیشنهاد مقابل',
                            style: theme.textTheme.labelMedium,
                          ),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _showCounterOffer = false;
                                _counterOfferController.clear();
                              });
                            },
                            child: const Icon(Icons.close, size: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _counterOfferController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          hintText: loc.enterCoin ?? 'مقدار سکه را وارد کنید',
                          suffixText: 'سکه',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // ============ دکمه‌های عملی ============
              rateAsync.when(
                data: (rate) {
                  return Column(
                    children: [
                      AppElevatedButton(
                        label: loc.submitProposal ?? 'ارسال پیشنهاد',
                        isLoading: _isSubmitting,
                        width: double.infinity,
                        backgroundColor: AppTheme.primaryGreen,
                        onPressed: _isSubmitting
                            ? null
                            : () => _submitProposal(rate),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          onPressed: _isSubmitting ? null : () => context.pop(),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          child: Text(
                            loc.cancel ?? 'انصراف',
                            style: TextStyle(
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
                loading: () => AppElevatedButton(
                  label: loc.submitProposal ?? 'ارسال پیشنهاد',
                  isLoading: true,
                  width: double.infinity,
                  onPressed: null,
                ),
                error: (err, stack) => AppElevatedButton(
                  label: loc.error ?? 'خطا',
                  width: double.infinity,
                  backgroundColor: Colors.red,
                  onPressed: null,
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
