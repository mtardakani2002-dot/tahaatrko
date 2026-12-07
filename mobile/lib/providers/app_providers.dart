import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/token_storage.dart';
import '../services/repositories.dart';
import '../services/api_client.dart';

// ============ Core Providers ============

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

// ============ Auth State ============

class AuthState {
  final bool isAuthenticated;
  final User? user;
  final String? token;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.isAuthenticated = false,
    this.user,
    this.token,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    User? user,
    String? token,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      token: token ?? this.token,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;
  final TokenStorage _tokenStorage;

  AuthNotifier(this._authRepository, this._userRepository, this._tokenStorage)
      : super(const AuthState());

  Future<void> requestOtp(String phoneNumber) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authRepository.requestOtp(phoneNumber);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> verifyOtp(String phoneNumber, String otp) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _authRepository.verifyOtp(phoneNumber, otp);
      await _tokenStorage.saveToken(
        token: response.token,
        refreshToken: response.refreshToken,
        authResponse: response,
      );
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: response.user,
        token: response.token,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> verifyNationalId(String nationalId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _authRepository.verifyNationalId(nationalId);
      await _tokenStorage.saveToken(
        token: response.token,
        refreshToken: response.refreshToken,
        authResponse: response,
      );
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: response.user,
        token: response.token,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> resendOtp(String phoneNumber) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authRepository.resendOtp(phoneNumber);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// بازیابی جلسه از حافظه ایمن
  Future<void> restoreSession() async {
    try {
      final token = await _tokenStorage.getToken();
      final isValid = await _tokenStorage.isTokenValid();

      if (token != null && isValid) {
        // توکن معتبر است، به طور خودکار وارد شود
        state = state.copyWith(
          isAuthenticated: true,
          token: token,
          isLoading: false,
        );
      } else {
        // توکن منقضی یا ناموجود
        await logout();
      }
    } catch (e) {
      state = state.copyWith(error: 'خطا در بازیابی جلسه: $e');
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      await _tokenStorage.clearAll();
      state = const AuthState();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'خطا در خروج: $e',
      );
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final userRepository = ref.watch(userRepositoryProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  return AuthNotifier(authRepository, userRepository, tokenStorage);
});

// ============ User State ============

class UserNotifier extends StateNotifier<AsyncValue<User>> {
  final UserRepository _userRepository;

  UserNotifier(this._userRepository) : super(const AsyncValue.loading());

  Future<void> loadProfile() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _userRepository.getProfile());
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    final previousState = state;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _userRepository.updateProfile(data),
    );
    if (state.hasError) {
      state = previousState;
    }
  }

  Future<void> refreshBalance() async {
    state = await AsyncValue.guard(() => _userRepository.getBalance());
  }
}

final userProvider = StateNotifierProvider<UserNotifier, AsyncValue<User>>((ref) {
  final userRepository = ref.watch(userRepositoryProvider);
  return UserNotifier(userRepository);
});

// ============ User Skills State ============

class UserSkillsNotifier extends StateNotifier<AsyncValue<List<UserSkill>>> {
  final UserRepository _userRepository;

  UserSkillsNotifier(this._userRepository)
      : super(const AsyncValue.loading());

  Future<void> loadSkills() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _userRepository.getUserSkills());
  }

  Future<void> addSkill(Map<String, dynamic> data) async {
    final previousState = state;
    if (previousState.hasValue) {
      final newSkill = await _userRepository.addSkill(data);
      state = AsyncValue.data([...previousState.value!, newSkill]);
    }
  }

  Future<void> updateSkill(String skillId, Map<String, dynamic> data) async {
    if (state.hasValue) {
      final updatedSkill = await _userRepository.updateSkill(skillId, data);
      final skills = state.value!;
      final index = skills.indexWhere((s) => s.id == skillId);
      if (index >= 0) {
        skills[index] = updatedSkill;
        state = AsyncValue.data([...skills]);
      }
    }
  }

  Future<void> deleteSkill(String skillId) async {
    if (state.hasValue) {
      await _userRepository.deleteSkill(skillId);
      state = AsyncValue.data(
        state.value!.where((s) => s.id != skillId).toList(),
      );
    }
  }
}

final userSkillsProvider =
    StateNotifierProvider<UserSkillsNotifier, AsyncValue<List<UserSkill>>>(
        (ref) {
  final userRepository = ref.watch(userRepositoryProvider);
  return UserSkillsNotifier(userRepository);
});

// ============ Skills Catalog State ============

class SkillsNotifier extends StateNotifier<AsyncValue<PaginatedResponse<Skill>>> {
  final SkillRepository _skillRepository;

  SkillsNotifier(this._skillRepository) : super(const AsyncValue.loading());

  Future<void> loadSkills({int page = 1, int pageSize = 20}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _skillRepository.getSkills(page: page, pageSize: pageSize),
    );
  }
}

