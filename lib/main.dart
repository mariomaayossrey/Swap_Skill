import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import 'core/constants/colors.dart';
import 'core/localization/app_localizations.dart';
import 'core/providers/locale_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/services/firebase_auth_service.dart';
import 'core/services/firebase_user_service.dart';
import 'core/services/local_notification_services.dart';
import 'core/storage/biometric_storage.dart';
import 'core/services/biometric_service.dart';

import 'features/auth/presentation/cubit/AuthCubit.dart';
import 'features/auth/presentation/views/SplashScreen.dart';
import 'features/explore/cubit/explore_cubit.dart';
import 'features/explore/repository/friend_request_repository.dart';

import 'features/chat/data/repositories/ChatRepositoryImp.dart';
import 'features/chat/domain/UseCases/DeleteChatForMe.dart';
import 'features/chat/domain/UseCases/GetChatRoom.dart';
import 'features/chat/domain/UseCases/GetConnectedPeople.dart';
import 'features/chat/domain/UseCases/GetMessages.dart';
import 'features/chat/domain/UseCases/GetOrCreateChatRoom.dart';
import 'features/chat/domain/UseCases/SendMessage.dart';
import 'features/chat/presentation/cubit/chat_cubit.dart';


Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  await LocalNotificationService().init();
  LocalNotificationService().showBasicNotification(
    id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    title: message.notification?.title ?? 'New Message',
    body: message.notification?.body ?? 'You have a new message',
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(
    _firebaseMessagingBackgroundHandler,
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  void initState() {
    super.initState();
    _setupFirebaseListeners();
  }

  void _setupFirebaseListeners() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null) {
        FirebaseMessaging.instance.getToken().then((token) {
          if (token != null) {
            _saveFCMToken(token);
          }
        });
      }
    });

    FirebaseMessaging.instance.onTokenRefresh.listen(_saveFCMToken);
  }

  Future<void> _saveFCMToken(String token) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      await FirebaseFirestore.instance
          .collection('user_devices')
          .doc(userId)
          .set({
        'deviceToken': token,
        'updatedAt': FieldValue.serverTimestamp(),
        'userId': userId,
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final FirebaseUserService userService = FirebaseUserService();
    final FriendRequestRepository friendRequestRepository =
    FriendRequestRepository();

    final FirebaseAuthService firebaseAuthService = FirebaseAuthService();
    final BiometricService biometricService = BiometricService();
    final BiometricStorage biometricStorage = BiometricStorage();

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LocaleProvider()),
            ChangeNotifierProvider(create: (_) => AppThemeProvider()),
          ],
          child: Consumer2<LocaleProvider, AppThemeProvider>(
            builder: (context, localeProvider, themeProvider, _) {
              return MultiBlocProvider(
                providers: [
                  BlocProvider<AuthCubit>(
                    create: (_) => AuthCubit(
                      authService: firebaseAuthService,
                      userService: userService,
                      biometricService: biometricService,
                      biometricStorage: biometricStorage,
                    ),
                  ),
                  BlocProvider<ChatCubit>(
                    create: (_) {
                      final repository = ChatRepository();
                      return ChatCubit(
                        getChatRoomsUseCase:
                        GetChatRoomsUseCase(repository),
                        getMessagesUseCase:
                        GetMessagesUseCase(repository),
                        sendMessageUseCase:
                        SendMessageUseCase(repository),
                        getOrCreateChatRoomUseCase:
                        GetOrCreateChatRoomUseCase(repository),
                        getConnectedPeopleUseCase:
                        GetConnectedPeopleUseCase(repository),
                        deleteChatForMeUseCase:
                        DeleteChatForMeUseCase(repository),
                        repository: repository,
                      );
                    },
                  ),
                  BlocProvider<ExploreCubit>(
                    create: (_) => ExploreCubit(
                      userService: userService,
                      friendRequestRepository:
                      friendRequestRepository,
                    ),
                  ),
                ],
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  title: 'SwapSkill',
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: themeProvider.themeMode,
                  locale: localeProvider.locale,
                  supportedLocales: const [
                    Locale('en'),
                    Locale('ar'),
                  ],
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  home: const SplashScreen(),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
