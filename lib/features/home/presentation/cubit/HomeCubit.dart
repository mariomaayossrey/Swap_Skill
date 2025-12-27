

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/use_cases/FetchUserDataUseCase.dart';
import '../../domain/use_cases/RefreshHomeDataUseCase.dart';
import 'HomeState.dart';

class HomeCubit extends Cubit<HomeState> {
  final FetchUserDataUseCase fetchUserData;
  final RefreshHomeDataUseCase refreshHomeData;
  final String userId;

  Timer? _refreshTimer;
  double _scrollOffset = 0.0;
  bool _isLoading = false;
  DateTime? _lastFetchTime;

  HomeCubit({
    required this.fetchUserData,
    required this.refreshHomeData,
    required this.userId,
  }) : super(HomeInitial()) {
    _startAutoRefresh();
    fetchUserDataFromSource();
  }

  Future<void> fetchUserDataFromSource({bool forceRefresh = false}) async {
    if (_isLoading) return;

    final now = DateTime.now();
    if (!forceRefresh &&
        _lastFetchTime != null &&
        now.difference(_lastFetchTime!) < const Duration(seconds: 30) &&
        state is HomeLoaded) {
      print(' Home data is recent, skipping refresh');
      return;
    }

    try {
      _isLoading = true;
      emit(HomeLoading());
      print('Loading home data for user: $userId');

      final user = await fetchUserData.execute(userId, forceRefresh: forceRefresh);
      if (user != null) {
        _lastFetchTime = DateTime.now();
        print('Home data loaded successfully');
        emit(HomeLoaded(user, scrollOffset: _scrollOffset));
      } else {
        print(' User not found');
        emit(HomeError('User data not found'));
      }
    } catch (e) {
      print(' Error loading home data: $e');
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
    if (shouldRefresh()) {
      fetchUserDataFromSource();
    }
  }

  bool shouldRefresh() {
    if (_lastFetchTime == null) return true;
    final now = DateTime.now();
    return now.difference(_lastFetchTime!) > const Duration(seconds: 30);
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (state is HomeLoaded) {
        fetchUserDataFromSource(forceRefresh: true);
      }
    });
  }

  @override
  Future<void> close() {
    _refreshTimer?.cancel();
    return super.close();
  }
}