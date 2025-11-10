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
import 'package:swapskill/features/explore/repository/friend_request_repository.dart';
import 'core/providers/theme_provider.dart';
import 'features/chat/models/chat_room.dart';
import 'features/explore/screens/explore_screen.dart';
import 'features/explore/screens/friendrequestsscreen.dart';
import 'features/home/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // تعريف الـ repositories والخدمات قبل استخدامهم
    final FirebaseUserService userService = FirebaseUserService();
    final FriendRequestRepository friendRequestRepository = FriendRequestRepository();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => LocaleProvider()),
        ChangeNotifierProvider(create: (context) => AppThemeProvider()), // Updated
      ],
      child: Consumer2<LocaleProvider, AppThemeProvider>( // Updated
        builder: (context, localeProvider, appThemeProvider, child) {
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
              themeMode: appThemeProvider.themeMode, // Fixed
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
                  final tempChatRoom = ChatRoom(
                    id: roomId,
                    participants: [],
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );
                  return ChatScreen(chatRoom: tempChatRoom);
                },
                '/explore': (context) => const ExploreScreen(),
                '/friend-requests': (context) => const FriendRequestsScreen(),
              },
            ),
          );
        },
      ),
    );
  }
}