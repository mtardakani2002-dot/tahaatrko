import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../screens/splash_screen.dart';
import '../../screens/auth/phone_entry_screen.dart';
import '../../screens/auth/otp_verification_screen.dart';
import '../../screens/auth/national_id_verification_screen.dart';
import '../../screens/auth/profile_setup_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/skills_list_screen.dart';
import '../../screens/skill_detail_screen.dart';
import '../../screens/provider_profile_screen.dart';
import '../../screens/swaps/create_swap_screen.dart';
import '../../screens/swaps/swap_detail_screen.dart';
import '../../screens/swaps/rating_screen.dart';
import '../../screens/swaps/swap_history_screen.dart';
import '../../providers/app_providers.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      // جلب وضعیت احراز هویت
      final auth = ref.watch(authProvider);
      final isAuthenticated = auth.isAuthenticated;
      final isOnSplash = state.matchedLocation == '/';
      final isOnAuthPage = state.matchedLocation.startsWith('/auth');

      // اگر کاربر وارد شده و در صفحه احراز هویت است، برو به خانه
      if (isAuthenticated && isOnAuthPage) {
        return '/home';
      }

      // اگر کاربر وارد شده است و در صفحه شروع است، برو به خانه
      if (isAuthenticated && isOnSplash) {
        return '/home';
      }

      // اگر کاربر وارد نشده است و سعی می‌کند به صفحه محافظت شده برود
      if (!isAuthenticated && !isOnAuthPage && !isOnSplash) {
        return '/';
      }

      return null; // بدون تغییر
    },
    routes: [
      // Splash
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: '/auth/phone',
        name: 'phone_entry',
        builder: (context, state) => const PhoneEntryScreen(),
      ),

      GoRoute(
        path: '/auth/otp',
        name: 'otp_verification',
        builder: (context, state) {
          final phoneNumber = state.extra as String? ?? '';
          return OtpVerificationScreen(phoneNumber: phoneNumber);
        },
      ),

      GoRoute(
        path: '/auth/national-id',
        name: 'national_id_verification',
        builder: (context, state) {
          final extras = state.extra as Map<String, dynamic>? ?? {};
          final phoneNumber = extras['phoneNumber'] as String? ?? '';
          return NationalIdVerificationScreen(phoneNumber: phoneNumber);
        },
      ),

      GoRoute(
        path: '/auth/profile-setup',
        name: 'profile_setup',
        builder: (context, state) {
          final extras = state.extra as Map<String, dynamic>? ?? {};
          final phoneNumber = extras['phoneNumber'] as String? ?? '';
          final nationalId = extras['nationalId'] as String? ?? '';
          return ProfileSetupScreen(
            phoneNumber: phoneNumber,
            nationalId: nationalId,
          );
        },
      ),

      // Home
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      GoRoute(
        path: '/neighborhood-map',
        name: 'neighborhood_map',
        builder: (context, state) => const Placeholder(),
      ),

      // Skills
      GoRoute(
        path: '/skills/browse',
        name: 'skill_browse',
        builder: (context, state) => const SkillsListScreen(),
      ),

      GoRoute(
        path: '/skills/:id',
        name: 'skill-detail',
        builder: (context, state) {
          final skillId = state.pathParameters['id']!;
          return SkillDetailScreen(skillId: skillId);
        },
      ),

      GoRoute(
        path: '/provider/:id',
        name: 'provider-profile',
        builder: (context, state) {
          final userId = state.pathParameters['id']!;
          return ProviderProfileScreen(userId: userId);
        },
      ),

      // Swaps
      GoRoute(
        path: '/swaps/create',
        name: 'create-swap',
        builder: (context, state) {
          final extras = state.extra as Map<String, dynamic>? ?? {};
          final skillId = extras['skillId'] as String? ?? '';
          final providerId = extras['providerId'] as String? ?? '';
          return CreateSwapScreen(
            skillId: skillId,
            providerId: providerId,
          );
        },
      ),

      GoRoute(
        path: '/swaps/history',
        name: 'swap-history',
        builder: (context, state) => const SwapHistoryScreen(),
      ),

      GoRoute(
        path: '/swaps/:id',
        name: 'swap-detail',
        builder: (context, state) {
          final swapId = state.pathParameters['id']!;
          return SwapDetailScreen(swapId: swapId);
        },
      ),

      GoRoute(
        path: '/swaps/:id/rate',
        name: 'swap-rate',
        builder: (context, state) {
          final swapId = state.pathParameters['id']!;
          final extras = state.extra as Map<String, dynamic>? ?? {};
          final ratedUserId = extras['ratedUserId'] as String? ?? '';
          final ratedUserName = extras['ratedUserName'] as String? ?? '';
          final ratedUserAvatar = extras['ratedUserAvatar'] as String?;
          final skillName = extras['skillName'] as String?;

          return RatingScreen(
            swapId: swapId,
            ratedUserId: ratedUserId,
            ratedUserName: ratedUserName,
            ratedUserAvatar: ratedUserAvatar,
            skillName: skillName,
          );
        },
      ),

      // Chat
      GoRoute(
        path: '/conversations',
        name: 'conversations',
        builder: (context, state) => const Placeholder(),
      ),

      GoRoute(
        path: '/conversations/:id',
        name: 'chat',
        builder: (context, state) {
          final conversationId = state.pathParameters['id']!;
          return Placeholder(); // TODO: Implement ChatScreen
        },
      ),

      // Notifications
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const Placeholder(),
      ),

      // Profile
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const Placeholder(),
      ),

      GoRoute(
        path: '/profile/balance',
        name: 'profile-balance',
        builder: (context, state) => const Placeholder(),
      ),

      GoRoute(
        path: '/profile/badges',
        name: 'profile-badges',
        builder: (context, state) => const Placeholder(),
      ),

      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const Placeholder(),
      ),
    ],
  );
});

/// Provider برای شنیدن تغییرات مسیر
final currentRouteProvider = Provider<String>((ref) {
  return ref.watch(goRouterProvider).location;
});
