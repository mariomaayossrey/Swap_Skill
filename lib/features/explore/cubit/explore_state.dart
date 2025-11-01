part of 'explore_cubit.dart';

@immutable
abstract class ExploreState {}

class ExploreInitial extends ExploreState {}

class ExploreLoading extends ExploreState {}

class ExploreLoaded extends ExploreState {
  final List<ExploreUser> users;
  final String searchQuery;
  final String selectedCity;
  final String selectedSkill;

  ExploreLoaded({
    required this.users,
    this.searchQuery = '',
    this.selectedCity = '',
    this.selectedSkill = '',
  });

  ExploreLoaded copyWith({
    List<ExploreUser>? users,
    String? searchQuery,
    String? selectedCity,
    String? selectedSkill,
  }) {
    return ExploreLoaded(
      users: users ?? this.users,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCity: selectedCity ?? this.selectedCity,
      selectedSkill: selectedSkill ?? this.selectedSkill,
    );
  }
}

class ExploreError extends ExploreState {
  final String message;

  ExploreError(this.message);
}