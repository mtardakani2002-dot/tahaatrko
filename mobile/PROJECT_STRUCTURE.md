# تهاترکو - Flutter Mobile App

**SwapSkill**: Hyperlocal neighborhood skill-bartering platform

## 🏗️ Project Structure

```
lib/
├── main.dart                        # App entry point
├── config/
│   ├── theme/
│   │   ├── app_theme.dart          # RTL Persian theme
│   │   ├── colors.dart             # Color palette
│   │   └── text_styles.dart        # Typography
│   ├── router/
│   │   └── app_router.dart         # GoRouter configuration
│   ├── constants/
│   │   ├── api_constants.dart      # API endpoints
│   │   ├── string_constants.dart   # Strings
│   │   └── app_constants.dart      # App constants
│   └── env.dart                     # Environment config
├── providers/
│   ├── auth_provider.dart          # Auth state
│   ├── user_provider.dart          # User profile
│   ├── skills_provider.dart        # Skills management
│   ├── swaps_provider.dart         # Swap state
│   ├── notifications_provider.dart # Notifications
│   └── connectivity_provider.dart  # Network state
├── models/
│   ├── user_model.dart
│   ├── skill_model.dart
│   ├── swap_model.dart
│   ├── rating_model.dart
│   ├── message_model.dart
│   ├── notification_model.dart
│   └── badge_model.dart
├── services/
│   ├── api_service.dart            # HTTP client
│   ├── auth_service.dart           # Auth logic
│   ├── storage_service.dart        # Secure storage
│   ├── location_service.dart       # Geolocation
│   └── socket_service.dart         # Real-time
├── screens/
│   ├── splash_screen.dart
│   ├── auth/
│   │   ├── phone_entry_screen.dart
│   │   ├── otp_verification_screen.dart
│   │   ├── national_id_screen.dart
│   │   └── profile_setup_screen.dart
│   ├── home/
│   │   ├── home_screen.dart
│   │   └── neighborhood_map_screen.dart
│   ├── skills/
│   │   ├── skill_browse_screen.dart
│   │   ├── skill_search_screen.dart
│   │   ├── skill_detail_screen.dart
│   │   └── provider_profile_screen.dart
│   ├── swaps/
│   │   ├── create_swap_screen.dart
│   │   ├── swap_history_screen.dart
│   │   ├── swap_detail_screen.dart
│   │   └── rating_screen.dart
│   ├── chat/
│   │   ├── conversations_screen.dart
│   │   └── chat_screen.dart
│   ├── notifications/
│   │   └── notifications_screen.dart
│   ├── profile/
│   │   ├── profile_screen.dart
│   │   ├── balance_screen.dart
│   │   ├── settings_screen.dart
│   │   └── badges_screen.dart
│   └── common/
│       ├── error_screen.dart
│       └── loading_screen.dart
├── widgets/
│   ├── common/
│   │   ├── app_bar.dart
│   │   ├── bottom_nav.dart
│   │   ├── loading_button.dart
│   │   └── error_dialog.dart
│   ├── skills/
│   │   ├── skill_card.dart
│   │   └── provider_card.dart
│   ├── swaps/
│   │   ├── swap_card.dart
│   │   └── rate_input.dart
│   └── chat/
│       ├── message_bubble.dart
│       └── typing_indicator.dart
└── utils/
    ├── validators.dart
    ├── formatters.dart
    ├── extensions.dart
    └── helpers.dart

assets/
├── fonts/
│   ├── YekanBakh-Regular.ttf
│   ├── YekanBakh-Bold.ttf
│   └── YekanBakh-ExtraBold.ttf
├── images/
│   ├── logo.png
│   ├── splash.png
│   └── onboarding/
├── icons/
│   └── custom_icons.svg
└── animations/
    └── loading.json

test/
├── unit/
│   ├── providers_test.dart
│   └── services_test.dart
└── widget/
    └── home_screen_test.dart
