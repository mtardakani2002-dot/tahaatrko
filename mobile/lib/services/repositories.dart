import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/constants/app_constants.dart';
import '../models/models.dart';
import 'api_client.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  Future<OtpResponse> requestOtp(String phoneNumber) async {
    return _apiClient.post(
      ApiConstants.requestOtp,
      data: {'phoneNumber': phoneNumber},
      deserializer: (data) => OtpResponse.fromJson(data),
    );
  }

  Future<AuthResponse> verifyOtp(String phoneNumber, String otp) async {
    return _apiClient.post(
      ApiConstants.verifyOtp,
      data: {
        'phoneNumber': phoneNumber,
        'otp': otp,
      },
      deserializer: (data) => AuthResponse.fromJson(data),
    );
  }

  Future<AuthResponse> verifyNationalId(String nationalId) async {
    return _apiClient.post(
      ApiConstants.verifyNationalId,
      data: {'nationalId': nationalId},
      deserializer: (data) => AuthResponse.fromJson(data),
    );
  }

  Future<OtpResponse> resendOtp(String phoneNumber) async {
    return _apiClient.post(
      ApiConstants.resendOtp,
      data: {'phoneNumber': phoneNumber},
      deserializer: (data) => OtpResponse.fromJson(data),
    );
  }

  Future<bool> completeProfile({
    required String firstName,
    required String lastName,
    required String bio,
    required String gender,
    required String ageGroup,
    String? avatar,
  }) async {
    return _apiClient.post(
      ApiConstants.completeProfile,
      data: {
        'firstName': firstName,
        'lastName': lastName,
        'bio': bio,
        'gender': gender,
        'ageGroup': ageGroup,
        if (avatar != null) 'avatarUrl': avatar,
      },
      deserializer: (data) => true,
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRepository(apiClient);
});

class UserRepository {
  final ApiClient _apiClient;

  UserRepository(this._apiClient);

  Future<User> getProfile() async {
    return _apiClient.get(
      ApiConstants.userProfile,
      deserializer: (data) => User.fromJson(data['user']),
    );
  }

  Future<User> updateProfile(Map<String, dynamic> data) async {
    return _apiClient.put(
      ApiConstants.userProfile,
      data: data,
      deserializer: (data) => User.fromJson(data['user']),
    );
  }

  Future<List<UserSkill>> getUserSkills() async {
    return _apiClient.get(
      ApiConstants.userSkills,
      deserializer: (data) {
        final skills = data['skills'] as List;
        return skills.map((s) => UserSkill.fromJson(s)).toList();
      },
    );
  }

  Future<UserSkill> addSkill(Map<String, dynamic> data) async {
    return _apiClient.post(
      ApiConstants.userSkills,
      data: data,
      deserializer: (data) => UserSkill.fromJson(data['skill']),
    );
  }

  Future<UserSkill> updateSkill(String skillId, Map<String, dynamic> data) async {
    return _apiClient.put(
      '${ApiConstants.userSkills}/$skillId',
      data: data,
      deserializer: (data) => UserSkill.fromJson(data['skill']),
    );
  }

  Future<void> deleteSkill(String skillId) async {
    return _apiClient.delete(
      '${ApiConstants.userSkills}/$skillId',
      deserializer: (_) => null,
    );
  }

  Future<User> getBalance() async {
    return _apiClient.get(
      ApiConstants.userBalance,
      deserializer: (data) => User.fromJson(data['user']),
    );
  }

  Future<PaginatedResponse<Transaction>> getTransactions({
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      ApiConstants.userTransactions,
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<Transaction>.fromJson(
        data,
        (json) => Transaction.fromJson(json as Map<String, dynamic>),
      ),
    );
  }

  Future<PaginatedResponse<UserSkill>> getNearbyProviders({
    required String skillId,
    double? latitude,
    double? longitude,
    double distance = 50.0,
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      ApiConstants.nearbyProviders,
      queryParameters: {
        'skillId': skillId,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        'distance': distance,
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<UserSkill>.fromJson(
        data,
        (json) => UserSkill.fromJson(json as Map<String, dynamic>),
      ),
    );
  }

  Future<User> getNeighborhood() async {
    return _apiClient.get(
      ApiConstants.neighborhood,
      deserializer: (data) => User.fromJson(data['user']),
    );
  }

  Future<User> getUserProfile(String userId) async {
    return _apiClient.get(
      '${ApiConstants.users}/$userId',
      deserializer: (data) => User.fromJson(data['user']),
    );
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return UserRepository(apiClient);
});

class SkillRepository {
  final ApiClient _apiClient;

  SkillRepository(this._apiClient);

