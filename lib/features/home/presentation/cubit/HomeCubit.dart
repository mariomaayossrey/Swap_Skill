import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/use_cases/FetchUserDataUseCase.dart';
import '../../domain/use_cases/RefreshHomeDataUseCase.dart';
import 'HomeState.dart';

class HomeCubit extends Cubit<HomeState> {
  final FetchUserDataUseCase fetchUserData;
  final RefreshHomeDataUseCase refreshHomeData;
  final String userId;

  double _scrollOffset = 0.0;
  bool _isLoading = false;

  HomeCubit({
    required this.fetchUserData,
    required this.refreshHomeData,
    required this.userId,
  }) : super(HomeInitial()) {
    fetchUserDataFromSource();
  }

  Future<void> fetchUserDataFromSource({bool forceRefresh = false}) async {
    if (_isLoading) return;

    try {
      _isLoading = true;
      emit(HomeLoading());
      print('Loading home data for user: $userId');

      final user = await fetchUserData.execute(userId, forceRefresh: forceRefresh);
      if (user != null) {
        print('Home data loaded successfully');
        emit(HomeLoaded(user, scrollOffset: _scrollOffset));
      } else {
        print('User not found');
        emit(HomeError('User data not found'));
      }
    } catch (e) {
      print('Error loading home data: $e');
      emit(HomeError('Failed to load home data: ${e.toString()}'));
    } finally {
      _isLoading = false;
    }
  }

  Future<void> refreshData({bool force = false}) async {
    print('Refreshing home data...');
    await fetchUserDataFromSource(forceRefresh: force);
  }

  Future<void> forceRefreshData() async {
    print('Force refreshing home data...');
    await fetchUserDataFromSource(forceRefresh: true);
  }

  void updateScrollOffset(double offset) {
    _scrollOffset = offset;
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      emit(HomeLoaded(currentState.user, scrollOffset: offset));
    }
  }

  void onScreenFocus() {
    print('Home page gained focus');
    // Only refresh if there's an error state
    if (state is HomeError) {
      fetchUserDataFromSource();
    }
  }
}