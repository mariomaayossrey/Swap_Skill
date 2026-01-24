// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:awesome_dialog/awesome_dialog.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter/animation.dart';
// import '../../../../BottomNavigation.dart';
// import '../../../../core/constants/colors.dart';
// import '../../../../core/localization/app_localizations.dart';
// import '../../../../core/providers/theme_provider.dart';
// import '../cubit/AuthCubit.dart';
// import '../cubit/AuthState.dart';
// import '../views/widgets/EmailTextField.dart';
// import '../views/widgets/GoogleSignInButton.dart';
// import '../views/widgets/LoginWidgets/LoginButtonRow.dart';
// import '../views/widgets/LoginWidgets/LoginFormContainer.dart';
// import '../views/widgets/LoginWidgets/LoginHeader.dart';
// import '../views/widgets/LoginWidgets/RememberMeAndForgotPasswordRow.dart';
// import '../views/widgets/LoginWidgets/SignUpSection.dart';
// import '../views/widgets/OrDividerWidget.dart';
// import '../views/widgets/PasswordTextField.dart';
// import 'ForgotPasswordScreen.dart';
//
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen>
//     with SingleTickerProviderStateMixin, WidgetsBindingObserver {
//   // Controllers and Focus Nodes
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final GlobalKey<FormState> formKey = GlobalKey<FormState>();
//   final FocusNode emailFocusNode = FocusNode();
//   final FocusNode passwordFocusNode = FocusNode();
//   final ValueNotifier<bool> formValidNotifier = ValueNotifier<bool>(false);
//
//   // Animation Controllers
//   late AnimationController animationController;
//   late Animation<double> headerAnimation;
//   late Animation<double> formSlideAnimation;
//   late Animation<double> formOpacityAnimation;
//   late Animation<double> backgroundFadeAnimation;
//   late Animation<double> signUpButtonAnimation;
//   late Animation<double> logoGlowAnimation;
//
//   // State Variables
//   bool rememberMe = false;
//   bool obscurePassword = true;
//   bool keyboardVisible = false;
//   bool isPasswordFocused = false;
//   bool isEmailFocused = false;
//   bool isLoadingDialogShowing = false;
//   bool showForm = false;
//   bool hasSubmitted = false;
//   double logoSize = 120.0;
//   double keyboardPadding = 0.0;
//   double scrollOffset = 0.0;
//   double screenHeight = 0.0;
//   double screenWidth = 0.0;
//
//   final double maxLogoSize = 140.0;
//   final double minLogoSize = 100.0;
//
//   Color emailIconColor = Colors.grey;
//   Color passwordIconColor = Colors.grey;
//
//   final ScrollController scrollController = ScrollController();
//   AwesomeDialog? currentDialog;
//
//   bool isBiometricEnabled = false;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//
//     animationController = AnimationController(
//       duration: const Duration(milliseconds: 1500),
//       vsync: this,
//     );
//
//     _initializeAnimations();
//     _loadSavedEmail();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _startEntryAnimation();
//     });
//
//     emailFocusNode.addListener(_onEmailFocusChange);
//     passwordFocusNode.addListener(_onPasswordFocusChange);
//
//     emailController.addListener(_updateButtonState);
//     passwordController.addListener(_updateButtonState);
//   }
//
//   void _initializeAnimations() {
//     backgroundFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: animationController,
//         curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
//       ),
//     );
//
//     headerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: animationController,
//         curve: const Interval(0.1, 0.5, curve: Curves.elasticOut),
//       ),
//     );
//
//     logoGlowAnimation = TweenSequence<double>([
//       TweenSequenceItem(
//         tween: Tween<double>(begin: 0.0, end: 1.0),
//         weight: 1,
//       ),
//       TweenSequenceItem(
//         tween: Tween<double>(begin: 1.0, end: 0.7),
//         weight: 1,
//       ),
//     ]).animate(
//       CurvedAnimation(
//         parent: animationController,
//         curve: const Interval(0.3, 0.8, curve: Curves.easeInOut),
//       ),
//     );
//
//     formSlideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
//       CurvedAnimation(
//         parent: animationController,
//         curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
//       ),
//     );
//
//     formOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: animationController,
//         curve: const Interval(0.3, 0.9, curve: Curves.easeIn),
//       ),
//     );
//
//     signUpButtonAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: animationController,
//         curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
//       ),
//     );
//   }
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     screenHeight = 1.sh;
//     screenWidth = 1.sw;
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     animationController.dispose();
//     scrollController.dispose();
//     emailFocusNode.removeListener(_onEmailFocusChange);
//     passwordFocusNode.removeListener(_onPasswordFocusChange);
//     emailController.removeListener(_updateButtonState);
//     passwordController.removeListener(_updateButtonState);
//     formValidNotifier.dispose();
//     emailFocusNode.dispose();
//     passwordFocusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   void didChangeMetrics() {
//     super.didChangeMetrics();
//     final bottomInset = WidgetsBinding.instance.window.viewInsets.bottom;
//     final isKeyboardVisible = bottomInset > 100;
//
//     if (this.keyboardVisible != isKeyboardVisible) {
//       setState(() {
//         this.keyboardVisible = isKeyboardVisible;
//         logoSize = this.keyboardVisible ? minLogoSize : maxLogoSize;
//         keyboardPadding = this.keyboardVisible ? bottomInset : 0.0;
//       });
//     }
//   }
//
//   void _onEmailFocusChange() {
//     setState(() {
//       isEmailFocused = emailFocusNode.hasFocus;
//       emailIconColor = isEmailFocused ? AppColors.primaryColor : Colors.grey;
//     });
//   }
//
//   void _onPasswordFocusChange() {
//     setState(() {
//       isPasswordFocused = passwordFocusNode.hasFocus;
//       passwordIconColor = isPasswordFocused ? AppColors.primaryColor : Colors.grey;
//     });
//   }
//
//   void _updateButtonState() {
//     final bool isEmailValid = emailController.text.trim().isNotEmpty;
//     final bool isPasswordValid = passwordController.text.trim().isNotEmpty;
//     final bool isFormValid = isEmailValid && isPasswordValid;
//
//     if (formValidNotifier.value != isFormValid) {
//       formValidNotifier.value = isFormValid;
//     }
//   }
//
//   Future<void> _startEntryAnimation() async {
//     await Future.delayed(const Duration(milliseconds: 300));
//     if (mounted) {
//       setState(() {
//         showForm = true;
//       });
//       animationController.forward();
//     }
//   }
//
//   Future<void> _loadSavedEmail() async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedEmail = prefs.getString('saved_email');
//     if (savedEmail != null && savedEmail.isNotEmpty) {
//       if (mounted) {
//         setState(() {
//           emailController.text = savedEmail;
//           rememberMe = true;
//           _updateButtonState();
//         });
//       }
//     }
//   }
//
//   Future<void> _saveEmail() async {
//     final prefs = await SharedPreferences.getInstance();
//     if (rememberMe) {
//       await prefs.setString('saved_email', emailController.text.trim());
//     } else {
//       await prefs.remove('saved_email');
//     }
//   }
//
//   void _togglePasswordVisibility() {
//     setState(() {
//       obscurePassword = !obscurePassword;
//     });
//   }
//
//   void _toggleRememberMe() {
//     setState(() {
//       rememberMe = !rememberMe;
//     });
//   }
//
//   void _setHasSubmitted(bool value) {
//     setState(() {
//       hasSubmitted = value;
//     });
//   }
//
//   Widget _buildHeader(BuildContext context) {
//     return LoginHeader(
//       animationController: animationController,
//       headerAnimation: headerAnimation,
//       backgroundFadeAnimation: backgroundFadeAnimation,
//       logoGlowAnimation: logoGlowAnimation,
//       isKeyboardVisible: keyboardVisible,
//       logoSize: logoSize,
//       minLogoSize: minLogoSize,
//       maxLogoSize: maxLogoSize,
//     );
//   }
//
//   Widget _buildLoginForm(BuildContext context) {
//     return LoginFormContainer(
//       animationController: animationController,
//       formSlideAnimation: formSlideAnimation,
//       formOpacityAnimation: formOpacityAnimation,
//       screenHeight: screenHeight,
//       isKeyboardVisible: keyboardVisible,
//       child: _buildFormContent(context),
//     );
//   }
//
//   Widget _buildFormContent(BuildContext context) {
//     return Form(
//       key: formKey,
//       autovalidateMode: hasSubmitted
//           ? AutovalidateMode.onUserInteraction
//           : AutovalidateMode.disabled,
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           EmailTextField(
//             focusNode: emailFocusNode,
//             controller: emailController,
//             hasSubmitted: hasSubmitted,
//             onChanged: (value) {
//               if (hasSubmitted) {
//                 formKey.currentState?.validate();
//               }
//             },
//           ),
//
//           SizedBox(height: 10.h),
//
//           PasswordTextField(
//             focusNode: passwordFocusNode,
//             controller: passwordController,
//             hasSubmitted: hasSubmitted,
//             obscureText: obscurePassword,
//             onChanged: (value) {
//               if (hasSubmitted) {
//                 formKey.currentState?.validate();
//               }
//             },
//             onToggleVisibility: _togglePasswordVisibility,
//           ),
//
//           SizedBox(height: 30.h),
//
//           RememberMeAndForgotPasswordRow(
//             rememberMe: rememberMe,
//             onRememberMeChanged: (value) => _toggleRememberMe(),
//             onForgotPasswordPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => const ForgotPasswordScreen(),
//                 ),
//               );
//             },
//           ),
//
//           SizedBox(height: 25.h),
//
//           LoginButtonRow(
//             formKey: formKey,
//             emailController: emailController,
//             passwordController: passwordController,
//             formValidNotifier: formValidNotifier,
//             hasSubmitted: hasSubmitted,
//             onHasSubmittedChanged: _setHasSubmitted,
//           ),
//
//           SizedBox(height: 25.h),
//
//           OrDividerWidget(),
//
//           SizedBox(height: 10.h),
//
//           GoogleSignInButton(),
//
//           SizedBox(height: 25.h),
//
//           SignUpSection(
//             animationController: animationController,
//             signUpButtonAnimation: signUpButtonAnimation,
//           ),
//
//           SizedBox(height: keyboardVisible ? 20.h : 25.h),
//         ],
//       ),
//     );
//   }
//
//   Future<void> _dismissCurrentDialog() async {
//     if (currentDialog != null) {
//       try {
//         currentDialog?.dismiss();
//       } catch (_) {}
//       currentDialog = null;
//       await Future.delayed(const Duration(milliseconds: 50));
//     }
//   }
//
//   String _getUserFriendlyErrorMessage(BuildContext context, String error) {
//     final appLocalizations = AppLocalizations.of(context)!;
//     final errorLower = error.toLowerCase();
//
//     if (errorLower.contains('invalid-credential') ||
//         errorLower.contains('wrong-password') ||
//         errorLower.contains('user-not-found') ||
//         errorLower.contains('the password is invalid') ||
//         errorLower.contains('there is no user record')) {
//       return appLocalizations.translate('invalid_credentials') ??
//           'Invalid email or password';
//     } else if (errorLower.contains('network') ||
//         errorLower.contains('socket') ||
//         errorLower.contains('timeout') ||
//         errorLower.contains('connection') ||
//         errorLower.contains('network request failed')) {
//       return appLocalizations.translate('network_error') ??
//           'Network error. Please check your connection';
//     } else if (errorLower.contains('too-many-requests') ||
//         errorLower.contains('too many requests') ||
//         errorLower.contains('we have blocked all requests')) {
//       return appLocalizations.translate('too_many_attempts') ??
//           'Too many attempts. Please try again later';
//     } else if (errorLower.contains('email-already-in-use') ||
//         errorLower.contains('the email address is already in use')) {
//       return appLocalizations.translate('email_already_used') ??
//           'Email already in use';
//     } else if (errorLower.contains('weak-password') ||
//         errorLower.contains('password should be at least')) {
//       return appLocalizations.translate('weak_password') ??
//           'Password is too weak';
//     } else if (errorLower.contains('user-disabled') ||
//         errorLower.contains('the user account has been disabled')) {
//       return appLocalizations.translate('account_disabled') ??
//           'Account has been disabled';
//     } else if (errorLower.contains('verify your email') ||
//         errorLower.contains('email not verified') ||
//         errorLower.contains('requires verification') ||
//         errorLower.contains('email-not-verified')) {
//       return appLocalizations.translate('email_not_verified') ??
//           'Please verify your email first';
//     } else if (errorLower.contains('invalid-email') ||
//         errorLower.contains('the email address is badly formatted') ||
//         errorLower.contains('malformed email address')) {
//       return appLocalizations.translate('invalid_email_format') ??
//           'Invalid email format';
//     } else if (errorLower.contains('operation-not-allowed') ||
//         errorLower.contains('this operation is not allowed')) {
//       return appLocalizations.translate('login_error_generic') ?? 'Login failed';
//     } else if (errorLower.contains('requires-recent-login') ||
//         errorLower.contains('this operation is sensitive')) {
//       return appLocalizations.translate('login_error_generic') ?? 'Login failed';
//     } else if (errorLower.contains('provider-already-linked')) {
//       return appLocalizations.translate('email_already_used') ??
//           'Email already in use';
//     } else if (errorLower.contains('credential-already-in-use')) {
//       return appLocalizations.translate('email_already_used') ??
//           'Email already in use';
//     } else if (errorLower.contains('biometric')) {
//       return error;
//     } else {
//       return appLocalizations.translate('login_error_generic') ?? 'Login failed';
//     }
//   }
//
//   Future<void> _showEmailVerificationErrorDialog(
//       BuildContext context, String message) async {
//     await _dismissCurrentDialog();
//     final userFriendlyMessage = _getUserFriendlyErrorMessage(context, message);
//
//     currentDialog = AwesomeDialog(
//       context: context,
//       dialogType: DialogType.info,
//       animType: AnimType.scale,
//       title: AppLocalizations.of(context)!.translate('email_verification') ??
//           'Email Verification',
//       desc: userFriendlyMessage,
//       btnOkText: AppLocalizations.of(context)!.translate('ok') ?? 'OK',
//       btnOkOnPress: () {},
//       titleTextStyle: TextStyle(
//         fontSize: 16.sp,
//         fontWeight: FontWeight.bold,
//       ),
//       descTextStyle: TextStyle(fontSize: 14.sp),
//     )..show();
//   }
//
//   void _showErrorDialog(BuildContext context, String message) {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//     final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
//
//     currentDialog = AwesomeDialog(
//       context: context,
//       dialogType: DialogType.error,
//       animType: AnimType.scale,
//       title: AppLocalizations.of(context)!.translate('error') ?? 'Error',
//       desc: message,
//       btnOkText: AppLocalizations.of(context)!.translate('close') ?? 'Close',
//       btnOkColor: Colors.red,
//       titleTextStyle: TextStyle(
//         color: textColor,
//         fontWeight: FontWeight.bold,
//         fontSize: 18.sp,
//       ),
//       descTextStyle: TextStyle(
//         color: textColor.withOpacity(0.8),
//         fontSize: 14.sp,
//       ),
//     )..show();
//   }
//
//   void _showSuccessDialog(BuildContext context, String message) {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//     final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
//
//     currentDialog = AwesomeDialog(
//       context: context,
//       dialogType: DialogType.success,
//       animType: AnimType.scale,
//       title: AppLocalizations.of(context)!.translate('success') ?? 'Success',
//       desc: message,
//       titleTextStyle: TextStyle(
//         color: textColor,
//         fontWeight: FontWeight.bold,
//         fontSize: 18.sp,
//       ),
//       descTextStyle: TextStyle(
//         color: textColor.withOpacity(0.8),
//         fontSize: 14.sp,
//       ),
//     )..show();
//
//     Future.delayed(const Duration(seconds: 2), () {
//       currentDialog?.dismiss();
//
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(
//           builder: (_) => const BottomNavigation(initialIndex: 0),
//         ),
//             (route) => false,
//       );
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<AuthCubit, AuthState>(
//       listener: (context, state) async {
//         if (state is AuthLoading) {
//           if (!isLoadingDialogShowing) {
//             isLoadingDialogShowing = true;
//             await _dismissCurrentDialog();
//           }
//         } else if (state is AuthError) {
//           isLoadingDialogShowing = false;
//           await _dismissCurrentDialog();
//
//           final userFriendlyMessage =
//           _getUserFriendlyErrorMessage(context, state.message);
//
//           if (state.message.toLowerCase().contains('verify your email') ||
//               state.message.toLowerCase().contains('email-not-verified')) {
//             await _showEmailVerificationErrorDialog(context, state.message);
//           } else {
//             _showErrorDialog(context, userFriendlyMessage);
//           }
//         } else if (state is AuthAuthenticated) {
//           isLoadingDialogShowing = false;
//           await _dismissCurrentDialog();
//
//           await _saveEmail();
//           _showSuccessDialog(
//             context,
//             AppLocalizations.of(context)!.translate('login_success') ??
//                 'Login successful!',
//           );
//         } else if (state is AuthUnauthenticated) {
//           isLoadingDialogShowing = false;
//           await _dismissCurrentDialog();
//         }
//       },
//       child: PopScope(
//         canPop: false,
//         child: Scaffold(
//           resizeToAvoidBottomInset: true,
//           body: Consumer<AppThemeProvider>(
//             builder: (context, themeProvider, child) {
//               return Container(
//                 width: double.infinity,
//                 height: double.infinity,
//                 decoration: BoxDecoration(
//                   gradient: themeProvider.isDarkMode
//                       ? LinearGradient(
//                     colors: [
//                       Color(0xFF0A0F1C),
//                       Color(0xFF1A1F2C),
//                       Color(0xFF2A2F3C),
//                     ],
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     stops: [0.0, 0.6, 1.0],
//                   )
//                       : LinearGradient(
//                     colors: [
//                       AppColors.primaryColor,
//                       Color(0xFF4A8FB9),
//                       AppColors.secondaryColor,
//                     ],
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     stops: [0.0, 0.7, 1.0],
//                   ),
//                 ),
//                 child: SafeArea(
//                   bottom: false,
//                   child: KeyboardListener(
//                     focusNode: FocusNode(),
//                     onKeyEvent: (KeyEvent event) {
//                       if (event is KeyDownEvent) {
//                         if (event.logicalKey == LogicalKeyboardKey.enter ||
//                             event.logicalKey == LogicalKeyboardKey.numpadEnter) {
//                           if (emailFocusNode.hasFocus) {
//                             passwordFocusNode.requestFocus();
//                           } else if (passwordFocusNode.hasFocus) {
//                             passwordFocusNode.unfocus();
//                             _setHasSubmitted(true);
//
//                             final bool isFormValid = formValidNotifier.value;
//                             if (isFormValid) {
//                               HapticFeedback.lightImpact();
//                               context.read<AuthCubit>().signIn(
//                                 emailController.text.trim(),
//                                 passwordController.text.trim(),
//                               );
//                             }
//                           }
//                         }
//                       }
//                     },
//                     child: LayoutBuilder(
//                       builder: (context, constraints) {
//                         return SingleChildScrollView(
//                           controller: scrollController,
//                           physics: keyboardVisible
//                               ? const ClampingScrollPhysics()
//                               : const NeverScrollableScrollPhysics(),
//                           child: ConstrainedBox(
//                             constraints: BoxConstraints(
//                               minHeight: constraints.maxHeight,
//                             ),
//                             child: IntrinsicHeight(
//                               child: Column(
//                                 children: [
//                                   SizedBox(height: 20.h),
//                                   _buildHeader(context),
//
//                                   if (!keyboardVisible)
//                                     Expanded(
//                                       child: SizedBox(),
//                                     ),
//
//                                   _buildLoginForm(context),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }