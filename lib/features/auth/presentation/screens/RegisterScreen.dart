// // lib/features/auth/presentation/screens/RegisterScreen.dart
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:awesome_dialog/awesome_dialog.dart';
// import 'package:provider/provider.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../../../core/constants/colors.dart';
// import '../../../../core/localization/app_localizations.dart';
// import '../../../../core/providers/theme_provider.dart';
// import '../cubit/AuthCubit.dart';
// import '../cubit/AuthState.dart';
// import '../views/widgets/EmailTextField.dart';
// import '../views/widgets/GoogleSignInButton.dart';
// import '../views/widgets/OrDividerWidget.dart';
// import '../views/widgets/PasswordTextField.dart';
// import '../views/widgets/RegisterWidgets/ConfirmPasswordTextField.dart';
// import '../views/widgets/RegisterWidgets/LoginSection.dart';
// import '../views/widgets/RegisterWidgets/NameTextField.dart';
// import '../views/widgets/RegisterWidgets/RegisterButtonRow.dart';
// import '../views/widgets/RegisterWidgets/RegisterFormContainer.dart';
// import '../views/widgets/RegisterWidgets/RegisterHeader.dart';
// import '../views/widgets/RegisterWidgets/RegisterScreenScaffold.dart';
// import 'LoginScreen.dart';
//
// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({super.key});
//
//   @override
//   State<RegisterScreen> createState() => _RegisterScreenState();
// }
//
// class _RegisterScreenState extends State<RegisterScreen>
//     with SingleTickerProviderStateMixin, WidgetsBindingObserver {
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _confirmPasswordController = TextEditingController();
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   AwesomeDialog? _currentDialog;
//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;
//   final FocusNode _nameFocusNode = FocusNode();
//   final FocusNode _emailFocusNode = FocusNode();
//   final FocusNode _passwordFocusNode = FocusNode();
//   final FocusNode _confirmPasswordFocusNode = FocusNode();
//   bool _isLoadingDialogShowing = false;
//   late AnimationController _animationController;
//   late Animation<double> _headerAnimation;
//   late Animation<double> _formSlideAnimation;
//   late Animation<double> _formOpacityAnimation;
//   late Animation<double> _backgroundFadeAnimation;
//   late Animation<double> _signUpButtonAnimation;
//   bool _keyboardVisible = false;
//   final ValueNotifier<bool> _formValidNotifier = ValueNotifier<bool>(false);
//   bool _hasSubmitted = false;
//   final ScrollController _scrollController = ScrollController();
//   double _keyboardPadding = 0.0;
//   bool _isScrollingToField = false;
//   late double _screenHeight;
//   late double _screenWidth;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 1500),
//       vsync: this,
//     );
//
//     _initializeAnimations();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _startEntryAnimation();
//     });
//
//     _nameFocusNode.addListener(() => _onFocusChange(_nameFocusNode));
//     _emailFocusNode.addListener(() => _onFocusChange(_emailFocusNode));
//     _passwordFocusNode.addListener(() => _onFocusChange(_passwordFocusNode));
//     _confirmPasswordFocusNode.addListener(() => _onFocusChange(_confirmPasswordFocusNode));
//
//     _nameController.addListener(_updateButtonState);
//     _emailController.addListener(_updateButtonState);
//     _passwordController.addListener(_updateButtonState);
//     _confirmPasswordController.addListener(_updateButtonState);
//   }
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     _screenHeight = 1.sh;
//     _screenWidth = 1.sw;
//   }
//
//   void _initializeAnimations() {
//     _backgroundFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
//       ),
//     );
//
//     _headerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.1, 0.5, curve: Curves.elasticOut),
//       ),
//     );
//
//     _formSlideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
//       ),
//     );
//
//     _formOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.3, 0.9, curve: Curves.easeIn),
//       ),
//     );
//
//     _signUpButtonAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _animationController.dispose();
//     _scrollController.dispose();
//     _nameFocusNode.removeListener(() => _onFocusChange(_nameFocusNode));
//     _emailFocusNode.removeListener(() => _onFocusChange(_emailFocusNode));
//     _passwordFocusNode.removeListener(() => _onFocusChange(_passwordFocusNode));
//     _confirmPasswordFocusNode.removeListener(() => _onFocusChange(_confirmPasswordFocusNode));
//     _nameController.removeListener(_updateButtonState);
//     _emailController.removeListener(_updateButtonState);
//     _passwordController.removeListener(_updateButtonState);
//     _confirmPasswordController.removeListener(_updateButtonState);
//     _formValidNotifier.dispose();
//     _nameFocusNode.dispose();
//     _emailFocusNode.dispose();
//     _passwordFocusNode.dispose();
//     _confirmPasswordFocusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   void didChangeMetrics() {
//     super.didChangeMetrics();
//     final bottomInset = WidgetsBinding.instance.window.viewInsets.bottom;
//     final keyboardVisible = bottomInset > 100;
//
//     if (_keyboardVisible != keyboardVisible) {
//       setState(() {
//         _keyboardVisible = keyboardVisible;
//         _keyboardPadding = _keyboardVisible ? bottomInset : 0.0;
//       });
//     }
//   }
//
//   void _onFocusChange(FocusNode focusNode) {
//     if (focusNode.hasFocus) {
//       _scrollToField(focusNode);
//     }
//   }
//
//   void _scrollToField(FocusNode focusNode) {
//     if (_isScrollingToField) return;
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted || !focusNode.hasFocus) return;
//
//       double requiredScroll = 0;
//
//       if (focusNode == _nameFocusNode) {
//         requiredScroll = _screenHeight * 0.15;
//       } else if (focusNode == _emailFocusNode) {
//         requiredScroll = _screenHeight * 0.18;
//       } else if (focusNode == _passwordFocusNode) {
//         requiredScroll = _screenHeight * 0.22;
//       } else if (focusNode == _confirmPasswordFocusNode) {
//         requiredScroll = _screenHeight * 0.25;
//       }
//
//       if (requiredScroll > 0 && requiredScroll > _scrollController.offset) {
//         _isScrollingToField = true;
//         _scrollController.animateTo(
//           requiredScroll,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeInOut,
//         ).then((_) {
//           _isScrollingToField = false;
//         });
//       }
//     });
//   }
//
//   void _updateButtonState() {
//     final bool isNameValid = _nameController.text.trim().isNotEmpty;
//     final bool isEmailValid = _emailController.text.trim().isNotEmpty;
//     final bool isPasswordValid = _passwordController.text.trim().isNotEmpty;
//     final bool isConfirmPasswordValid = _confirmPasswordController.text.trim().isNotEmpty;
//     final bool isFormValid = isNameValid && isEmailValid && isPasswordValid && isConfirmPasswordValid;
//
//     if (_formValidNotifier.value != isFormValid) {
//       _formValidNotifier.value = isFormValid;
//     }
//   }
//
//   Future<void> _startEntryAnimation() async {
//     await Future.delayed(const Duration(milliseconds: 300));
//     if (mounted) {
//       _animationController.forward();
//     }
//   }
//
//   String? _nameValidator(String? value) {
//     if (!_hasSubmitted) return null;
//     if (value == null || value.isEmpty) {
//       return AppLocalizations.of(context)!.translate('name_required');
//     }
//     if (value.length < 2) {
//       return AppLocalizations.of(context)!.translate('name_length');
//     }
//     return null;
//   }
//
//   String? _emailValidator(String? value) {
//     if (!_hasSubmitted) return null;
//     if (value == null || value.isEmpty) {
//       return AppLocalizations.of(context)!.translate('email_required');
//     }
//     if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
//       return AppLocalizations.of(context)!.translate('invalid_email_format');
//     }
//     return null;
//   }
//
//   String? _passwordValidator(String? value) {
//     if (!_hasSubmitted) return null;
//     if (value == null || value.isEmpty) {
//       return AppLocalizations.of(context)!.translate('password_required');
//     }
//     if (value.length < 6) {
//       return AppLocalizations.of(context)!.translate('password_min_length');
//     }
//     return null;
//   }
//
//   String? _confirmPasswordValidator(String? value) {
//     if (!_hasSubmitted) return null;
//     if (value == null || value.isEmpty) {
//       return AppLocalizations.of(context)!.translate('confirm_password_required');
//     }
//     if (value != _passwordController.text) {
//       return AppLocalizations.of(context)!.translate('passwords_not_match');
//     }
//     return null;
//   }
//
//   Widget _buildHeader(BuildContext context) {
//     return RegisterHeader(
//       animationController: _animationController,
//       headerAnimation: _headerAnimation,
//       backgroundFadeAnimation: _backgroundFadeAnimation,
//     );
//   }
//
//   Widget _buildRegisterForm(BuildContext context) {
//     return RegisterFormContainer(
//       animationController: _animationController,
//       formSlideAnimation: _formSlideAnimation,
//       formOpacityAnimation: _formOpacityAnimation,
//       screenHeight: _screenHeight,
//       isKeyboardVisible: _keyboardVisible,
//       child: _buildFormContent(context),
//     );
//   }
//
//   Widget _buildFormContent(BuildContext context) {
//     return Form(
//         key: _formKey,
//         autovalidateMode: _hasSubmitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//           NameTextField(
//           focusNode: _nameFocusNode,
//           controller: _nameController,
//           hasSubmitted: _hasSubmitted,
//           validator: _nameValidator,
//           onChanged: (value) {
//             if (_hasSubmitted) {
//               _formKey.currentState?.validate();
//             }
//           },
//         ),
//
//         SizedBox(height: 10.h),
//
//         EmailTextField(
//             focusNode: _emailFocusNode,
//             controller: _emailController,
//             hasSubmitted: _hasSubmitted,
//           onChanged: (value) {
//             if (_hasSubmitted) {
//               _formKey.currentState?.validate();
//             }
//           },
//         ),
//
//             SizedBox(height: 10.h),
//
//             PasswordTextField(
//               focusNode: _passwordFocusNode,
//               controller: _passwordController,
//               hasSubmitted: _hasSubmitted,
//               obscureText: _obscurePassword,
//               onChanged: (value) {
//                 if (_hasSubmitted) {
//                   _formKey.currentState?.validate();
//                 }
//               },
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscurePassword = !_obscurePassword;
//                 });
//               },
//             ),
//
//             SizedBox(height: 10.h),
//
//             ConfirmPasswordTextField(
//               focusNode: _confirmPasswordFocusNode,
//               controller: _confirmPasswordController,
//               passwordController: _passwordController,
//               hasSubmitted: _hasSubmitted,
//               obscureText: _obscureConfirmPassword,
//               validator: _confirmPasswordValidator,
//               onChanged: (value) {
//                 if (_hasSubmitted) {
//                   _formKey.currentState?.validate();
//                 }
//               },
//               onToggleVisibility: () {
//                 setState(() {
//                   _obscureConfirmPassword = !_obscureConfirmPassword;
//                 });
//               },
//             ),
//
//             SizedBox(height: 30.h),
//
//             RegisterButtonRow(
//               formKey: _formKey,
//               nameController: _nameController,
//               emailController: _emailController,
//               passwordController: _passwordController,
//               formValidNotifier: _formValidNotifier,
//               hasSubmitted: _hasSubmitted,
//               onHasSubmittedChanged: (value) {
//                 setState(() {
//                   _hasSubmitted = value;
//                 });
//               },
//             ),
//
//             SizedBox(height: 25.h),
//
//             OrDividerWidget(),
//
//             SizedBox(height: 10.h),
//
//             GoogleSignInButton(),
//
//             SizedBox(height: 25.h),
//
//             LoginSection(
//               animationController: _animationController,
//               signUpButtonAnimation: _signUpButtonAnimation,
//             ),
//
//             SizedBox(height: _keyboardVisible ? 20.h : 25.h),
//           ],
//         ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<AuthCubit, AuthState>(
//       listener: (context, state) {
//         _handleAuthState(context, state);
//       },
//       child: RegisterScreenScaffold(
//         animationController: _animationController,
//         scrollController: _scrollController,
//         keyboardVisible: _keyboardVisible,
//         nameFocusNode: _nameFocusNode,
//         emailFocusNode: _emailFocusNode,
//         passwordFocusNode: _passwordFocusNode,
//         confirmPasswordFocusNode: _confirmPasswordFocusNode,
//         formValidNotifier: _formValidNotifier,
//         hasSubmitted: _hasSubmitted,
//         header: _buildHeader(context),
//         registerForm: _buildRegisterForm(context),
//       ),
//     );
//   }
//
//   void _handleAuthState(BuildContext context, AuthState state) async {
//     if (state is AuthLoading) {
//       if (!_isLoadingDialogShowing) {
//         _isLoadingDialogShowing = true;
//         await _dismissCurrentDialog();
//       }
//     } else if (state is AuthEmailVerificationSent) {
//       _isLoadingDialogShowing = false;
//       await _dismissCurrentDialog();
//       await _showVerificationDialog(context, state.email);
//     } else if (state is AuthError) {
//       _isLoadingDialogShowing = false;
//       await _dismissCurrentDialog();
//
//       final userFriendlyMessage =
//       _getUserFriendlyErrorMessage(context, state.message);
//
//       if (state.message.toLowerCase().contains('email-already-in-use') ||
//           state.message.toLowerCase().contains('the email address is already in use')) {
//         await _showEmailAlreadyUsedDialog(context, userFriendlyMessage);
//       } else {
//         _showErrorDialog(context, userFriendlyMessage);
//       }
//     } else if (state is AuthAuthenticated) {
//       _isLoadingDialogShowing = false;
//       await _dismissCurrentDialog();
//     } else if (state is AuthUnauthenticated) {
//       _isLoadingDialogShowing = false;
//       await _dismissCurrentDialog();
//     }
//   }
//
//   Future<void> _dismissCurrentDialog() async {
//     if (_currentDialog != null) {
//       try {
//         _currentDialog?.dismiss();
//       } catch (_) {}
//       _currentDialog = null;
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
//       return appLocalizations.translate('invalid_credentials') ?? 'Invalid email or password';
//     } else if (errorLower.contains('network') ||
//         errorLower.contains('socket') ||
//         errorLower.contains('timeout') ||
//         errorLower.contains('connection') ||
//         errorLower.contains('network request failed')) {
//       return appLocalizations.translate('network_error') ?? 'Network error. Please check your connection';
//     } else if (errorLower.contains('too-many-requests') ||
//         errorLower.contains('too many requests') ||
//         errorLower.contains('we have blocked all requests')) {
//       return appLocalizations.translate('too_many_attempts') ?? 'Too many attempts. Please try again later';
//     } else if (errorLower.contains('email-already-in-use') ||
//         errorLower.contains('the email address is already in use')) {
//       return appLocalizations.translate('email_already_used') ?? 'Email already in use';
//     } else if (errorLower.contains('weak-password') ||
//         errorLower.contains('password should be at least')) {
//       return appLocalizations.translate('weak_password') ?? 'Password is too weak';
//     } else if (errorLower.contains('user-disabled') ||
//         errorLower.contains('the user account has been disabled')) {
//       return appLocalizations.translate('account_disabled') ?? 'Account has been disabled';
//     } else if (errorLower.contains('verify your email') ||
//         errorLower.contains('email not verified') ||
//         errorLower.contains('requires verification') ||
//         errorLower.contains('email-not-verified')) {
//       return appLocalizations.translate('email_not_verified') ?? 'Please verify your email first';
//     } else if (errorLower.contains('invalid-email') ||
//         errorLower.contains('the email address is badly formatted') ||
//         errorLower.contains('malformed email address')) {
//       return appLocalizations.translate('invalid_email_format') ?? 'Invalid email format';
//     } else if (errorLower.contains('operation-not-allowed') ||
//         errorLower.contains('this operation is not allowed')) {
//       return appLocalizations.translate('register_error_generic') ?? 'Registration failed';
//     } else if (errorLower.contains('requires-recent-login') ||
//         errorLower.contains('this operation is sensitive')) {
//       return appLocalizations.translate('register_error_generic') ?? 'Registration failed';
//     } else if (errorLower.contains('provider-already-linked')) {
//       return appLocalizations.translate('email_already_used') ?? 'Email already in use';
//     } else if (errorLower.contains('credential-already-in-use')) {
//       return appLocalizations.translate('email_already_used') ?? 'Email already in use';
//     } else {
//       return appLocalizations.translate('register_error_generic') ?? 'Registration failed';
//     }
//   }
//
//   Future<void> _showVerificationDialog(
//       BuildContext context, String email) async {
//     await _dismissCurrentDialog();
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//     final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
//
//     _currentDialog = AwesomeDialog(
//       context: context,
//       dialogType: DialogType.success,
//       animType: AnimType.scale,
//       title: AppLocalizations.of(context)!.translate('verification_sent') ?? 'Verification Sent',
//       desc: AppLocalizations.of(context)!.translate('verification_email_sent') ?? 'Verification email has been sent to:',
//       body: Column(
//         children: [
//           SizedBox(height: 16.h),
//           Container(
//             padding: EdgeInsets.all(12.w),
//             decoration: BoxDecoration(
//               color: Colors.green.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8.r),
//               border: Border.all(color: Colors.green.withOpacity(0.3)),
//             ),
//             child: Row(
//               children: [
//                 Icon(Icons.email_outlined, color: Colors.green, size: 20.w),
//                 SizedBox(width: 8.w),
//                 Expanded(
//                   child: Text(
//                     email,
//                     style: TextStyle(
//                       color: textColor,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 14.sp,
//                       fontFamily: 'Tajawal',
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(height: 16.h),
//           Text(
//             AppLocalizations.of(context)!.translate('check_inbox_instructions') ?? 'Please check your inbox and verify your email to continue.',
//             style: TextStyle(
//               color: textColor.withOpacity(0.8),
//               fontSize: 14.sp,
//               fontFamily: 'Tajawal',
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//       btnOkText: AppLocalizations.of(context)!.translate('go_to_login') ?? 'Go to Login',
//       btnOkColor: AppColors.primaryColor,
//       btnOkOnPress: () {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const LoginScreen()),
//         );
//       },
//       titleTextStyle: TextStyle(
//         color: textColor,
//         fontWeight: FontWeight.bold,
//         fontSize: 18.sp,
//         fontFamily: 'Tajawal',
//       ),
//       descTextStyle: TextStyle(
//         color: textColor.withOpacity(0.8),
//         fontSize: 14.sp,
//         fontFamily: 'Tajawal',
//       ),
//     )..show();
//   }
//
//   Future<void> _showEmailAlreadyUsedDialog(BuildContext context, String message) async {
//     await _dismissCurrentDialog();
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//     final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
//
//     _currentDialog = AwesomeDialog(
//       context: context,
//       dialogType: DialogType.info,
//       animType: AnimType.scale,
//       title: AppLocalizations.of(context)!.translate('email_already_registered') ?? 'Email Already Registered',
//       desc: message,
//       body: Column(
//         children: [
//           SizedBox(height: 16.h),
//           Text(
//             AppLocalizations.of(context)!.translate('try_login_instead') ?? 'Would you like to try logging in instead?',
//             style: TextStyle(
//               color: textColor.withOpacity(0.8),
//               fontSize: 14.sp,
//               fontFamily: 'Tajawal',
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//       btnOkText: AppLocalizations.of(context)!.translate('go_to_login') ?? 'Go to Login',
//       btnOkColor: AppColors.primaryColor,
//       btnCancelText: AppLocalizations.of(context)!.translate('try_another_email') ?? 'Try Another Email',
//       btnCancelOnPress: () {},
//       btnOkOnPress: () {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const LoginScreen()),
//         );
//       },
//       titleTextStyle: TextStyle(
//         color: textColor,
//         fontWeight: FontWeight.bold,
//         fontSize: 18.sp,
//         fontFamily: 'Tajawal',
//       ),
//       descTextStyle: TextStyle(
//         color: textColor.withOpacity(0.8),
//         fontSize: 14.sp,
//         fontFamily: 'Tajawal',
//       ),
//     )..show();
//   }
//
//   void _showErrorDialog(BuildContext context, String message) {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//     final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
//
//     _currentDialog = AwesomeDialog(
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
// }