import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus_detector/focus_detector.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/services/firebase_user_service.dart';
import '../../../auth/presentation/cubit/AuthCubit.dart';
import '../../../auth/presentation/cubit/AuthState.dart';
import '../../../auth/presentation/screens/LoginScreen.dart';
import '../../data/repositories/HomeRepositoryImpl.dart';
import '../../domain/use_cases/FetchUserDataUseCase.dart';
import '../../domain/use_cases/RefreshHomeDataUseCase.dart';
import '../cubit/HomeCubit.dart';
import '../cubit/HomeState.dart';
import '../views/widgets/ErrorState.dart';
import '../views/widgets/HomeContent.dart';
import '../views/widgets/LoadingState.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (authState is AuthAuthenticated) {
          return BlocProvider(
            create: (_) => _createHomeCubit(authState.user.id),
            child: const _HomeScreenContent(),
          );
        } else if (authState is AuthUnauthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          });
          return HomeLoadingWidget(isDarkMode: isDarkMode);
        }
        return HomeLoadingWidget(isDarkMode: isDarkMode);
      },
    );
  }

  HomeCubit _createHomeCubit(String userId) {
    final repository = HomeRepositoryImpl(
      userService: FirebaseUserService(),
    );
    final fetchUseCase = FetchUserDataUseCase(repository);
    final refreshUseCase = RefreshHomeDataUseCase(repository);

    return HomeCubit(
      fetchUserData: fetchUseCase,
      refreshHomeData: refreshUseCase,
      userId: userId,
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return FocusDetector(
      onFocusGained: () {
        context.read<HomeCubit>().onScreenFocus();
      },
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoaded) {
            return HomeContent(
              user: state.user,
              scrollOffset: state.scrollOffset,
              onRefresh: () => context.read<HomeCubit>().refreshData(),
              isDarkMode: isDarkMode,
            );
          } else if (state is HomeError) {
            return HomeErrorWidget(
              message: state.message,
              onRetry: () => context.read<HomeCubit>().fetchUserDataFromSource(),
              isDarkMode: isDarkMode,
            );
          } else {
            return HomeLoadingWidget(isDarkMode: isDarkMode);
          }
        },
      ),
    );
  }
}