final skillsProvider = StateNotifierProvider<SkillsNotifier,
    AsyncValue<PaginatedResponse<Skill>>>((ref) {
  final skillRepository = ref.watch(skillRepositoryProvider);
  return SkillsNotifier(skillRepository);
});

// ============ Skill Search State ============

final skillSearchProvider = FutureProvider.family<
    PaginatedResponse<SkillWithProviders>,
    Map<String, dynamic>>((ref, params) async {
  final skillRepository = ref.watch(skillRepositoryProvider);
  return skillRepository.searchSkills(
    query: params['q'] as String,
    category: params['category'] as String?,
    page: params['page'] as int? ?? 1,
    pageSize: params['pageSize'] as int? ?? 20,
  );
});

// ============ Swaps State ============

class SwapsNotifier extends StateNotifier<AsyncValue<PaginatedResponse<Swap>>> {
  final SwapRepository _swapRepository;

  SwapsNotifier(this._swapRepository) : super(const AsyncValue.loading());

  Future<void> loadPendingSwaps({int page = 1, int pageSize = 20}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _swapRepository.getPendingSwaps(page: page, pageSize: pageSize),
    );
  }

  Future<void> loadHistory({int page = 1, int pageSize = 20}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _swapRepository.getSwapHistory(page: page, pageSize: pageSize),
    );
  }

  Future<Swap> createSwap(Map<String, dynamic> data) async {
    return _swapRepository.createSwapProposal(data);
  }

  Future<Swap> acceptSwap(String swapId) async {
    return _swapRepository.acceptSwap(swapId);
  }

  Future<Swap> rejectSwap(String swapId, {String? reason}) async {
    return _swapRepository.rejectSwap(swapId, reason: reason);
  }

  Future<Swap> completeSwap(String swapId) async {
    return _swapRepository.completeSwap(swapId);
  }
}

final swapsProvider = StateNotifierProvider<SwapsNotifier,
    AsyncValue<PaginatedResponse<Swap>>>((ref) {
  final swapRepository = ref.watch(swapRepositoryProvider);
  return SwapsNotifier(swapRepository);
});

// ============ Swap Detail State ============

final swapDetailProvider =
    FutureProvider.family<SwapDetail, String>((ref, swapId) async {
  final swapRepository = ref.watch(swapRepositoryProvider);
  return swapRepository.getSwapDetail(swapId);
});

// ============ Conversations State ============

class ConversationsNotifier
    extends StateNotifier<AsyncValue<PaginatedResponse<Conversation>>> {
  final ConversationRepository _conversationRepository;

  ConversationsNotifier(this._conversationRepository)
      : super(const AsyncValue.loading());

  Future<void> loadConversations({int page = 1, int pageSize = 20}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _conversationRepository.getConversations(
        page: page,
        pageSize: pageSize,
      ),
    );
  }

  Future<Conversation> createConversation(String participantId) async {
    return _conversationRepository.createConversation(participantId);
  }

  Future<void> deleteConversation(String conversationId) async {
    await _conversationRepository.deleteConversation(conversationId);
    await loadConversations();
  }
}

final conversationsProvider = StateNotifierProvider<ConversationsNotifier,
    AsyncValue<PaginatedResponse<Conversation>>>((ref) {
  final conversationRepository = ref.watch(conversationRepositoryProvider);
  return ConversationsNotifier(conversationRepository);
});

// ============ Messages State ============

final messagesProvider = FutureProvider.family<PaginatedResponse<Message>,
    Map<String, dynamic>>((ref, params) async {
  final conversationRepository = ref.watch(conversationRepositoryProvider);
  return conversationRepository.getMessages(
    params['conversationId'] as String,
    page: params['page'] as int? ?? 1,
    pageSize: params['pageSize'] as int? ?? 50,
  );
});

// ============ Notifications State ============

class NotificationsNotifier
    extends StateNotifier<AsyncValue<PaginatedResponse<Notification>>> {
  final NotificationRepository _notificationRepository;

  NotificationsNotifier(this._notificationRepository)
      : super(const AsyncValue.loading());

  Future<void> loadNotifications({int page = 1, int pageSize = 20}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _notificationRepository.getNotifications(
        page: page,
        pageSize: pageSize,
      ),
    );
  }

  Future<void> markAsRead(String notificationId) async {
    await _notificationRepository.markAsRead(notificationId);
    await loadNotifications();
  }

  Future<void> markAllAsRead() async {
    await _notificationRepository.markAllAsRead();
    await loadNotifications();
  }

  Future<void> deleteNotification(String notificationId) async {
    await _notificationRepository.deleteNotification(notificationId);
    await loadNotifications();
  }
}

