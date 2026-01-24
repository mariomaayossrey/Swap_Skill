import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/core/utils/notifications.dart';
import 'package:swapskill/core/services/firebase_auth_service.dart';
import 'package:swapskill/core/services/firebase_user_service.dart';
import 'package:swapskill/features/explore/cubit/explore_cubit.dart';
import 'package:swapskill/features/explore/repository/friend_request_repository.dart';
import 'core/providers/theme_provider.dart';
import 'core/services/biometric_service.dart';
import 'core/storage/biometric_storage.dart';
import 'core/utils/NoInternetScreen.dart';
import 'core/services/local_notification_services.dart';
import 'core/utils/screen_util_helper.dart';
import 'features/auth/presentation/cubit/AuthCubit.dart';
import 'features/auth/presentation/screens/SplashScreen.dart';
import 'features/chat/data/repositories/ChatRepositoryImp.dart';
import 'features/chat/domain/UseCases/DeleteChatForMe.dart';
import 'features/chat/domain/UseCases/GetChatRoom.dart';
import 'features/chat/domain/UseCases/GetConnectedPeople.dart';
import 'features/chat/domain/UseCases/GetMessages.dart';
import 'features/chat/domain/UseCases/GetOrCreateChatRoom.dart';
import 'features/chat/domain/UseCases/SendMessage.dart';
import 'features/chat/presentation/cubit/chat_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

// أضف هذه الـ imports للـ Auth UseCases
import 'features/auth/data/repositories/AuthRepositoryImpl.dart';
import 'features/auth/domain/repositories/AuthRepositoryInterface.dart';
import 'features/auth/domain/use_cases/LoginUseCase.dart';
import 'features/auth/domain/use_cases/RegisterUseCase.dart';
import 'features/auth/domain/use_cases/CheckAuthStatusUseCase.dart';
import 'features/auth/domain/use_cases/LogoutUseCase.dart';
import 'features/auth/domain/use_cases/DeleteAccountUseCase.dart';

Future<void> syncBiometricStatus() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final biometricStorage = BiometricStorage();

    final prefStatus = prefs.getBool('biometric_enabled_pref') ?? false;
    final storageStatus = await biometricStorage.isEnabled();

    if (prefStatus != storageStatus) {
      await prefs.setBool('biometric_enabled_pref', storageStatus);
    }
  } catch (e) {
    print('Failed to sync biometric status: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await syncBiometricStatus();
  await Firebase.initializeApp();
  final bool isConnected = await Helpers.isConnectedToInternet();
  Permission.notification.request();
  await LocalNotificationService().init();
  FirebaseMessaging.onMessage.listen((message) {
    LocalNotificationService().showBasicNotification(
      id: 1,
      title: message.notification?.title ?? "Notification",
      body: message.notification?.body ?? "",
    );
  });
  try {
    String? token = await FirebaseMessaging.instance.getToken();
    print("FCM Token: $token");
    if (token != null) {
      FCMServices().sendTokenNotification(
          token: token, title: 'Test Notification', body: 'Test Notification');
    }
  } catch (e) {
    print("Error fetching FCM token: $e");
  }

  runApp(MyApp(isConnected: isConnected));
}

class MyApp extends StatefulWidget {
  final bool isConnected;
  const MyApp({super.key,required this.isConnected,});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {

    final FirebaseUserService userService = FirebaseUserService();
    final FriendRequestRepository friendRequestRepository = FriendRequestRepository();

    // أنشئ الـ dependencies للـ Auth
    final FirebaseAuthService firebaseAuthService = FirebaseAuthService();
    final AuthRepositoryInterface authRepository = AuthRepositoryImpl(
      authService: firebaseAuthService,
      userService: userService,
    );

    final LoginUseCase loginUseCase = LoginUseCase(authRepository);
    final RegisterUseCase registerUseCase = RegisterUseCase(authRepository);
    final CheckAuthStatusUseCase checkAuthStatusUseCase = CheckAuthStatusUseCase(authRepository);
    final LogoutUseCase logoutUseCase = LogoutUseCase(authRepository);
    final DeleteAccountUseCase deleteAccountUseCase = DeleteAccountUseCase(authRepository);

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
                      authService: firebaseAuthService,
                      userService: userService,
                      biometricService: BiometricService(),
                      biometricStorage: BiometricStorage(),
                      loginUseCase: loginUseCase, // أضف هذا
                      registerUseCase: registerUseCase, // أضف هذا
                      checkAuthStatusUseCase: checkAuthStatusUseCase, // أضف هذا
                      logoutUseCase: logoutUseCase, // أضف هذا
                      deleteAccountUseCase: deleteAccountUseCase, // أضف هذا
                    ),
                  ),
                  BlocProvider<ChatCubit>(
                    create: (context) {
                      final repository = ChatRepository();
                      final getChatRoomsUseCase = GetChatRoomsUseCase(repository);
                      final getMessagesUseCase = GetMessagesUseCase(repository);
                      final sendMessageUseCase = SendMessageUseCase(repository);
                      final getOrCreateChatRoomUseCase = GetOrCreateChatRoomUseCase(repository);
                      final getConnectedPeopleUseCase = GetConnectedPeopleUseCase(repository);
                      final deleteChatForMeUseCase = DeleteChatForMeUseCase(repository);

                      return ChatCubit(
                        getChatRoomsUseCase: getChatRoomsUseCase,
                        getMessagesUseCase: getMessagesUseCase,
                        sendMessageUseCase: sendMessageUseCase,
                        getOrCreateChatRoomUseCase: getOrCreateChatRoomUseCase,
                        getConnectedPeopleUseCase: getConnectedPeopleUseCase,
                        deleteChatForMeUseCase: deleteChatForMeUseCase,
                        repository: repository,
                      );
                    },
                  ),
                  BlocProvider<ExploreCubit>(
                    create: (context) => ExploreCubit(
                      userService: userService,
                      friendRequestRepository: friendRequestRepository,
                    ),
                  ),
                ],
                child: Builder(
                  builder: (context) {
                    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);

                    return MaterialApp(
                      debugShowCheckedModeBanner: false,
                      title: 'SwapSkill',
                      theme: AppTheme.lightTheme.copyWith(
                        textTheme: AppTheme.lightTheme.textTheme.apply(),
                      ),
                      darkTheme: AppTheme.darkTheme.copyWith(
                        textTheme: AppTheme.darkTheme.textTheme.apply(),
                      ),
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
                      home: widget.isConnected
                          ? SplashScreen()
                          : const NoInternetScreen(),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}