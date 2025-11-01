import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/screens/login_screen.dart';
import 'package:swapskill/core/services/firebase_auth_service.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'package:swapskill/features/auth/screens/splash_screen.dart';
import 'package:swapskill/features/chat/cubit/chat_cubit.dart';
import 'package:swapskill/features/chat/repository/chat_repository.dart';
import 'package:swapskill/features/chat/screens/chat_list_screen.dart';
import 'package:swapskill/features/chat/screens/chat_screen.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';

import 'features/chat/models/chat_room.dart';
import 'features/explore/screens/explore_screen.dart';
import 'features/home/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => LocaleProvider(),
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
          return MultiBlocProvider(
            providers: [
              BlocProvider<AuthCubit>(
                create: (context) => AuthCubit(
                  authService: FirebaseAuthService(),
                  userService: FirebaseUserService(),
                ),
              ),
              BlocProvider<ChatCubit>(
                create: (context) => ChatCubit(ChatRepository()),
              ),
              BlocProvider<ExploreCubit>(
                create: (context) => ExploreCubit(
                  userService: FirebaseUserService(),
                ),
              ),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'SwapSkill',
              theme: ThemeData(
                primaryColor: AppColors.primaryColor,
                scaffoldBackgroundColor: AppColors.lightGrey,
                fontFamily: localeProvider.locale.languageCode == 'ar' ? 'Tajawal' : null,
                appBarTheme: AppBarTheme(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  centerTitle: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(20),
                    ),
                  ),
                  titleTextStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
                // cardTheme: CardTheme(
                //   elevation: 2,
                //   shape: RoundedRectangleBorder(
                //     borderRadius: BorderRadius.circular(16),
                //   ),
                //   color: AppColors.white,
                //   margin: const EdgeInsets.all(8),
                // ),
                elevatedButtonTheme: ElevatedButtonThemeData(
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(AppColors.primaryColor),
                    foregroundColor: MaterialStateProperty.all<Color>(AppColors.white),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                    ),
                    textStyle: MaterialStateProperty.all<TextStyle>(
                      const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                inputDecorationTheme: InputDecorationTheme(
                  filled: true,
                  fillColor: AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primaryColor,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Colors.red,
                      width: 1,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                textTheme: const TextTheme(
                  displayLarge: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: AppColors.darkBlue,
                  ),
                  displayMedium: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: AppColors.darkBlue,
                  ),
                  bodyLarge: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkBlue,
                  ),
                  bodyMedium: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkBlue,
                  ),
                  bodySmall: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.darkBlue,
                  ),
                  labelSmall: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey,
                  ),
                ),
                colorScheme: const ColorScheme.light(
                  primary: AppColors.primaryColor,
                  secondary: AppColors.secondaryColor,
                  background: AppColors.lightGrey,
                  surface: AppColors.white,
                ),
              ),
              locale: localeProvider.locale,
              supportedLocales: const [
                Locale('en', ''), // English
                Locale('ar', ''), // Arabic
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
              home: const SplashScreen(),
              routes: {
                '/login': (context) => const LoginScreen(),
                '/home': (context) => const HomeScreen(),
                '/chat': (context) => const ChatListScreen(),
                '/chat-room': (context) {
                  final roomId = ModalRoute.of(context)!.settings.arguments as String;
                  // Create a temporary ChatRoom for navigation
                  // The actual ChatRoom will be loaded in the ChatScreen
                  final tempChatRoom = ChatRoom(
                    id: roomId,
                    participants: [], // Will be populated in ChatScreen
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );
                  return ChatScreen(chatRoom: tempChatRoom);
                },
                '/explore': (context) => const ExploreScreen(),
              },
            ),
          );
        },
      ),
    );
  }
}