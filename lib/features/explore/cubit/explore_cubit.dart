import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:swapskill/features/explore/models/explore_user_model.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';

part 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreState> {
  final FirebaseUserService userService;
  String? currentUserId;

  ExploreCubit({required this.userService}) : super(ExploreInitial());

  void setCurrentUser(String userId) {
    currentUserId = userId;
  }

  Future<void> loadUsers() async {
    emit(ExploreLoading());
    try {
      final users = await userService.getAllUsers(currentUserId: currentUserId);
      emit(ExploreLoaded(users: users));
    } catch (e) {
      emit(ExploreError('Failed to load users: $e'));
    }
  }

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

  void searchUsers(String query) {
    if (state is ExploreLoaded) {
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(searchQuery: query));
    }
  }

  void filterByCity(String city) {
    if (state is ExploreLoaded) {
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(selectedCity: city));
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

  List<ExploreUser> get filteredUsers {
    if (state is! ExploreLoaded) return [];

    final currentState = state as ExploreLoaded;
    List<ExploreUser> filtered = currentState.users;

    // Filter by search query
    if (currentState.searchQuery.isNotEmpty) {
      filtered = filtered.where((user) =>
      user.name.toLowerCase().contains(currentState.searchQuery.toLowerCase()) ||
          user.skills.any((skill) => skill.toLowerCase().contains(currentState.searchQuery.toLowerCase())) ||
          user.desiredSkills.any((skill) => skill.toLowerCase().contains(currentState.searchQuery.toLowerCase())) ||
          user.city.toLowerCase().contains(currentState.searchQuery.toLowerCase())
      ).toList();
    }

    // Filter by city
    if (currentState.selectedCity.isNotEmpty) {
      filtered = filtered.where((user) =>
      user.city.toLowerCase() == currentState.selectedCity.toLowerCase()
      ).toList();
    }

    // Filter by skill
    if (currentState.selectedSkill.isNotEmpty) {
      filtered = filtered.where((user) =>
      user.skills.any((skill) => skill.toLowerCase() == currentState.selectedSkill.toLowerCase()) ||
          user.desiredSkills.any((skill) => skill.toLowerCase() == currentState.selectedSkill.toLowerCase())
      ).toList();
    }

    return filtered;
  }
}