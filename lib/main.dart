import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/core/services/firebase_auth_service.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'package:swapskill/features/auth/screens/splash_screen.dart';
import 'package:swapskill/features/chat/cubit/chat_cubit.dart';
import 'package:swapskill/features/chat/repository/chat_repository.dart';

import 'package:swapskill/features/explore/cubit/explore_cubit.dart';
import 'package:swapskill/features/explore/repository/friend_request_repository.dart';
import 'core/providers/theme_provider.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    final FirebaseUserService userService = FirebaseUserService();
    final FriendRequestRepository friendRequestRepository = FriendRequestRepository();

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,

      builder: (_, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (context) => LocaleProvider()),
            ChangeNotifierProvider(create: (context) => AppThemeProvider()),
          ],
          child: Consumer2<LocaleProvider, AppThemeProvider>(
            builder: (context, localeProvider, appThemeProvider, _) {
              return MultiBlocProvider(
                providers: [
                  BlocProvider<AuthCubit>(
                    create: (context) => AuthCubit(
                      authService: FirebaseAuthService(),
                      userService: userService,
                    ),
                  ),
                  BlocProvider<ChatCubit>(
                    create: (context) => ChatCubit(ChatRepository()),
                  ),
                  BlocProvider<ExploreCubit>(
                    create: (context) => ExploreCubit(
                      userService: userService,
                      friendRequestRepository: friendRequestRepository,
                    ),
                  ),
                ],
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  title: 'SwapSkill',
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: appThemeProvider.themeMode,
                  locale: localeProvider.locale,

                  supportedLocales: const [
                    Locale('en', ''),
                    Locale('ar', ''),
                  ],
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],

                  localeResolutionCallback: (locale, supportedLocales) {
                    for (var supportedLocale in supportedLocales) {
                      if (supportedLocale.languageCode == locale?.languageCode) {
                        return supportedLocale;
                      }
                    }
                    return supportedLocales.first;
                  },

                  home: SplashScreen(),


                ),
              );
            },
          ),
        );
      },

      );
  }
}
