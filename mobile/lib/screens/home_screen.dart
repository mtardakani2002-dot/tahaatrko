import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../config/localization/localization.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final userAsync = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.loc.home ?? 'خانه'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // سلام کاربر
              if (auth.user != null)
                Text(
                  'سلام، ${auth.user!.firstName}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              const SizedBox(height: 24),

              // موجودی سکه
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.loc.balance ?? 'موجودی',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 8),
                      userAsync.when(
                        data: (user) => Text(
                          '${user.coinBalance} سکه',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(color: Colors.green),
                        ),
                        loading: () =>
                            const CircularProgressIndicator(),
                        error: (err, stack) => Text(
                          'خطا: $err',
                          style:
                              const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // دکمه‌های اصلی
              Text(
                context.loc.quickActions ?? 'عملیات سریع',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      // تصفحه مهارت‌ها
                    },
                    icon: const Icon(Icons.search),
                    label: Text(context.loc.skills ?? 'مهارت‌ها'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      // صفحه تبادل‌ها
                    },
                    icon: const Icon(Icons.swap_horiz),
                    label: Text(context.loc.swaps ?? 'تبادل‌ها'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      // صفحه گفتگو‌ها
                    },
                    icon: const Icon(Icons.message),
                    label: Text(context.loc.conversations ?? 'گفتگو‌ها'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      // صفحه اطلاعات
                    },
                    icon: const Icon(Icons.notifications),
                    label: Text(context.loc.notifications ??
                        'اطلاعات'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // دکمه خروج
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(
                            context.loc.logout ?? 'خروج'),
                        content: Text(context.loc
                                .confirmLogout ??
                            'آیا می‌خواهید خارج شوید؟'),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context, false),
                            child: Text(
                                context.loc.cancel ??
                                    'لغو'),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context, true),
                            child: Text(
                                context.loc.confirm ??
                                    'تأیید'),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true) {
                      ref.read(authProvider.notifier)
                          .logout();
                    }
                  },
                  icon: const Icon(Icons.exit_to_app),
                  label: Text(
                      context.loc.logout ?? 'خروج'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