  Future<PaginatedResponse<Skill>> getSkills({
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      ApiConstants.skills,
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<Skill>.fromJson(
        data,
        (json) => Skill.fromJson(json as Map<String, dynamic>),
      ),
    );
  }

  Future<PaginatedResponse<SkillWithProviders>> searchSkills({
    required String query,
    String? category,
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      ApiConstants.skillsSearch,
      queryParameters: {
        'q': query,
        if (category != null) 'category': category,
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<SkillWithProviders>.fromJson(
        data,
        (json) => SkillWithProviders.fromJson(json as Map<String, dynamic>),
      ),
    );
  }

  Future<Skill> getSkillDetail(String skillId) async {
    return _apiClient.get(
      '${ApiConstants.skills}/$skillId',
      deserializer: (data) => Skill.fromJson(data['skill']),
    );
  }

  Future<PaginatedResponse<Skill>> getRecommendedSkills({
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      ApiConstants.skillsRecommend,
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<Skill>.fromJson(
        data,
        (json) => Skill.fromJson(json as Map<String, dynamic>),
      ),
    );
  }

  Future<PaginatedResponse<Skill>> getSkills({
    String? search,
    String? category,
    String? proficiency,
    String sortBy = 'rating',
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      ApiConstants.skills,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        if (category != null) 'category': category,
        if (proficiency != null) 'proficiency': proficiency,
        'sortBy': sortBy,
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<Skill>.fromJson(
        data,
        (json) => Skill.fromJson(json as Map<String, dynamic>),
      ),
    );
  }

  Future<PaginatedResponse<Skill>> getSkillsByProvider(
    String userId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      '${ApiConstants.users}/$userId/skills',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<Skill>.fromJson(
        data,
        (json) => Skill.fromJson(json as Map<String, dynamic>),
      ),
    );
  }
}

final skillRepositoryProvider = Provider<SkillRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return SkillRepository(apiClient);
});

class SwapRepository {
  final ApiClient _apiClient;

  SwapRepository(this._apiClient);

  Future<Swap> createSwapProposal(Map<String, dynamic> data) async {
    return _apiClient.post(
      ApiConstants.swaps,
      data: data,
      deserializer: (data) => Swap.fromJson(data['swap']),
    );
  }

  Future<double> calculateRate({
    required String skillId,
    required String providerId,
    required int hours,
  }) async {
    final data = await _apiClient.get(
      ApiConstants.swapCalculateRate,
      queryParameters: {
        'skillId': skillId,
        'providerId': providerId,
        'hours': hours,
      },
      deserializer: (data) => data,
    );
    return (data['rate'] as num).toDouble();
  }

  Future<Swap> acceptSwap(String swapId) async {
    return _apiClient.post(
      '${ApiConstants.swaps}/$swapId/accept',
      deserializer: (data) => Swap.fromJson(data['swap']),
    );
  }

  Future<Swap> rejectSwap(String swapId, {String? reason}) async {
    return _apiClient.post(
      '${ApiConstants.swaps}/$swapId/reject',
      data: if (reason != null) {'reason': reason},
      deserializer: (data) => Swap.fromJson(data['swap']),
    );
  }

  Future<Swap> completeSwap(String swapId) async {
    return _apiClient.post(
      '${ApiConstants.swaps}/$swapId/complete',
      deserializer: (data) => Swap.fromJson(data['swap']),
    );
  }

  Future<Swap> cancelSwap(String swapId, {String? reason}) async {
    return _apiClient.post(
      '${ApiConstants.swaps}/$swapId/cancel',
      data: if (reason != null) {'reason': reason},
      deserializer: (data) => Swap.fromJson(data['swap']),
    );
  }

  Future<SwapDetail> getSwapDetail(String swapId) async {
    return _apiClient.get(
      '${ApiConstants.swaps}/$swapId',
      deserializer: (data) => SwapDetail.fromJson(data['swap']),
    );
  }

  Future<PaginatedResponse<Swap>> getPendingSwaps({
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      ApiConstants.swapsPending,
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<Swap>.fromJson(
        data,
        (json) => Swap.fromJson(json as Map<String, dynamic>),
      ),
    );
  }

  Future<PaginatedResponse<Swap>> getSwapHistory({
    int page = 1,
    int pageSize = 20,
    String? status,
    String? type,
    String? sort,
    String? search,
  }) async {
    return _apiClient.get(
      ApiConstants.swapsHistory,
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        if (status != null) 'status': status,
        if (type != null) 'type': type,
        if (sort != null) 'sort': sort,
        if (search != null) 'search': search,
      },
      deserializer: (data) => PaginatedResponse<Swap>.fromJson(
        data,
        (json) => Swap.fromJson(json as Map<String, dynamic>),
      ),
    );
  }
}

