import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/app_providers.dart';
import '../../config/localization/localization.dart';
import '../../config/theme/app_theme.dart';
import '../../config/ui/app_widgets.dart';

class SkillDetailScreen extends ConsumerWidget {
  final String skillId;

  const SkillDetailScreen({
    Key? key,
    required this.skillId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = context.loc;
    final skillAsync = ref.watch(
      skillsRepositoryProvider.select(
        (repo) => repo.getSkillDetail(skillId),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.skillDetails ?? 'جزئیات مهارت'),
        elevation: 0,
      ),
      body: skillAsync.when(
        data: (skill) {
          return ListView(
            children: [
              // بخش بالایی - نام و امتیاز
              Container(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                skill.name,
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                skill.category,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${skill.averageRating.toStringAsFixed(1)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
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

              // توضیح
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.description ?? 'توضیح',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      skill.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),

              const Divider(),

              // اطلاعات مهارت
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.skillInfo ?? 'اطلاعات مهارت',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      context,
                      'سطح تخصص',
                      _proficiencyLabel(skill.proficiency),
                      _proficiencyColor(skill.proficiency),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      context,
                      'قیمت',
                      '${skill.coinRate} سکه/ساعت',
                      AppTheme.primaryGreen,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      context,
                      'تعداد نظرات',
                      '${skill.reviewCount}',
                      Colors.blue,
                    ),
                  ],
                ),
              ),

              const Divider(),

              // پروفایل فراهم‌دهنده
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.provider ?? 'فراهم‌دهنده',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        context.pushNamed(
                          'provider-profile',
                          pathParameters: {'id': skill.userId},
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            // عکس پروفایل
                            CircleAvatar(
                              radius: 32,
                              backgroundImage: skill.providerAvatar != null
                                  ? NetworkImage(skill.providerAvatar!)
                                  : null,
                              child: skill.providerAvatar == null
                                  ? const Icon(Icons.person)
                                  : null,
                            ),
                            const SizedBox(width: 12),

                            // نام و محله
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    skill.providerName,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          skill.neighborhood,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Colors.grey,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // سهم
                            const Icon(Icons.arrow_forward_ios, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // دکمه درخواست
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppElevatedButton(
                  onPressed: () {
                    context.pushNamed(
                      'create-swap',
                      pathParameters: {'skillId': skillId},
                    );
                  },
                  child: Text(loc.requestSkill ?? 'درخواست مهارت'),
                ),
              ),

              const SizedBox(height: 16),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('خطا: $error'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  String _proficiencyLabel(String proficiency) {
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

  Color _proficiencyColor(String proficiency) {
    switch (proficiency) {
      case 'apprentice':
        return Colors.grey;
      case 'intermediate':
        return Colors.blue;
      case 'expert':
        return Colors.orange;
      case 'master':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
