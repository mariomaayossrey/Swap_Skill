import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/screens/register_screen.dart';
import '../../../BottomNavigation.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../cubit/auth_state.dart';
import 'ForgotPasswordScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  AwesomeDialog? _currentDialog;
  bool rememberMe = false;
  bool _obscurePassword = true;
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  bool _isLoadingDialogShowing = false;

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
  }

  @override
  void dispose() {
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email');
    if (savedEmail != null && savedEmail.isNotEmpty) {
      emailController.text = savedEmail;
      setState(() => rememberMe = true);
    }
  }

  Future<void> _saveEmail() async {
    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString('saved_email', emailController.text.trim());
    } else {
      await prefs.remove('saved_email');
    }
  }

  Color _getTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
  }

  Color _getCardColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkCard : Colors.white;
  }

  Color _getIconButtonColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode
        ? AppColors.darkSurface.withOpacity(0.3)
        : Colors.white.withOpacity(0.2);
  }

  Color _getHintTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode
        ? AppColors.darkText.withOpacity(0.6)
        : Colors.grey.shade600;
  }

  Widget _buildLanguageToggleIcon(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isArabic = localeProvider.locale.languageCode == 'ar';

    return Container(
      width: 45.w,
      height: 45.w,
      decoration: BoxDecoration(
        color: _getIconButtonColor(context),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Text(
          isArabic ? 'EN' : 'AR',
          style: TextStyle(
            color: _getTextColor(context),
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Tajawal',
          ),
        ),
        onPressed: () => localeProvider.toggleLanguage(),
      ),
    );
  }

  Widget _buildThemeToggleIcon(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);

    return Container(
      width: 45.w,
      height: 45.w,
      decoration: BoxDecoration(
        color: _getIconButtonColor(context),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(
          themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
          color: _getTextColor(context),
          size: 20.sp,
        ),
        onPressed: () => themeProvider.toggleTheme(),
      ),
    );
  }

  Future<void> _dismissCurrentDialog() async {
    if (_currentDialog != null) {
      try {
        _currentDialog?.dismiss();
      } catch (_) {}
      _currentDialog = null;
      await Future.delayed(const Duration(milliseconds: 50));
    }
  }

  bool _isEmailLoading(AuthState state) =>
      state is AuthLoading && state.type == 'email';

  bool _isGoogleLoading(AuthState state) =>
      state is AuthLoading && state.type == 'google';

  String _getUserFriendlyErrorMessage(BuildContext context, String error) {
    final appLocalizations = AppLocalizations.of(context)!;
    final errorLower = error.toLowerCase();

    if (errorLower.contains('invalid-credential') ||
        errorLower.contains('wrong-password') ||
        errorLower.contains('user-not-found') ||
        errorLower.contains('the password is invalid') ||
        errorLower.contains('there is no user record')) {
      return appLocalizations.translate('invalid_credentials');
    }
    else if (errorLower.contains('network') ||
        errorLower.contains('socket') ||
        errorLower.contains('timeout') ||
        errorLower.contains('connection') ||
        errorLower.contains('network request failed')) {
      return appLocalizations.translate('network_error');
    }
    else if (errorLower.contains('too-many-requests') ||
        errorLower.contains('too many requests') ||
        errorLower.contains('we have blocked all requests')) {
      return appLocalizations.translate('too_many_attempts');
    }
    else if (errorLower.contains('email-already-in-use') ||
        errorLower.contains('the email address is already in use')) {
      return appLocalizations.translate('email_already_used');
    }
    else if (errorLower.contains('weak-password') ||
        errorLower.contains('password should be at least')) {
      return appLocalizations.translate('weak_password');
    }
    else if (errorLower.contains('user-disabled') ||
        errorLower.contains('the user account has been disabled')) {
      return appLocalizations.translate('account_disabled');
    }
    else if (errorLower.contains('verify your email') ||
        errorLower.contains('email not verified') ||
        errorLower.contains('requires verification') ||
        errorLower.contains('email-not-verified')) {
      return appLocalizations.translate('email_not_verified');
    }
    else if (errorLower.contains('invalid-email') ||
        errorLower.contains('the email address is badly formatted') ||
        errorLower.contains('malformed email address')) {
      return appLocalizations.translate('invalid_email_format');
    }
    else if (errorLower.contains('operation-not-allowed') ||
        errorLower.contains('this operation is not allowed')) {
      return appLocalizations.translate('login_error_generic');
    }
    else if (errorLower.contains('requires-recent-login') ||
        errorLower.contains('this operation is sensitive')) {
      return appLocalizations.translate('login_error_generic');
    }
    else if (errorLower.contains('provider-already-linked')) {
      return appLocalizations.translate('email_already_used');
    }
    else if (errorLower.contains('credential-already-in-use')) {
      return appLocalizations.translate('email_already_used');
    }
    else {
      return appLocalizations.translate('login_error_generic');
    }
  }

  Future<void> _showEmailVerificationErrorDialog(BuildContext context, String message) async {
    await _dismissCurrentDialog();
    final userFriendlyMessage = _getUserFriendlyErrorMessage(context, message);

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      title: AppLocalizations.of(context)!.translate('email_verification'),
      desc: userFriendlyMessage,
      btnOkText: AppLocalizations.of(context)!.translate('ok'),
      btnOkOnPress: () {},
      titleTextStyle: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.bold,
      ),
      descTextStyle: TextStyle(fontSize: 14.sp),
    )..show();
  }

  bool _validateForm() {
    final isValid = formKey.currentState?.validate() ?? false;
    return isValid;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('email_required');
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return AppLocalizations.of(context)!.translate('invalid_email_format');
    }
    return null;
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('password_required');
    }
    if (value.length < 6) {
      return AppLocalizations.of(context)!.translate('password_min_length');
    }
    return null;
  }

  void _handleEmailSubmitted() {
    _passwordFocusNode.requestFocus();
  }

  void _handlePasswordSubmitted() {
    _passwordFocusNode.unfocus();
    if (_validateForm()) {
      context.read<AuthCubit>().signIn(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.numpadEnter) {
        if (_emailFocusNode.hasFocus) {
          _handleEmailSubmitted();
        } else if (_passwordFocusNode.hasFocus) {
          _handlePasswordSubmitted();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isArabic = localeProvider.locale.languageCode == 'ar';

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) async {
        if (state is AuthLoading) {
          if (!_isLoadingDialogShowing) {
            _isLoadingDialogShowing = true;
            await _dismissCurrentDialog();
          }
        } else if (state is AuthError) {
          _isLoadingDialogShowing = false;
          await _dismissCurrentDialog();

          final userFriendlyMessage = _getUserFriendlyErrorMessage(context, state.message);

          if (state.message.toLowerCase().contains('verify your email') || state.message.toLowerCase().contains('email-not-verified')) {
            await _showEmailVerificationErrorDialog(context, state.message);
          } else {
            _showErrorDialog(context, userFriendlyMessage);
          }
        } else if (state is AuthAuthenticated) {
          _isLoadingDialogShowing = false;
          await _dismissCurrentDialog();

          await _saveEmail();
          _showSuccessDialog(
            context,
            AppLocalizations.of(context)!.translate('login_success'),
          );
        } else if (state is AuthUnauthenticated) {
          _isLoadingDialogShowing = false;
          await _dismissCurrentDialog();
        }
      },
      child: PopScope(
        canPop: false,
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: themeProvider.isDarkMode
                  ? LinearGradient(
                colors: [
                  AppColors.darkSurface,
                  AppColors.darkBackground
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
                  : const LinearGradient(
                colors: [
                  AppColors.primaryColor,
                  AppColors.secondaryColor
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: KeyboardListener(
                focusNode: FocusNode(),
                onKeyEvent: _handleKeyEvent,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 16.h,
                  ),
                  child: Form(
                    key: formKey,
                    autovalidateMode: AutovalidateMode.disabled,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        /// Header with theme/language toggles
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: isArabic
                              ? [
                            Row(
                              children: [
                                _buildLanguageToggleIcon(context),
                                SizedBox(width: 10.w),
                                _buildThemeToggleIcon(context),
                              ],
                            ),
                            SizedBox(width: 45.w), // Spacer for back button area
                          ]
                              : [
                            SizedBox(width: 45.w), // Spacer for back button area
                            Row(
                              children: [
                                _buildThemeToggleIcon(context),
                                SizedBox(width: 10.w),
                                _buildLanguageToggleIcon(context),
                              ],
                            ),
                          ],
                        ),

                        SizedBox(height: 24.h),

                        /// Logo
                        Image.asset(
                          'assets/images/Logo_removeback.png',
                          width: 140.w,
                          height: 140.w,
                          color: themeProvider.isDarkMode ? Colors.white : null,
                        ),

                        SizedBox(height: 12.h),

                        /// Tagline
                        Text(
                          AppLocalizations.of(context)!.translate('tagline'),
                          style: AppStyles.bodySmall.copyWith(
                            color: _getTextColor(context),
                            fontSize: 14.sp,
                            fontFamily: 'Tajawal',
                          ),
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 32.h),

                        /// Login Card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(24.w),
                          decoration: BoxDecoration(
                            color: _getCardColor(context),
                            borderRadius: BorderRadius.circular(20.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 15.r,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              /// Email Field
                              Focus(
                                focusNode: _emailFocusNode,
                                child: Builder(
                                  builder: (context) {
                                    return GestureDetector(
                                      onTap: () {
                                        _emailFocusNode.requestFocus();
                                      },
                                      child: CustomTextField(
                                        label: AppLocalizations.of(context)!.translate('email'),
                                        prefixIcon: Icons.email_outlined,
                                        controller: emailController,
                                        keyboardType: TextInputType.emailAddress,
                                        validator: _emailValidator,
                                      ),
                                    );
                                  },
                                ),
                              ),

                              SizedBox(height: 20.h),

                              /// Password Field
                              Focus(
                                focusNode: _passwordFocusNode,
                                child: Builder(
                                  builder: (context) {
                                    return GestureDetector(
                                      onTap: () {
                                        _passwordFocusNode.requestFocus();
                                      },
                                      child: CustomTextField(
                                        label: AppLocalizations.of(context)!.translate('password'),
                                        prefixIcon: Icons.lock_outline,
                                        obscureText: _obscurePassword,
                                        controller: passwordController,
                                        validator: _passwordValidator,
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off
                                                : Icons.visibility,
                                            color: _getHintTextColor(context),
                                            size: 20.sp,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword = !_obscurePassword;
                                            });
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              SizedBox(height: 24.h),

                              /// Login Button with responsive sizing
                              BlocBuilder<AuthCubit, AuthState>(
                                builder: (context, state) {
                                  final loading = _isEmailLoading(state);
                                  return SizedBox(
                                    width: double.infinity,
                                    child: CustomButton(
                                      text: AppLocalizations.of(context)!.translate('login'),
                                      onPressed: loading
                                          ? () {}
                                          : () {
                                        if (_validateForm()) {
                                          context.read<AuthCubit>().signIn(
                                            emailController.text.trim(),
                                            passwordController.text.trim(),
                                          );
                                        }
                                      },
                                      isLoading: loading,
                                    ),
                                  );
                                },
                              ),

                              SizedBox(height: 16.h),

                              /// Remember Me & Forgot Password with better spacing
                              Container(
                                width: double.infinity,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: isArabic
                                      ? [
                                    // For RTL: Forgot Password comes first
                                    Flexible(
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => const ForgotPasswordScreen(),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          AppLocalizations.of(context)!
                                              .translate('forget_password'),
                                          style: TextStyle(
                                            color: AppColors.primaryColor,
                                            fontSize: isArabic ? 11.5.sp : 13.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          textAlign: TextAlign.start,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Flexible(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            AppLocalizations.of(context)!
                                                .translate('remember_me'),
                                            style: TextStyle(
                                              color: _getTextColor(context),
                                              fontSize: isArabic ? 11.5.sp : 13.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(width: 6.w),
                                          SizedBox(
                                            width: 20.w,
                                            height: 20.w,
                                            child: Checkbox(
                                              value: rememberMe,
                                              onChanged: (val) =>
                                                  setState(() => rememberMe = val!),
                                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ]
                                      : [
                                    // For LTR: Remember Me comes first
                                    Flexible(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 20.w,
                                            height: 20.w,
                                            child: Checkbox(
                                              value: rememberMe,
                                              onChanged: (val) =>
                                                  setState(() => rememberMe = val!),
                                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                          ),
                                          SizedBox(width: 6.w),
                                          Text(
                                            AppLocalizations.of(context)!
                                                .translate('remember_me'),
                                            style: TextStyle(
                                              color: _getTextColor(context),
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Flexible(
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => const ForgotPasswordScreen(),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          AppLocalizations.of(context)!
                                              .translate('forget_password'),
                                          style: TextStyle(
                                            color: AppColors.primaryColor,
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          textAlign: TextAlign.end,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),

                              SizedBox(height: 24.h),

                              /// Divider
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      thickness: 1.r,
                                      color: _getTextColor(context).withOpacity(0.2),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                                    child: Text(
                                      AppLocalizations.of(context)!
                                          .translate('or_continue_with'),
                                      style: TextStyle(
                                        color: _getTextColor(context).withOpacity(0.6),
                                        fontSize: isArabic ? 10.5.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      thickness: 1.r,
                                      color: _getTextColor(context).withOpacity(0.2),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 24.h),

                              /// Google Login Button
                              BlocBuilder<AuthCubit, AuthState>(
                                builder: (context, state) {
                                  final loading = _isGoogleLoading(state);
                                  return GestureDetector(
                                    onTap: loading
                                        ? null
                                        : () => context.read<AuthCubit>().signInWithGoogle(),
                                    child: Container(
                                      width: 56.w,
                                      height: 56.w,
                                      decoration: BoxDecoration(
                                        color: _getIconButtonColor(context),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.1),
                                            blurRadius: 8.r,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(12.w),
                                        child: Image.asset(
                                          "assets/images/google.png",
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 32.h),

                        /// Sign Up Link with better spacing
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: isArabic
                              ? [
                            Flexible(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const RegisterScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  AppLocalizations.of(context)!.translate('sign_up'),
                                  style: TextStyle(
                                    color: AppColors.primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: isArabic ? 12.sp : 13.sp,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Flexible(
                              child: Text(
                                AppLocalizations.of(context)!.translate('dont_have_account'),
                                style: TextStyle(
                                  color: _getTextColor(context),
                                  fontSize: isArabic ? 12.sp : 13.sp,
                                ),
                              ),
                            ),
                          ]
                              : [
                            Flexible(
                              child: Text(
                                AppLocalizations.of(context)!.translate('dont_have_account'),
                                style: TextStyle(
                                  color: _getTextColor(context),
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Flexible(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const RegisterScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  AppLocalizations.of(context)!.translate('sign_up'),
                                  style: TextStyle(
                                    color: AppColors.primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.sp,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 24.h),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    final textColor = _getTextColor(context);
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isArabic = localeProvider.locale.languageCode == 'ar';

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      title: AppLocalizations.of(context)!.translate('error'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('close'),
      btnOkColor: Colors.red,
      titleTextStyle: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: isArabic ? 16.sp : 18.sp,
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: isArabic ? 13.sp : 14.sp,
      ),
      btnOkOnPress: () {},
    )..show();
  }

  void _showSuccessDialog(BuildContext context, String message) {
    final textColor = _getTextColor(context);
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isArabic = localeProvider.locale.languageCode == 'ar';

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      title: AppLocalizations.of(context)!.translate('success'),
      desc: message,
      titleTextStyle: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: isArabic ? 16.sp : 18.sp,
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: isArabic ? 13.sp : 14.sp,
      ),
    )..show();

    Future.delayed(const Duration(seconds: 2), () {
      _currentDialog?.dismiss();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const BottomNavigation(initialIndex: 1,)),
            (route) => false,
      );
    });
  }
}