final swapRepositoryProvider = Provider<SwapRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return SwapRepository(apiClient);
});

class ConversationRepository {
  final ApiClient _apiClient;

  ConversationRepository(this._apiClient);

  Future<PaginatedResponse<Conversation>> getConversations({
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      ApiConstants.conversations,
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<Conversation>.fromJson(
        data,
        (json) => Conversation.fromJson(json as Map<String, dynamic>),
      ),
    );
  }

  Future<Conversation> createConversation(String participantId) async {
    return _apiClient.post(
      ApiConstants.conversations,
      data: {'participantId': participantId},
      deserializer: (data) => Conversation.fromJson(data['conversation']),
    );
  }

  Future<PaginatedResponse<Message>> getMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    return _apiClient.get(
      ApiConstants.messages.replaceFirst('{id}', conversationId),
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<Message>.fromJson(
        data,
        (json) => Message.fromJson(json as Map<String, dynamic>),
      ),
    );
  }

  Future<Message> sendMessage(String conversationId, String content) async {
    return _apiClient.post(
      '${ApiConstants.conversations}/$conversationId/messages',
      data: {'content': content},
      deserializer: (data) => Message.fromJson(data['message']),
    );
  }

  Future<void> deleteConversation(String conversationId) async {
    return _apiClient.delete(
      '${ApiConstants.conversations}/$conversationId',
      deserializer: (_) => null,
    );
  }
}

final conversationRepositoryProvider = Provider<ConversationRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ConversationRepository(apiClient);
});

class RatingRepository {
  final ApiClient _apiClient;

  RatingRepository(this._apiClient);

  Future<Rating> submitRating(Map<String, dynamic> data) async {
    return _apiClient.post(
      ApiConstants.ratings,
      data: data,
      deserializer: (data) => Rating.fromJson(data['rating']),
    );
  }

  Future<Rating?> getSwapRating(String swapId) async {
    try {
      final data = await _apiClient.get(
        '${ApiConstants.ratingsBySwap}/$swapId',
        deserializer: (data) => data,
      );
      if (data['rating'] != null) {
        return Rating.fromJson(data['rating']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<PaginatedResponse<Rating>> getUserRatings({
    required String userId,
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      '${ApiConstants.ratings}/$userId',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<Rating>.fromJson(
        data,
        (json) => Rating.fromJson(json as Map<String, dynamic>),
      ),
    );
  }
}

final ratingRepositoryProvider = Provider<RatingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return RatingRepository(apiClient);
});

class NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepository(this._apiClient);

  Future<PaginatedResponse<Notification>> getNotifications({
    int page = 1,
    int pageSize = 20,
  }) async {
    return _apiClient.get(
      ApiConstants.notifications,
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
      deserializer: (data) => PaginatedResponse<Notification>.fromJson(
        data,
        (json) => Notification.fromJson(json as Map<String, dynamic>),
      ),
    );
  }

  Future<int> getUnreadCount() async {
    return _apiClient.get(
      '${ApiConstants.notifications}/unread/count',
      deserializer: (data) => data['count'] as int,
    );
  }

  Future<Notification> markAsRead(String notificationId) async {
    return _apiClient.put(
      '${ApiConstants.notifications}/$notificationId/read',
      deserializer: (data) => Notification.fromJson(data['notification']),
    );
  }

  Future<void> markAllAsRead() async {
    return _apiClient.put(
      '${ApiConstants.notifications}/read-all',
      deserializer: (_) => null,
    );
  }

  Future<void> deleteNotification(String notificationId) async {
    return _apiClient.delete(
      '${ApiConstants.notifications}/$notificationId',
      deserializer: (_) => null,
    );
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return NotificationRepository(apiClient);
});

class BadgeRepository {
  final ApiClient _apiClient;

  BadgeRepository(this._apiClient);

  Future<List<Badge>> getAllBadges() async {
    return _apiClient.get(
      ApiConstants.badges,
      deserializer: (data) {
        final badges = data['badges'] as List;
        return badges.map((b) => Badge.fromJson(b)).toList();
      },
    );
  }

  Future<List<UserBadge>> getUserBadges() async {
    return _apiClient.get(
      '${ApiConstants.badges}/user',
      deserializer: (data) {
        final badges = data['badges'] as List;
        return badges.map((b) => UserBadge.fromJson(b)).toList();
      },
    );
  }
}

final badgeRepositoryProvider = Provider<BadgeRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return BadgeRepository(apiClient);
});
