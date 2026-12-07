import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/app_providers.dart';
import '../../config/localization/localization.dart';
import '../../config/theme/app_theme.dart';
import '../../config/ui/app_widgets.dart';

class ProviderProfileScreen extends ConsumerWidget {
  final String userId;

  const ProviderProfileScreen({
    Key? key,
    required this.userId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = context.loc;
    final userAsync = ref.watch(
      userRepositoryProvider.select(
        (repo) => repo.getUserProfile(userId),
      ),
    );

    final userSkillsAsync = ref.watch(
      skillsRepositoryProvider.select(
        (repo) => repo.getSkillsByProvider(userId),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.profile ?? 'پروفایل'),
        elevation: 0,
      ),
      body: userAsync.when(
        data: (user) {
          return ListView(
            children: [
              // بخش بالایی - اطلاعات کاربر
              Container(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // عکس پروفایل
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: user.avatarUrl != null
                          ? NetworkImage(user.avatarUrl!)
                          : null,
                      child: user.avatarUrl == null
                          ? const Icon(Icons.person, size: 50)
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // نام
                    Text(
                      '${user.firstName} ${user.lastName}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // محله
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.location_on, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          user.neighborhood ?? 'نامشخص',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // امتیاز و موجودی
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // امتیاز
                        Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.star, size: 20, color: Colors.amber),
                                const SizedBox(width: 4),
                                Text(
                                  '${user.averageRating.toStringAsFixed(1)}',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              loc.rating ?? 'امتیاز',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),

                        // تعداد نظرات
                        Column(
                          children: [
                            Text(
                              '${user.reviewCount}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              loc.reviews ?? 'نظر',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),

                        // موجودی سکه
                        Column(
                          children: [
                            Text(
                              '${user.coinBalance}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              loc.coins ?? 'سکه',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // درباره
              if (user.bio != null && user.bio!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.about ?? 'درباره',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user.bio!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),

              const Divider(),

              // مهارت‌های فراهم‌شده
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.providedSkills ?? 'مهارت‌های فراهم‌شده',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    userSkillsAsync.when(
                      data: (paginatedResponse) {
                        final skills = paginatedResponse.items;

                        if (skills.isEmpty) {
                          return Center(
                            child: Text(
                              loc.noSkills ?? 'مهارتی وجود ندارد',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          );
                        }

                        return Column(
                          children: List.generate(
                            skills.length,
                            (index) {
                              final skill = skills[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: GestureDetector(
                                  onTap: () {
                                    context.pushNamed(
                                      'skill-detail',
                                      pathParameters: {'id': skill.id},
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey.shade300),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                skill.name,
                                                style: Theme.of(context).textTheme.titleSmall,
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Chip(
                                                    label: Text(
                                                      _proficiencyLabel(skill.proficiency),
                                                      style: const TextStyle(fontSize: 11),
                                                    ),
                                                    backgroundColor: _proficiencyColor(skill.proficiency),
                                                    padding: EdgeInsets.zero,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: AppTheme.primaryGreen.withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      '${skill.coinRate} سکه',
                                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                        color: AppTheme.primaryGreen,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(Icons.arrow_forward_ios, size: 16),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      loading: () => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      error: (error, stackTrace) => Center(
                        child: Text('خطا: $error'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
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
        return Colors.grey.withOpacity(0.3);
      case 'intermediate':
        return Colors.blue.withOpacity(0.3);
      case 'expert':
        return Colors.orange.withOpacity(0.3);
      case 'master':
        return Colors.red.withOpacity(0.3);
      default:
        return Colors.grey.withOpacity(0.3);
    }
  }
}
