import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
import 'features/auth/presentation/views/SplashScreen.dart';
import 'features/chat/data/repositories/ChatRepositoryImp.dart';
import 'features/chat/domain/UseCases/DeleteChatForMe.dart';
import 'features/chat/domain/UseCases/GetChatRoom.dart';
import 'features/chat/domain/UseCases/GetConnectedPeople.dart';
import 'features/chat/domain/UseCases/GetMessages.dart';
import 'features/chat/domain/UseCases/GetOrCreateChatRoom.dart';
import 'features/chat/domain/UseCases/SendMessage.dart';
import 'features/chat/presentation/cubit/chat_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

// Function to save FCM token to Firestore
Future<void> saveFCMTokenToFirestore(String token) async {
  try {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      print('⚠️ No user logged in, skipping token save');
      return;
    }

    // Save to user_devices collection (primary location)
    await FirebaseFirestore.instance
        .collection('user_devices')
        .doc(userId)
        .set({
      'deviceToken': token,
      'updatedAt': FieldValue.serverTimestamp(),
      'userId': userId,
    }, SetOptions(merge: true));

    print('✅ FCM token saved to user_devices collection');

    // Also save to users collection for backward compatibility
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .update({
      'deviceToken': token,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    print('✅ FCM token also saved to users collection');
  } catch (e) {
    print('❌ Error saving FCM token: $e');
  }
}

// Function to handle background messages
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");

  // Show local notification
  await LocalNotificationService().init();
  LocalNotificationService().showBasicNotification(
    id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    title: message.notification?.title ?? "New Message",
    body: message.notification?.body ?? "You have a new message",
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Sync biometric settings
  await syncBiometricStatus();

  // Check internet connection
  final bool isConnected = await Helpers.isConnectedToInternet();

  // Request notification permissions
  await Permission.notification.request();

  // Initialize local notifications
  await LocalNotificationService().init();

  // Handle foreground messages
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('📱 Foreground message received: ${message.messageId}');
    print('📱 Message data: ${message.data}');

    LocalNotificationService().showBasicNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: message.notification?.title ?? "Notification",
      body: message.notification?.body ?? "",
    );
  });

  // Handle notification tap when app is in background/terminated
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('📱 Notification tapped: ${message.messageId}');
    print('📱 Message data on tap: ${message.data}');
    // Handle navigation when notification is tapped
    // You might want to use a router or navigation service here
  });

  // Get and save FCM token
  try {
    // Request permissions for iOS
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    // Get FCM token
    String? token = await FirebaseMessaging.instance.getToken();
    print("📱 FCM Token: $token");

    if (token != null) {
      // Save token to Firestore
      await saveFCMTokenToFirestore(token);

      // Send test notification (optional) - using available parameters only
      try {
        await FCMServices().sendTokenNotification(
          token: token,
          title: 'SwapSkill Connected',
          body: 'Your device is ready to receive notifications',
        );
        print('✅ Test notification sent');
      } catch (e) {
        print('⚠️ Test notification failed: $e');
      }
    }
  } catch (e) {
    print("❌ Error fetching FCM token: $e");
  }

  // Listen for token refresh
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    print('🔄 FCM token refreshed: $newToken');
    await saveFCMTokenToFirestore(newToken);
  });

  // Set foreground presentation options for iOS
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  // Get initial notification if app was launched from terminated state
  RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMessage != null) {
    print('📱 App launched from notification: ${initialMessage.messageId}');
    // Handle initial message navigation
  }

  runApp(MyApp(isConnected: isConnected));
}

class MyApp extends StatefulWidget {
  final bool isConnected;
  const MyApp({super.key, required this.isConnected});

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
    // Listen for auth state changes to update FCM token
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null) {
        // When user logs in, ensure token is saved
        FirebaseMessaging.instance.getToken().then((token) {
          if (token != null) {
            saveFCMTokenToFirestore(token);
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final FirebaseUserService userService = FirebaseUserService();
    final FriendRequestRepository friendRequestRepository = FriendRequestRepository();

    // Create services needed for AuthCubit
    final FirebaseAuthService firebaseAuthService = FirebaseAuthService();
    final BiometricService biometricService = BiometricService();
    final BiometricStorage biometricStorage = BiometricStorage();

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
                      biometricService: biometricService,
                      biometricStorage: biometricStorage,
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