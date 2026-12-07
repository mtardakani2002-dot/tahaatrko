import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/app_providers.dart';
import '../../config/localization/localization.dart';
import '../../config/theme/app_theme.dart';
import '../../config/ui/app_widgets.dart';
import '../../config/constants/app_constants.dart';
import '../../models/models.dart';

class SwapDetailScreen extends ConsumerStatefulWidget {
  final String swapId;

  const SwapDetailScreen({
    Key? key,
    required this.swapId,
  }) : super(key: key);

  @override
  ConsumerState<SwapDetailScreen> createState() => _SwapDetailScreenState();
}

class _SwapDetailScreenState extends ConsumerState<SwapDetailScreen> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final swapDetailAsync = ref.watch(swapDetailProvider(widget.swapId));

    return Scaffold(
      appBar: AppBar(
        title: Text(loc?.swapDetail ?? 'جزئیات تبادل'),
        centerTitle: true,
      ),
      body: swapDetailAsync.when(
        data: (swapDetail) => _buildContent(context, loc, swapDetail),
        loading: () => const AppLoader(),
        error: (err, stack) => AppErrorWidget(
          error: err.toString(),
          onRetry: () => ref.refresh(swapDetailProvider(widget.swapId)),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations? loc,
    SwapDetail swapDetail,
  ) {
    final isRequester = ref.read(userProvider)?.id == swapDetail.swap.requesterId;
    final swap = swapDetail.swap;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== وضعیت تبادل =====
          _buildStatusCard(context, loc, swap),
          const SizedBox(height: 20),

          // ===== خط‌زمانی =====
          _buildTimeline(context, loc, swap),
          const SizedBox(height: 20),

          // ===== اطلاعات مهارت‌ها =====
          _buildSkillsInfo(context, loc, swapDetail),
          const SizedBox(height: 20),

          // ===== اطلاعات شرکاء =====
          _buildParticipantsInfo(context, loc, swapDetail, isRequester),
          const SizedBox(height: 20),

          // ===== عکس‌های اثبات =====
          if (swap.status != 0) // نه در حالت pending
            _buildProofPhotos(context, loc, swap),

          // ===== نظرات =====
          if (swap.status == 3 || swap.status == 1) // completed یا accepted
            _buildRatingsSection(context, loc, swapDetail),

          const SizedBox(height: 20),

          // ===== دکمه‌های عمل =====
          _buildActionButtons(context, loc, swap, isRequester),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    AppLocalizations? loc,
    Swap swap,
  ) {
    final statusColor = _getStatusColor(swap.status);
    final statusText = _getStatusText(loc, swap.status);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc?.swapStatus ?? 'وضعیت تبادل',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusColor),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${loc?.proposedCoins ?? "سکه‌های پیشنهادی"}: ${swap.proposedCoins.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 14),
              ),
              Text(
                '${loc?.finalCoins ?? "سکه‌های نهایی"}: ${swap.finalCoins.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(
    BuildContext context,
    AppLocalizations? loc,
    Swap swap,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc?.swapTimeline ?? 'خط‌زمانی تبادل',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildTimelineItem(
            context,
            loc?.createdAt ?? 'ایجاد شده',
            swap.proposedAt,
            true,
          ),
          if (swap.acceptedAt != null)
            _buildTimelineItem(
              context,
              loc?.acceptedAt ?? 'پذیرفته شده',
              swap.acceptedAt,
              true,
            ),
          if (swap.completedAt != null)
            _buildTimelineItem(
              context,
              loc?.completedAt ?? 'تکمیل شده',
              swap.completedAt,
              true,
            ),
          if (swap.rejectedAt != null)
            _buildTimelineItem(
              context,
              loc?.rejectedAt ?? 'رد شده',
              swap.rejectedAt,
              false,
            ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    BuildContext context,
    String label,
    DateTime? dateTime,
    bool isSuccess,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSuccess ? AppTheme.primary : Colors.red,
            ),
            child: Center(
              child: Icon(
                isSuccess ? Icons.check : Icons.close,
                color: Colors.white,
                size: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateTime?.toString().split('.')[0] ?? '---',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsInfo(
    BuildContext context,
    AppLocalizations? loc,
    SwapDetail swapDetail,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // مهارت پیشنهادی (از ارائه‌دهنده)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc?.offeredSkillInfo ?? 'اطلاعات مهارت پیشنهادی',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        swapDetail.providedSkill.skill.icon,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          swapDetail.providedSkill.skill.farsiName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'سطح: ${swapDetail.providedSkill.proficiencyName}',
                          style: const TextStyle(
                            fontSize: 12,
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
        ),
        const SizedBox(height: 12),

        // مهارت درخواستی (از متقاضی) - اگر موجود باشد
        if (swapDetail.requestedSkill != null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc?.requestedSkillInfo ?? 'اطلاعات مهارت درخواستی',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          swapDetail.requestedSkill!.skill.icon,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            swapDetail.requestedSkill!.skill.farsiName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'سطح: ${swapDetail.requestedSkill!.proficiencyName}',
                            style: const TextStyle(
                              fontSize: 12,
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
          ),
      ],
    );
  }

  Widget _buildParticipantsInfo(
    BuildContext context,
    AppLocalizations? loc,
    SwapDetail swapDetail,
    bool isRequester,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ارائه‌دهنده
        AppCard(
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(
                  swapDetail.provider.avatar ?? '',
                ),
                radius: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      swapDetail.provider.fullName ?? 'ارائه‌دهنده',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '⭐ ${swapDetail.providedSkill.totalOffers} تبادل',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isRequester)
                AppElevatedButton(
                  label: loc?.contactProvider ?? 'تماس',
                  width: 80,
                  height: 36,
                  fontSize: 12,
                  onPressed: () {
                    // تماس با ارائه‌دهنده
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // متقاضی
        AppCard(
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(
                  swapDetail.requester.avatar ?? '',
                ),
                radius: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      swapDetail.requester.fullName ?? 'متقاضی',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '⭐ ${swapDetail.swap.id} تبادل',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              if (isRequester)
                AppElevatedButton(
                  label: loc?.contactProvider ?? 'تماس',
                  width: 80,
                  height: 36,
                  fontSize: 12,
                  onPressed: () {
                    // تماس
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProofPhotos(
    BuildContext context,
    AppLocalizations? loc,
    Swap swap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc?.proofPhotos ?? 'عکس‌های اثبات',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey.withOpacity(0.3),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_not_supported_outlined,
                  color: Colors.grey,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  loc?.noProofYet ?? 'هیچ اثبات‌ی هنوز آپلود نشده',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                AppElevatedButton(
                  label: loc?.uploadProofPhotos ?? 'آپلود عکس اثبات',
                  width: double.infinity,
                  onPressed: () {
                    // آپلود عکس
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildRatingsSection(
    BuildContext context,
    AppLocalizations? loc,
    SwapDetail swapDetail,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc?.swapReviews ?? 'نظرات این تبادل',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        if (swapDetail.requesterRating != null)
          _buildRatingCard(
            context,
            loc,
            swapDetail.requesterRating!,
            swapDetail.requester,
          ),
        if (swapDetail.providerRating != null)
          _buildRatingCard(
            context,
            loc,
            swapDetail.providerRating!,
            swapDetail.provider,
          ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildRatingCard(
    BuildContext context,
    AppLocalizations? loc,
    Rating rating,
    User rater,
  ) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(rater.avatar ?? ''),
                radius: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rater.fullName ?? 'کاربر',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (i) {
                        return Icon(
                          i < rating.stars ? Icons.star : Icons.star_outline,
                          color: Colors.amber,
                          size: 14,
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (rating.comment != null && rating.comment!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              rating.comment ?? '',
              style: const TextStyle(fontSize: 13),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    AppLocalizations? loc,
    Swap swap,
    bool isRequester,
  ) {
    // بر اساس وضعیت تبادل دکمه‌های مختلف نمایش می‌دهیم
    if (swap.status == 0) {
      // Pending - فقط ارائه‌دهنده می‌تواند قبول/رد کند
      if (!isRequester) {
        return Column(
          children: [
            AppElevatedButton(
              label: loc?.acceptSwap ?? 'پذیرش تبادل',
              width: double.infinity,
              backgroundColor: Colors.green,
              isLoading: _isProcessing,
              onPressed: _isProcessing ? null : () => _acceptSwap(context, loc),
            ),
            const SizedBox(height: 12),
            AppElevatedButton(
              label: loc?.rejectSwap ?? 'رد کردن تبادل',
              width: double.infinity,
              backgroundColor: Colors.red,
              isLoading: _isProcessing,
              onPressed: _isProcessing ? null : () => _rejectSwap(context, loc),
            ),
          ],
        );
      }
      // متقاضی می‌تواند لغو کند
      return AppElevatedButton(
        label: loc?.cancelSwap ?? 'لغو تبادل',
        width: double.infinity,
        backgroundColor: Colors.orange,
        isLoading: _isProcessing,
        onPressed: _isProcessing ? null : () => _cancelSwap(context, loc),
      );
    }

    if (swap.status == 1) {
      // Accepted - هر دو می‌توانند تکمیل کنند
      return Column(
        children: [
          AppElevatedButton(
            label: loc?.completeSwap ?? 'تکمیل تبادل',
            width: double.infinity,
            backgroundColor: Colors.green,
            isLoading: _isProcessing,
            onPressed: _isProcessing ? null : () => _completeSwap(context, loc),
          ),
          const SizedBox(height: 12),
          AppElevatedButton(
            label: loc?.cancelSwap ?? 'لغو تبادل',
            width: double.infinity,
            backgroundColor: Colors.orange,
            isLoading: _isProcessing,
            onPressed: _isProcessing ? null : () => _cancelSwap(context, loc),
          ),
        ],
      );
    }

    // Completed, Rejected, Cancelled - بدون دکمه عمل
    return const SizedBox.shrink();
  }

  Future<void> _acceptSwap(
    BuildContext context,
    AppLocalizations? loc,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: loc?.acceptSwap ?? 'پذیرش تبادل',
      message: loc?.confirmAcceptSwap ?? 'آیا می‌خواهید این تبادل را پذیرفت بفرمایید؟',
    );

    if (!confirmed) return;

    setState(() => _isProcessing = true);
    try {
      await ref.read(swapRepositoryProvider).acceptSwap(widget.swapId);
      ref.refresh(swapDetailProvider(widget.swapId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc?.swapAcceptedSuccessfully ?? 'تبادل پذیرفته شد'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _rejectSwap(
    BuildContext context,
    AppLocalizations? loc,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: loc?.rejectSwap ?? 'رد کردن تبادل',
      message: loc?.confirmRejectSwap ?? 'آیا می‌خواهید این تبادل را رد کنید؟',
    );

    if (!confirmed) return;

    setState(() => _isProcessing = true);
    try {
      await ref.read(swapRepositoryProvider).rejectSwap(widget.swapId);
      ref.refresh(swapDetailProvider(widget.swapId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc?.swapRejectedSuccessfully ?? 'تبادل رد شد'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _completeSwap(
    BuildContext context,
    AppLocalizations? loc,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: loc?.completeSwap ?? 'تکمیل تبادل',
      message: loc?.confirmCompleteSwap ?? 'آیا می‌خواهید این تبادل را تکمیل کنید؟',
    );

    if (!confirmed) return;

    setState(() => _isProcessing = true);
    try {
      await ref.read(swapRepositoryProvider).completeSwap(widget.swapId);
      ref.refresh(swapDetailProvider(widget.swapId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc?.swapCompletedSuccessfully ?? 'تبادل تکمیل شد'),
            backgroundColor: Colors.green,
          ),
        );
        // پس از تکمیل، به صفحه‌ی امتیازدهی برو
        context.pushNamed('swap-rate', extra: {'swapId': widget.swapId});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _cancelSwap(
    BuildContext context,
    AppLocalizations? loc,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: loc?.cancelSwap ?? 'لغو تبادل',
      message: loc?.confirmCancelSwap ?? 'آیا می‌خواهید این تبادل را لغو کنید؟',
    );

    if (!confirmed) return;

    setState(() => _isProcessing = true);
    try {
      await ref.read(swapRepositoryProvider).cancelSwap(widget.swapId);
      ref.refresh(swapDetailProvider(widget.swapId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc?.swapCanceled ?? 'تبادل لغو شد'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0:
        return Colors.orange; // pending
      case 1:
        return Colors.blue; // accepted
      case 2:
        return Colors.green; // completed
      case 3:
        return Colors.red; // rejected
      case 4:
        return Colors.grey; // cancelled
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(AppLocalizations? loc, int status) {
    switch (status) {
      case 0:
        return loc?.statusPending ?? 'در انتظار';
      case 1:
        return loc?.statusActive ?? 'فعال';
      case 2:
        return loc?.statusCompleted ?? 'تکمیل شده';
      case 3:
        return loc?.statusRejected ?? 'رد شده';
      case 4:
        return loc?.statusCanceled ?? 'لغو شده';
      default:
        return 'نامشخص';
    }
  }
}

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  return await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('انصراف'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            'تایید',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  ) ??
      false;
}
