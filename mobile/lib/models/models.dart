import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

// ============ User Models ============

@freezed
class User with _$User {
  const factory User({
    required String id,
    required String phoneNumber,
    required String? fullName,
    required String? nationalId,
    required String? avatar,
    required int ageGroup, // 1: child, 2: teen, 3: adult, 4: elderly
    required int gender, // 0: not specified, 1: male, 2: female
    required double latitude,
    required double longitude,
    required String neighborhood,
    required String district,
    required String city,
    required double coinBalance,
    required int trustScore,
    required bool isPhoneVerified,
    required bool isNationalIdVerified,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    required User user,
    required int totalSwaps,
    required int completedSwaps,
    required double averageRating,
    required int badges,
    required List<UserSkill> skills,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}

// ============ Skill Models ============

@freezed
class Skill with _$Skill {
  const factory Skill({
    required String id,
    required String name,
    required String farsiName,
    required String description,
    required String category,
    required String icon,
    required bool requiresVerification,
    required int minAge,
    required int maxAge,
    required DateTime createdAt,
  }) = _Skill;

  factory Skill.fromJson(Map<String, dynamic> json) => _$SkillFromJson(json);
}

@freezed
class UserSkill with _$UserSkill {
  const factory UserSkill({
    required String id,
    required String userId,
    required String skillId,
    required Skill skill,
    required int proficiencyLevel, // 1: apprentice, 2: intermediate, 3: expert, 4: master
    required String proficiencyName,
    required bool isVerified,
    required double baseRate,
    required double customRate,
    required int yearsOfExperience,
    required String bio,
    required int totalOffers,
    required DateTime createdAt,
  }) = _UserSkill;

  factory UserSkill.fromJson(Map<String, dynamic> json) =>
      _$UserSkillFromJson(json);
}

@freezed
class SkillWithProviders with _$SkillWithProviders {
  const factory SkillWithProviders({
    required Skill skill,
    required List<UserSkill> providers,
    required double averagePrice,
  }) = _SkillWithProviders;

  factory SkillWithProviders.fromJson(Map<String, dynamic> json) =>
      _$SkillWithProvidersFromJson(json);
}

// ============ Swap Models ============

@freezed
class Swap with _$Swap {
  const factory Swap({
    required String id,
    required String requesterId,
    required String providerId,
    required String userSkillId,
    required String? requesterSkillId,
    required int status, // 0: pending, 1: accepted, 2: rejected, 3: completed, 4: cancelled
    required String statusName,
    required double proposedCoins,
    required double finalCoins,
    required String? description,
    required DateTime proposedAt,
    required DateTime? acceptedAt,
    required DateTime? completedAt,
    required DateTime? rejectedAt,
  }) = _Swap;

  factory Swap.fromJson(Map<String, dynamic> json) => _$SwapFromJson(json);
}

@freezed
class SwapDetail with _$SwapDetail {
  const factory SwapDetail({
    required Swap swap,
    required User requester,
    required User provider,
    required UserSkill providedSkill,
    required UserSkill? requestedSkill,
    required Rating? requesterRating,
    required Rating? providerRating,
  }) = _SwapDetail;

  factory SwapDetail.fromJson(Map<String, dynamic> json) =>
      _$SwapDetailFromJson(json);
}

// ============ Rating Models ============

@freezed
class Rating with _$Rating {
  const factory Rating({
    required String id,
    required String swapId,
    required String raterId,
    required String rateeId,
    required int stars,
    required String? comment,
    required bool isProfessional,
    required int professionalism,
    required int reliability,
    required int communication,
    required DateTime createdAt,
  }) = _Rating;

  factory Rating.fromJson(Map<String, dynamic> json) => _$RatingFromJson(json);
}

// ============ Conversation Models ============

@freezed
class Conversation with _$Conversation {
  const factory Conversation({
    required String id,
    required String participant1Id,
    required String participant2Id,
    required String? lastMessagePreview,
    required DateTime? lastMessageAt,
    required int unreadCount,
    required bool isDeleted,
    required DateTime createdAt,
  }) = _Conversation;

  factory Conversation.fromJson(Map<String, dynamic> json) =>
      _$ConversationFromJson(json);
}

@freezed
class Message with _$Message {
  const factory Message({
    required String id,
    required String conversationId,
    required String senderId,
    required String content,
    required bool isRead,
    required DateTime createdAt,
    required DateTime? readAt,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);
}

// ============ Notification Models ============

@freezed
class Notification with _$Notification {
  const factory Notification({
    required String id,
    required String userId,
    required String type,
    required String title,
    required String message,
    required String? relatedEntity,
    required String? relatedEntityId,
    required bool isRead,
    required DateTime createdAt,
  }) = _Notification;

  factory Notification.fromJson(Map<String, dynamic> json) =>
      _$NotificationFromJson(json);
}

// ============ Badge Models ============

@freezed
class Badge with _$Badge {
  const factory Badge({
    required String id,
    required String name,
    required String farsiName,
    required String description,
    required String icon,
    required String criteriaType,
    required int criteriaValue,
  }) = _Badge;

  factory Badge.fromJson(Map<String, dynamic> json) => _$BadgeFromJson(json);
}

@freezed
class UserBadge with _$UserBadge {
  const factory UserBadge({
    required String id,
    required String userId,
    required Badge badge,
    required DateTime awardedAt,
    required int progress,
    required int target,
  }) = _UserBadge;

  factory UserBadge.fromJson(Map<String, dynamic> json) =>
      _$UserBadgeFromJson(json);
}

// ============ Transaction Models ============

@freezed
class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required String userId,
    required String type,
    required double amount,
    required String? swapId,
    required String? description,
    required double balanceBefore,
    required double balanceAfter,
    required DateTime createdAt,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);
}

// ============ Auth Models ============

@freezed
class AuthResponse with _$AuthResponse {
  const factory AuthResponse({
    required String token,
    required User user,
    required bool isNewUser,
  }) = _AuthResponse;

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);
}

@freezed
class OtpResponse with _$OtpResponse {
  const factory OtpResponse({
    required bool success,
    required String? message,
  }) = _OtpResponse;

  factory OtpResponse.fromJson(Map<String, dynamic> json) =>
      _$OtpResponseFromJson(json);
}

// ============ API Response Models ============

@freezed
class ApiResponse<T> with _$ApiResponse<T> {
  const factory ApiResponse({
    required bool success,
    required T? data,
    required String? message,
    required int? code,
  }) = _ApiResponse<T>;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) =>
      _$ApiResponseFromJson(json, fromJsonT);
}

@freezed
class PaginatedResponse<T> with _$PaginatedResponse<T> {
  const factory PaginatedResponse({
    required List<T> items,
    required int total,
    required int page,
    required int pageSize,
    required int totalPages,
  }) = _PaginatedResponse<T>;

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) =>
      _$PaginatedResponseFromJson(json, fromJsonT);
}
