import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/app_providers.dart';
import '../../config/localization/localization.dart';
import '../../config/theme/app_theme.dart';
import '../../models/models.dart';

class SkillsListScreen extends ConsumerStatefulWidget {
  const SkillsListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SkillsListScreen> createState() => _SkillsListScreenState();
}

class _SkillsListScreenState extends ConsumerState<SkillsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  String _selectedProficiency = 'all';
  String _sortBy = 'rating'; // rating, distance, price

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final skillsAsync = ref.watch(
      skillsRepositoryProvider.select(
        (repo) => repo.getSkills(
          search: _searchController.text,
          category: _selectedCategory != 'all' ? _selectedCategory : null,
          proficiency: _selectedProficiency != 'all' ? _selectedProficiency : null,
          sortBy: _sortBy,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.skills ?? 'مهارت‌ها'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // جستجو
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: loc.search ?? 'جستجو',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),

          // فیلتر‌ها
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                // دسته‌بندی
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedCategory,
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(loc.all ?? 'همه'),
                      ),
                      DropdownMenuItem(
                        value: 'teaching',
                        child: Text('آموزش'),
                      ),
                      DropdownMenuItem(
                        value: 'repair',
                        child: Text('تعمیر'),
                      ),
                      DropdownMenuItem(
                        value: 'cleaning',
                        child: Text('نظافت'),
                      ),
                      DropdownMenuItem(
                        value: 'cooking',
                        child: Text('پخت‌و‌پز'),
                      ),
                      DropdownMenuItem(
                        value: 'other',
                        child: Text(loc.other ?? 'دیگر'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedCategory = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),

                // مرتب‌سازی
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _sortBy,
                    items: [
                      DropdownMenuItem(
                        value: 'rating',
                        child: Text(loc.rating ?? 'امتیاز'),
                      ),
                      DropdownMenuItem(
                        value: 'distance',
                        child: Text(loc.distance ?? 'فاصله'),
                      ),
                      DropdownMenuItem(
                        value: 'price',
                        child: Text(loc.coins ?? 'سکه'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _sortBy = value);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // لیست مهارت‌ها
          Expanded(
            child: skillsAsync.when(
              data: (paginatedResponse) {
                final skills = paginatedResponse.items;

                if (skills.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          loc.noResults ?? 'نتیجه‌ای یافت نشد',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: skills.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemBuilder: (context, index) {
                    final skill = skills[index];
                    return SkillCard(
                      skill: skill,
                      onTap: () {
                        context.pushNamed(
                          'skill-detail',
                          pathParameters: {'id': skill.id},
                        );
                      },
                    );
                  },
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
                    Text(
                      'خطا: $error',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// کارت مهارت
class SkillCard extends StatelessWidget {
  final Skill skill;
  final VoidCallback onTap;

  const SkillCard({
    Key? key,
    required this.skill,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // سر کارت - نام و دسته
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          skill.name,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          skill.category,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // امتیاز
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${skill.averageRating.toStringAsFixed(1)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // توضیح
              Text(
                skill.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),

              // اطلاعات پایین
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // سطح تخصص
                  Chip(
                    label: Text(
                      _proficiencyLabel(skill.proficiency),
                      style: const TextStyle(fontSize: 12),
                    ),
                    backgroundColor: _proficiencyColor(skill.proficiency),
                  ),

                  // قیمت
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${skill.coinRate} سکه/ساعت',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // فاصله
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${skill.distance?.toStringAsFixed(1) ?? '؟'} کیلومتر',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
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
