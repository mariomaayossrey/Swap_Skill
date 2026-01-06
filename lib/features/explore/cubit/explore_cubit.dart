import 'dart:convert';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'package:swapskill/features/explore/repository/friend_request_repository.dart';

import '../../auth/models/user_model.dart';

part 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreState> {
  final FirebaseUserService userService;
  final FriendRequestRepository friendRequestRepository;

  String? currentUserId;
  List<UserModel> _cachedUsers = [];
  bool _hasLoaded = false;
  DateTime? _lastLoadTime;

  // Image cache to prevent repeated base64 decoding
  final Map<String, ImageProvider> _imageCache = {};

  // Cache duration in minutes
  static const int cacheDurationMinutes = 5;

  ExploreCubit({
    required this.userService,
    required this.friendRequestRepository,
  }) : super(ExploreInitial());

  void setCurrentUser(String userId) {
    currentUserId = userId;
  }

  bool get shouldReload {
    return !_hasLoaded ||
        _lastLoadTime == null ||
        DateTime.now().difference(_lastLoadTime!).inMinutes > cacheDurationMinutes;
  }

  Future<void> loadUsers({bool forceRefresh = false}) async {
    // Return cached data if available and not forcing refresh
    if (!forceRefresh && _hasLoaded && _cachedUsers.isNotEmpty) {
      emit(ExploreLoaded(users: _cachedUsers));
      return;
    }

    emit(ExploreLoading());
    try {
      final users = await userService.getAllUsers(currentUserId: currentUserId);

      // Cache the results
      _cachedUsers = users;
      _hasLoaded = true;
      _lastLoadTime = DateTime.now();

      // Pre-cache images
      _preCacheImages(users);

      emit(ExploreLoaded(users: users));
    } catch (e) {
      emit(ExploreError('Failed to load users: $e'));
    }
  }

  // Pre-cache images to prevent repeated decoding
  void _preCacheImages(List<UserModel> users) {
    for (final user in users) {
      getCachedImageProvider(user);
    }
  }

  // Get cached image provider or create and cache it
  ImageProvider? getCachedImageProvider(UserModel user) {
    final cacheKey = user.id;

    if (_imageCache.containsKey(cacheKey)) {
      return _imageCache[cacheKey];
    }

    final imageProvider = _createImageProvider(user);
    if (imageProvider != null) {
      _imageCache[cacheKey] = imageProvider;
    }

    return imageProvider;
  }

  ImageProvider? _createImageProvider(UserModel user) {
    if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        debugPrint('Error decoding base64 image: $e');
        // Fall back to URL if base64 fails
      }
    }


    return null;
  }

  Future<void> loadSkillMatches(List<String> mySkills, {bool forceRefresh = false}) async {
    if (mySkills.isEmpty) {
      await loadUsers(forceRefresh: forceRefresh);
      return;
    }

    // For skill matches, we'll always fetch fresh data since it's a different query
    emit(ExploreLoading());
    try {
      final users = await userService.getUsersBySkillMatch(mySkills, currentUserId: currentUserId);
      // Cache images for skill matches too
      _preCacheImages(users);
      emit(ExploreLoaded(users: users));
    } catch (e) {
      emit(ExploreError('Failed to load skill matches: $e'));
    }
  }

  void searchUsers(String query) {
    if (state is ExploreLoaded) {
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(searchQuery: query));
    }
  }



  void filterBySkill(String skill) {
    if (state is ExploreLoaded) {
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(selectedSkill: skill));
    }
  }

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

  List<UserModel> get filteredUsers {
    if (state is! ExploreLoaded) return [];

    final currentState = state as ExploreLoaded;
    List<UserModel> filtered = currentState.users;

    if (currentState.searchQuery.isNotEmpty) {
      filtered = filtered.where((user) =>
      user.username!.toLowerCase().contains(currentState.searchQuery.toLowerCase()) ||
          user.skillsList!.any((skill) => skill.toLowerCase().contains(currentState.searchQuery.toLowerCase())) ||
          user.skillsWantToLearn!.any((skill) => skill.toLowerCase().contains(currentState.searchQuery.toLowerCase()))
      ).toList();
    }

    if (currentState.selectedSkill.isNotEmpty) {
      filtered = filtered.where((user) =>
      user.skillsList!.any((skill) => skill.toLowerCase() == currentState.selectedSkill.toLowerCase()) ||
          user.skillsWantToLearn!.any((skill) => skill.toLowerCase() == currentState.selectedSkill.toLowerCase())
      ).toList();
    }

    return filtered;
  }

  Future<void> sendFriendRequest(String receiverId) async {
    // Get current user ID from FirebaseAuth if not set
    String? senderId = currentUserId;
    if (senderId == null) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        debugPrint('❌ Cannot send friend request: User not authenticated');
        throw Exception('User not authenticated');
      }
      senderId = currentUser.uid;
      currentUserId = senderId; // Cache it for future use
    }

    // Validate: don't send request to yourself
    if (senderId == receiverId) {
      debugPrint('❌ Cannot send friend request to yourself');
      throw Exception('Cannot send friend request to yourself');
    }

    try {
      // Check if users are already friends
      final alreadyFriends = await friendRequestRepository.isFriend(senderId, receiverId);
      if (alreadyFriends) {
        debugPrint('❌ Users are already friends');
        throw Exception('Users are already friends');
      }

      // Check if request already exists
      final requestExists = await friendRequestRepository.isRequestPending(senderId, receiverId);
      if (requestExists) {
        debugPrint('❌ Friend request already pending');
        throw Exception('Friend request already pending');
      }

      // Check if there's a reverse request (receiver already sent a request to sender)
      final reverseRequestExists = await friendRequestRepository.isRequestPending(receiverId, senderId);
      if (reverseRequestExists) {
        debugPrint('❌ User has already sent you a friend request');
        throw Exception('User has already sent you a friend request');
      }

      // Send the friend request
      await friendRequestRepository.sendFriendRequest(
        senderId: senderId,
        receiverId: receiverId,
      );
      
      debugPrint('✅ Friend request sent successfully from $senderId to $receiverId');
    } catch (e) {
      debugPrint('❌ Failed to send friend request: $e');
      rethrow; // Re-throw so the UI can handle it
    }
  }

  /// Cancel any pending friend request sent by the current user to [receiverId].
  /// After cancelling, this refreshes the users list to update UI.
  Future<void> cancelFriendRequest(String receiverId) async {
    if (currentUserId == null) return;

    try {
      await friendRequestRepository.cancelFriendRequest(senderId: currentUserId!, receiverId: receiverId);
      // Refresh users to update pending/connect state in UI
      await loadUsers(forceRefresh: true);
    } catch (e) {
      debugPrint('Failed to cancel friend request: $e');
      // Optionally emit an error state; keeping silent for UX
    }
  }

  Future<void> acceptFriendRequest(String requestId, String senderId, String receiverId) async {
    try {
      await friendRequestRepository.acceptFriendRequest(requestId, senderId, receiverId);
      // Refresh data after accepting friend request
      await loadUsers(forceRefresh: true);
    } catch (e) {
      emit(ExploreError('Failed to accept friend request: $e'));
    }
  }

  Future<bool> isConnected(String otherUserId) async {
    if (currentUserId == null) return false;
    return await friendRequestRepository.isFriend(currentUserId!, otherUserId);
  }

  Future<bool> isRequestPending(String otherUserId) async {
    if (currentUserId == null) return false;
    return await friendRequestRepository.isRequestPending(currentUserId!, otherUserId);
  }

  // In your ExploreCubit, add a method to check for pending requests
  Future<int> getPendingRequestsCount() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return 0;

      final requestsSnapshot = await FirebaseFirestore.instance
          .collection('friend_requests')
          .where('receiverId', isEqualTo: currentUser.uid)
          .where('status', isEqualTo: 'pending')
          .get();

      return requestsSnapshot.docs.length;
    } catch (e) {
      print('Error getting pending requests count: $e');
      return 0;
    }
  }

  // Clear cache when needed (like on logout)
  void clearCache() {
    _cachedUsers = [];
    _hasLoaded = false;
    _lastLoadTime = null;
    _imageCache.clear();
  }

  // Get cached users count for debugging
  int get cachedUsersCount => _cachedUsers.length;

  // Check if data is stale
  bool get isDataStale {
    return _lastLoadTime == null ||
        DateTime.now().difference(_lastLoadTime!).inMinutes > cacheDurationMinutes;
  }

  // Get image cache size for debugging
  int get imageCacheSize => _imageCache.length;
}