final notificationsProvider = StateNotifierProvider<NotificationsNotifier,
    AsyncValue<PaginatedResponse<Notification>>>((ref) {
  final notificationRepository = ref.watch(notificationRepositoryProvider);
  return NotificationsNotifier(notificationRepository);
});

// ============ Unread Notifications Count ============

final unreadNotificationsCountProvider =
    FutureProvider<int>((ref) async {
  final notificationRepository = ref.watch(notificationRepositoryProvider);
  return notificationRepository.getUnreadCount();
});

// ============ Badges State ============

final userBadgesProvider = FutureProvider<List<UserBadge>>((ref) async {
  final badgeRepository = ref.watch(badgeRepositoryProvider);
  return badgeRepository.getUserBadges();
});

final allBadgesProvider = FutureProvider<List<Badge>>((ref) async {
  final badgeRepository = ref.watch(badgeRepositoryProvider);
  return badgeRepository.getAllBadges();
});

// ============ Transactions State ============

final transactionsProvider = FutureProvider.family<
    PaginatedResponse<Transaction>,
    Map<String, dynamic>>((ref, params) async {
  final userRepository = ref.watch(userRepositoryProvider);
  return userRepository.getTransactions(
    page: params['page'] as int? ?? 1,
    pageSize: params['pageSize'] as int? ?? 20,
  );
});

// ============ Swap Rate Calculation State (Phase 4) ============

final swapRateProvider = FutureProvider.family<double,
    Map<String, dynamic>>((ref, params) async {
  final swapRepository = ref.watch(swapRepositoryProvider);
  return swapRepository.calculateRate(
    skillId: params['skillId'] as String,
    providerId: params['providerId'] as String,
    hours: params['hours'] as int,
  );
});

// ============ Swap History State with Filters (Phase 4) ============

class SwapHistoryNotifier
    extends StateNotifier<AsyncValue<PaginatedResponse<Swap>>> {
  final SwapRepository _swapRepository;

  SwapHistoryNotifier(this._swapRepository)
      : super(const AsyncValue.loading());

  Future<void> loadHistory({
    int page = 1,
    int pageSize = 20,
    String? status,
    String? type,
    String? sort,
    String? search,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _swapRepository.getSwapHistory(
        page: page,
        pageSize: pageSize,
        status: status,
        type: type,
        sort: sort,
        search: search,
      ),
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _swapRepository.getSwapHistory(),
    );
  }
}

final swapHistoryProvider = StateNotifierProvider<SwapHistoryNotifier,
    AsyncValue<PaginatedResponse<Swap>>>((ref) {
  final swapRepository = ref.watch(swapRepositoryProvider);
  return SwapHistoryNotifier(swapRepository);
});

// ============ Active Swaps State (Phase 4) ============

class ActiveSwapsNotifier
    extends StateNotifier<AsyncValue<PaginatedResponse<Swap>>> {
  final SwapRepository _swapRepository;

  ActiveSwapsNotifier(this._swapRepository)
      : super(const AsyncValue.loading());

  Future<void> loadActive({int page = 1, int pageSize = 20}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _swapRepository.getPendingSwaps(page: page, pageSize: pageSize),
    );
  }

  Future<Swap> cancelSwap(String swapId, {String? reason}) async {
    return _swapRepository.cancelSwap(swapId, reason: reason);
  }
}

final activeSwapsProvider = StateNotifierProvider<ActiveSwapsNotifier,
    AsyncValue<PaginatedResponse<Swap>>>((ref) {
  final swapRepository = ref.watch(swapRepositoryProvider);
  return ActiveSwapsNotifier(swapRepository);
});

// ============ Swap Ratings State (Phase 4) ============

class RatingsNotifier extends StateNotifier<AsyncValue<Rating?>> {
  final RatingRepository _ratingRepository;

  RatingsNotifier(this._ratingRepository) : super(const AsyncValue.data(null));

  Future<void> loadSwapRating(String swapId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _ratingRepository.getSwapRating(swapId),
    );
  }

  Future<Rating> submitRating(Map<String, dynamic> data) async {
    final rating = await _ratingRepository.submitRating(data);
    state = AsyncValue.data(rating);
    return rating;
  }

  void clear() {
    state = const AsyncValue.data(null);
  }
}

final ratingsProvider =
    StateNotifierProvider<RatingsNotifier, AsyncValue<Rating?>>((ref) {
  final ratingRepository = ref.watch(ratingRepositoryProvider);
  return RatingsNotifier(ratingRepository);
});

// ============ User Ratings State (Phase 4) ============

final userRatingsProvider = FutureProvider.family<
    PaginatedResponse<Rating>,
    Map<String, dynamic>>((ref, params) async {
  final ratingRepository = ref.watch(ratingRepositoryProvider);
  return ratingRepository.getUserRatings(
    userId: params['userId'] as String,
    page: params['page'] as int? ?? 1,
    pageSize: params['pageSize'] as int? ?? 20,
  );
});
