import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:swapskill/features/explore/models/explore_user_model.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'package:swapskill/features/explore/repository/friend_request_repository.dart';

part 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreState> {
  final FirebaseUserService userService;
  final FriendRequestRepository friendRequestRepository;

  String? currentUserId;

  ExploreCubit({
    required this.userService,
    required this.friendRequestRepository,
  }) : super(ExploreInitial());

  void setCurrentUser(String userId) {
    currentUserId = userId;
  }

  /// تحميل كل المستخدمين
  Future<void> loadUsers() async {
    emit(ExploreLoading());
    try {
      final users = await userService.getAllUsers(currentUserId: currentUserId);
      emit(ExploreLoaded(users: users));
    } catch (e) {
      emit(ExploreError('Failed to load users: $e'));
    }
  }

  /// تحميل المستخدمين المتطابقين مع المهارات
  Future<void> loadSkillMatches(List<String> mySkills) async {
    if (mySkills.isEmpty) {
      await loadUsers();
      return;
    }

    emit(ExploreLoading());
    try {
      final users = await userService.getUsersBySkillMatch(mySkills, currentUserId: currentUserId);
      emit(ExploreLoaded(users: users));
    } catch (e) {
      emit(ExploreError('Failed to load skill matches: $e'));
    }
  }

  /// البحث بين المستخدمين
  void searchUsers(String query) {
    if (state is ExploreLoaded) {
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(searchQuery: query));
    }
  }

  /// فلترة حسب المدينة
  void filterByCity(String city) {
    if (state is ExploreLoaded) {
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(selectedCity: city));
    }
  }

  /// فلترة حسب المهارة
  void filterBySkill(String skill) {
    if (state is ExploreLoaded) {
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(selectedSkill: skill));
    }
  }

  /// مسح كل الفلاتر
  void clearFilters() {
    if (state is ExploreLoaded) {
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(
        searchQuery: '',
        selectedCity: '',
        selectedSkill: '',
      ));
    }
  }

  /// قائمة المستخدمين بعد تطبيق الفلاتر والبحث
  List<ExploreUser> get filteredUsers {
    if (state is! ExploreLoaded) return [];

    final currentState = state as ExploreLoaded;
    List<ExploreUser> filtered = currentState.users;

    // البحث
    if (currentState.searchQuery.isNotEmpty) {
      filtered = filtered.where((user) =>
      user.name.toLowerCase().contains(currentState.searchQuery.toLowerCase()) ||
          user.skills.any((skill) => skill.toLowerCase().contains(currentState.searchQuery.toLowerCase())) ||
          user.desiredSkills.any((skill) => skill.toLowerCase().contains(currentState.searchQuery.toLowerCase())) ||
          user.city.toLowerCase().contains(currentState.searchQuery.toLowerCase())
      ).toList();
    }

    // فلترة حسب المدينة
    if (currentState.selectedCity.isNotEmpty) {
      filtered = filtered.where((user) =>
      user.city.toLowerCase() == currentState.selectedCity.toLowerCase()
      ).toList();
    }

    // فلترة حسب المهارة
    if (currentState.selectedSkill.isNotEmpty) {
      filtered = filtered.where((user) =>
      user.skills.any((skill) => skill.toLowerCase() == currentState.selectedSkill.toLowerCase()) ||
          user.desiredSkills.any((skill) => skill.toLowerCase() == currentState.selectedSkill.toLowerCase())
      ).toList();
    }

    return filtered;
  }

  /// =========================
  /// Friend Request Logic
  /// =========================

  /// إرسال طلب صداقة
  Future<void> sendFriendRequest(String receiverId) async {
    if (currentUserId == null) return;

    try {
      emit(ExploreLoading());
      await friendRequestRepository.sendFriendRequest(
        senderId: currentUserId!,
        receiverId: receiverId,
      );
      emit(ExploreLoaded(users: filteredUsers));
    } catch (e) {
      emit(ExploreError('Failed to send friend request: $e'));
    }
  }

  /// قبول طلب صداقة
  Future<void> acceptFriendRequest(String requestId, String senderId, String receiverId) async {
    try {
      emit(ExploreLoading());
      await friendRequestRepository.acceptFriendRequest(requestId, senderId, receiverId);
      emit(ExploreLoaded(users: filteredUsers));
    } catch (e) {
      emit(ExploreError('Failed to accept friend request: $e'));
    }
  }

  /// التحقق إذا المستخدمين أصدقاء
  Future<bool> isConnected(String otherUserId) async {
    if (currentUserId == null) return false;
    return await friendRequestRepository.isFriend(currentUserId!, otherUserId);
  }

  /// التحقق إذا فيه طلب صداقة معلق
  Future<bool> isRequestPending(String otherUserId) async {
    if (currentUserId == null) return false;
    return await friendRequestRepository.isRequestPending(currentUserId!, otherUserId);
  }
}
