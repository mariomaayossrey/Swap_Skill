import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart'; // Added for animations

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

  // New color palette from the provided colors
  final Color _pastelPink = const Color(0xFFF7CBCA); // #F7CBCA
  final Color _pastelBlue = const Color(0xFFF1F7F7); // #F1F7F7
  final Color _mintGreen = const Color(0xFFB5E5E5); // #B5E5E5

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
    if (themeProvider.isDarkMode) return AppColors.darkCard;
    return _pastelBlue.withOpacity(0.95); // Use pastel blue for card background
  }

  Color _getIconButtonColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    if (themeProvider.isDarkMode) {
      return AppColors.darkSurface.withOpacity(0.3);
    }
    return Colors.white.withOpacity(0.3);
  }

  Color _getHintTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode
        ? AppColors.darkText.withOpacity(0.6)
        : const Color(0xFF666666);
  }

  LinearGradient _getBackgroundGradient(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    if (themeProvider.isDarkMode) {
      return LinearGradient(
        colors: [AppColors.darkSurface, AppColors.darkBackground],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.8],
      );
    }

    // Enhanced gradient with new colors
    return LinearGradient(
      colors: [
        AppColors.primaryColor.withOpacity(0.95),
        _mintGreen.withOpacity(0.9),
        _pastelBlue.withOpacity(0.9),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: const [0.0, 0.5, 1.0],
      tileMode: TileMode.clamp,
    );
  }

  Widget _buildLanguageToggleIcon(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isArabic = localeProvider.locale.languageCode == 'ar';

    return Container(
      width: 45.w,
      height: 45.w,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _pastelPink.withOpacity(0.3),
            _mintGreen.withOpacity(0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12.r,
            offset: const Offset(0, 3),
            spreadRadius: 0.5,
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.w,
        ),
      ),
      child: IconButton(
        icon: Text(
          isArabic ? 'EN' : 'AR',
          style: TextStyle(
            color: _getTextColor(context),
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            fontFamily: 'Tajawal',
            shadows: [
              Shadow(
                color: Colors.white.withOpacity(0.5),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        ),
        onPressed: () => localeProvider.toggleLanguage(),
      ),
    ).animate(delay: 300.ms).scale(duration: 500.ms).fadeIn();
  }

  Widget _buildThemeToggleIcon(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);

    return Container(
      width: 45.w,
      height: 45.w,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _pastelPink.withOpacity(0.3),
            _mintGreen.withOpacity(0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12.r,
            offset: const Offset(0, 3),
            spreadRadius: 0.5,
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.w,
        ),
      ),
      child: IconButton(
        icon: Icon(
          themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
          color: _getTextColor(context),
          size: 20.sp,
        ),
        onPressed: () => themeProvider.toggleTheme(),
      ),
    ).animate(delay: 200.ms).scale(duration: 500.ms).fadeIn();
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
      animType: AnimType.topSlide,
      title: AppLocalizations.of(context)!.translate('email_verification'),
      desc: userFriendlyMessage,
      btnOkText: AppLocalizations.of(context)!.translate('ok'),
      btnOkColor: _mintGreen,
      btnOkOnPress: () {},
      titleTextStyle: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.bold,
        fontFamily: 'Tajawal',
      ),
      descTextStyle: TextStyle(
        fontSize: 14.sp,
        fontFamily: 'Tajawal',
      ),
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

  Widget _buildAnimatedBackground(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);

    if (themeProvider.isDarkMode) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: _getBackgroundGradient(context),
        ),
      );
    }

    return Stack(
      children: [
        // Main gradient background
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: _getBackgroundGradient(context),
          ),
        ),

        // Decorative bubbles
        Positioned(
          top: 50.h,
          left: 20.w,
          child: Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _pastelPink.withOpacity(0.2),
                  _pastelPink.withOpacity(0.05),
                ],
                radius: 0.8,
              ),
            ),
          ),
        ).animate(
          onPlay: (controller) => controller.repeat(reverse: true),
        ).slide(
          begin: const Offset(-0.1, 0),
          end: const Offset(0.1, 0),
          duration: 8.seconds,
          curve: Curves.easeInOut,
        ),

        Positioned(
          top: 150.h,
          right: 30.w,
          child: Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _mintGreen.withOpacity(0.2),
                  _mintGreen.withOpacity(0.05),
                ],
                radius: 0.8,
              ),
            ),
          ),
        ).animate(
          onPlay: (controller) => controller.repeat(reverse: true),
        ).slide(
          begin: const Offset(0, -0.1),
          end: const Offset(0, 0.1),
          duration: 6.seconds,
          curve: Curves.easeInOut,
        ),

        Positioned(
          bottom: 100.h,
          left: 40.w,
          child: Container(
            width: 70.w,
            height: 70.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _pastelBlue.withOpacity(0.2),
                  _pastelBlue.withOpacity(0.05),
                ],
                radius: 0.8,
              ),
            ),
          ),
        ).animate(
          onPlay: (controller) => controller.repeat(reverse: true),
        ).slide(
          begin: const Offset(0.1, 0),
          end: const Offset(-0.1, 0),
          duration: 7.seconds,
          curve: Curves.easeInOut,
        ),
      ],
    );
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
          body: Stack(
            children: [
              // Animated background
              _buildAnimatedBackground(context),

              SafeArea(
                child: KeyboardListener(
                  focusNode: FocusNode(),
                  onKeyEvent: _handleKeyEvent,
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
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
                              SizedBox(width: 45.w),
                            ]
                                : [
                              SizedBox(width: 45.w),
                              Row(
                                children: [
                                  _buildThemeToggleIcon(context),
                                  SizedBox(width: 10.w),
                                  _buildLanguageToggleIcon(context),
                                ],
                              ),
                            ],
                          ).animate().fadeIn(duration: 300.ms),

                          SizedBox(height: 24.h),

                          /// Logo with enhanced styling
                          Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.2),
                                  Colors.white.withOpacity(0.1),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20.r,
                                  offset: const Offset(0, 8),
                                  spreadRadius: 1,
                                ),
                              ],
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5.w,
                              ),
                            ),
                            child: Image.asset(
                              'assets/images/Logo_removeback.png',
                              width: 120.w,
                              height: 120.w,
                              color: themeProvider.isDarkMode ? Colors.white : AppColors.primaryColor,
                            ),
                          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

                          SizedBox(height: 16.h),

                          /// Welcome Text with enhanced styling
                          Column(
                            children: [
                              Text(
                                AppLocalizations.of(context)!.translate('welcome_back') ?? 'Welcome Back!',
                                style: TextStyle(
                                  color: _getTextColor(context),
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Tajawal',
                                  letterSpacing: 0.5,
                                  shadows: [
                                    Shadow(
                                      color: Colors.white.withOpacity(0.5),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                AppLocalizations.of(context)!.translate('tagline'),
                                style: AppStyles.bodySmall.copyWith(
                                  color: _getTextColor(context).withOpacity(0.8),
                                  fontSize: 14.sp,
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ).animate(delay: 200.ms).fadeIn(duration: 500.ms),

                          SizedBox(height: 32.h),

                          /// Login Card with enhanced styling
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(28.w),
                            decoration: BoxDecoration(
                              color: _getCardColor(context),
                              borderRadius: BorderRadius.circular(24.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 24.r,
                                  offset: const Offset(0, 8),
                                  spreadRadius: 1,
                                ),
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.1),
                                  blurRadius: 10.r,
                                  offset: const Offset(0, -4),
                                  spreadRadius: 1,
                                ),
                              ],
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                                width: 1.w,
                              ),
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
                                          // Removed prefixIconColor parameter
                                        ),
                                      );
                                    },
                                  ),
                                ).animate(delay: 300.ms).slideX(
                                  begin: isArabic ? 0.1 : -0.1,
                                  end: 0,
                                  duration: 500.ms,
                                  curve: Curves.easeOut,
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
                                          // Removed prefixIconColor parameter
                                        ),
                                      );
                                    },
                                  ),
                                ).animate(delay: 400.ms).slideX(
                                  begin: isArabic ? 0.1 : -0.1,
                                  end: 0,
                                  duration: 500.ms,
                                  curve: Curves.easeOut,
                                ),

                                SizedBox(height: 24.h),

                                /// Login Button with enhanced gradient
                                BlocBuilder<AuthCubit, AuthState>(
                                  builder: (context, state) {
                                    final loading = _isEmailLoading(state);
                                    return SizedBox(
                                      width: double.infinity,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12.r),
                                          gradient: LinearGradient(
                                            colors: loading
                                                ? [_mintGreen.withOpacity(0.7), _pastelPink.withOpacity(0.7)]
                                                : [AppColors.primaryColor, _pastelPink],
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                            stops: const [0.0, 0.8],
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primaryColor.withOpacity(0.3),
                                              blurRadius: 12.r,
                                              offset: const Offset(0, 4),
                                              spreadRadius: 1,
                                            ),
                                          ],
                                        ),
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
                                          // Removed backgroundColor and elevation parameters
                                        ),
                                      ),
                                    );
                                  },
                                ).animate(delay: 500.ms).fadeIn(duration: 600.ms),

                                SizedBox(height: 16.h),

                                /// Remember Me & Forgot Password with enhanced styling
                                Container(
                                  width: double.infinity,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: isArabic
                                        ? [
                                      // RTL: Forgot Password first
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
                                          child: Container(
                                            padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(8.r),
                                              gradient: LinearGradient(
                                                colors: [
                                                  _pastelBlue.withOpacity(0.1),
                                                  _mintGreen.withOpacity(0.1),
                                                ],
                                              ),
                                            ),
                                            child: Text(
                                              AppLocalizations.of(context)!
                                                  .translate('forget_password'),
                                              style: TextStyle(
                                                color: AppColors.primaryColor,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: 'Tajawal',
                                              ),
                                              textAlign: TextAlign.start,
                                            ),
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
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w500,
                                                fontFamily: 'Tajawal',
                                              ),
                                            ),
                                            SizedBox(width: 6.w),
                                            Container(
                                              width: 22.w,
                                              height: 22.w,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(6.r),
                                                gradient: LinearGradient(
                                                  colors: rememberMe
                                                      ? [_mintGreen, _pastelBlue]
                                                      : [Colors.grey.withOpacity(0.2), Colors.grey.withOpacity(0.1)],
                                                ),
                                              ),
                                              child: Theme(
                                                data: ThemeData(
                                                  unselectedWidgetColor: Colors.transparent,
                                                ),
                                                child: Checkbox(
                                                  value: rememberMe,
                                                  onChanged: (val) =>
                                                      setState(() => rememberMe = val!),
                                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                  activeColor: Colors.transparent,
                                                  checkColor: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(6.r),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    ]
                                        : [
                                      // LTR: Remember Me first
                                      Flexible(
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 22.w,
                                              height: 22.w,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(6.r),
                                                gradient: LinearGradient(
                                                  colors: rememberMe
                                                      ? [_mintGreen, _pastelBlue]
                                                      : [Colors.grey.withOpacity(0.2), Colors.grey.withOpacity(0.1)],
                                                ),
                                              ),
                                              child: Theme(
                                                data: ThemeData(
                                                  unselectedWidgetColor: Colors.transparent,
                                                ),
                                                child: Checkbox(
                                                  value: rememberMe,
                                                  onChanged: (val) =>
                                                      setState(() => rememberMe = val!),
                                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                  activeColor: Colors.transparent,
                                                  checkColor: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(6.r),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 6.w),
                                            Text(
                                              AppLocalizations.of(context)!
                                                  .translate('remember_me'),
                                              style: TextStyle(
                                                color: _getTextColor(context),
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w500,
                                                fontFamily: 'Tajawal',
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
                                          child: Container(
                                            padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(8.r),
                                              gradient: LinearGradient(
                                                colors: [
                                                  _pastelBlue.withOpacity(0.1),
                                                  _mintGreen.withOpacity(0.1),
                                                ],
                                              ),
                                            ),
                                            child: Text(
                                              AppLocalizations.of(context)!
                                                  .translate('forget_password'),
                                              style: TextStyle(
                                                color: AppColors.primaryColor,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: 'Tajawal',
                                              ),
                                              textAlign: TextAlign.end,
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ).animate(delay: 600.ms).fadeIn(duration: 600.ms),

                                SizedBox(height: 24.h),

                                /// Divider with enhanced styling
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 1.r,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              _getTextColor(context).withOpacity(0.2),
                                              Colors.transparent,
                                            ],
                                            stops: const [0.0, 0.5, 1.0],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(20.r),
                                          gradient: LinearGradient(
                                            colors: [
                                              _pastelPink.withOpacity(0.1),
                                              _pastelBlue.withOpacity(0.1),
                                            ],
                                          ),
                                        ),
                                        child: Text(
                                          AppLocalizations.of(context)!
                                              .translate('or_continue_with'),
                                          style: TextStyle(
                                            color: _getTextColor(context).withOpacity(0.7),
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'Tajawal',
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 1.r,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              _getTextColor(context).withOpacity(0.2),
                                              Colors.transparent,
                                            ],
                                            stops: const [0.0, 0.5, 1.0],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ).animate(delay: 700.ms).fadeIn(duration: 600.ms),

                                SizedBox(height: 24.h),

                                /// Google Login Button with enhanced styling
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
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.white.withOpacity(0.3),
                                              Colors.white.withOpacity(0.1),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.1),
                                              blurRadius: 12.r,
                                              offset: const Offset(0, 6),
                                              spreadRadius: 1,
                                            ),
                                            BoxShadow(
                                              color: Colors.white.withOpacity(0.1),
                                              blurRadius: 6.r,
                                              offset: const Offset(0, -3),
                                            ),
                                          ],
                                          border: Border.all(
                                            color: Colors.white.withOpacity(0.3),
                                            width: 1.w,
                                          ),
                                        ),
                                        child: loading
                                            ? Padding(
                                          padding: EdgeInsets.all(12.w),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.w,
                                            color: AppColors.primaryColor,
                                          ),
                                        )
                                            : Padding(
                                          padding: EdgeInsets.all(14.w),
                                          child: Image.asset(
                                            "assets/images/google.png",
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                    ).animate(delay: 800.ms).scale(duration: 600.ms, curve: Curves.elasticOut);
                                  },
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 32.h),

                          /// Sign Up Link with enhanced styling
                          Container(
                            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 24.w),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              gradient: LinearGradient(
                                colors: [
                                  _pastelBlue.withOpacity(0.2),
                                  _mintGreen.withOpacity(0.2),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.w,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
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
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.sp,
                                        fontFamily: 'Tajawal',
                                        decoration: TextDecoration.underline,
                                        decorationColor: AppColors.primaryColor,
                                        decorationThickness: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 6.w),
                                Flexible(
                                  child: Text(
                                    AppLocalizations.of(context)!.translate('dont_have_account'),
                                    style: TextStyle(
                                      color: _getTextColor(context),
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'Tajawal',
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
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'Tajawal',
                                    ),
                                  ),
                                ),
                                SizedBox(width: 6.w),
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
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.sp,
                                        fontFamily: 'Tajawal',
                                        decoration: TextDecoration.underline,
                                        decorationColor: AppColors.primaryColor,
                                        decorationThickness: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ).animate(delay: 900.ms).fadeIn(duration: 600.ms).slideY(
                            begin: 0.2,
                            end: 0,
                            duration: 600.ms,
                            curve: Curves.easeOut,
                          ),

                          SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 32.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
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
      animType: AnimType.topSlide,
      title: AppLocalizations.of(context)!.translate('error'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('close'),
      btnOkColor: Colors.red,
      titleTextStyle: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 18.sp,
        fontFamily: 'Tajawal',
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: 14.sp,
        fontFamily: 'Tajawal',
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
      animType: AnimType.topSlide,
      title: AppLocalizations.of(context)!.translate('success'),
      desc: message,
      btnOkColor: _mintGreen,
      titleTextStyle: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 18.sp,
        fontFamily: 'Tajawal',
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: 14.sp,
        fontFamily: 'Tajawal',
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