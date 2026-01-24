
import '../../../../core/entities/UserEntity.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final UserEntity user;
  final double scrollOffset;

  HomeLoaded(this.user, {this.scrollOffset = 0.0});
}

class HomeError extends HomeState {
  final String message;

  HomeError(this.message);
}