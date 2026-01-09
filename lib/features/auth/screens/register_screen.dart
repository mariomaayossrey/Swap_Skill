import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/screens/login_screen.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../cubit/auth_state.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AwesomeDialog? _currentDialog;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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

  bool _isLoading(AuthState state) =>
      state is AuthLoading && state.type == 'register';

  bool _validateForm() {
    final isValid = _formKey.currentState?.validate() ?? false;
    return isValid;
  }

  String? _nameValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('name_required');
    }
    if (value.length < 2) {
      return AppLocalizations.of(context)!.translate('name_length');
    }
    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('email_required');
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return AppLocalizations.of(context)!.translate('email_invalid');
    }
    return null;
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('password_required');
    }
    if (value.length < 6) {
      return AppLocalizations.of(context)!.translate('password_length');
    }
    return null;
  }

  String? _confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('confirm_password_required');
    }
    if (value != _passwordController.text) {
      return AppLocalizations.of(context)!.translate('passwords_not_match');
    }
    return null;
  }

  void _handleNameSubmitted() {
    _emailFocusNode.requestFocus();
  }

  void _handleEmailSubmitted() {
    _passwordFocusNode.requestFocus();
  }

  void _handlePasswordSubmitted() {
    _confirmPasswordFocusNode.requestFocus();
  }

  void _handleConfirmPasswordSubmitted() {
    _confirmPasswordFocusNode.unfocus();
    if (_validateForm()) {
      context.read<AuthCubit>().signUp(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _nameController.text.trim(),
      );
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.numpadEnter) {
        if (_nameFocusNode.hasFocus) {
          _handleNameSubmitted();
        } else if (_emailFocusNode.hasFocus) {
          _handleEmailSubmitted();
        } else if (_passwordFocusNode.hasFocus) {
          _handlePasswordSubmitted();
        } else if (_confirmPasswordFocusNode.hasFocus) {
          _handleConfirmPasswordSubmitted();
        }
      }
    }
  }

  Future<void> _showVerificationDialog(BuildContext context, String email) async {
    await _dismissCurrentDialog();
    final textColor = _getTextColor(context);

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.bottomSlide,
      title: AppLocalizations.of(context)!.translate('verify_your_email'),
      desc: AppLocalizations.of(context)!.translate('verification_email_sent'),
      body: Column(
        children: [
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.email_outlined, color: Colors.blue, size: 20.w),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    email,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context)!.translate('check_inbox_instructions'),
            style: TextStyle(
              color: textColor.withOpacity(0.8),
              fontSize: 14.sp,
              fontFamily: 'Tajawal',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      btnOkText: AppLocalizations.of(context)!.translate('done'),
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      },
      titleTextStyle: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 20.sp,
        fontFamily: 'Tajawal',
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: 16.sp,
        fontFamily: 'Tajawal',
      ),
    )..show();
  }

  void _showErrorDialog(BuildContext context, String message) {
    final textColor = _getTextColor(context);

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.bottomSlide,
      title: AppLocalizations.of(context)!.translate('error'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('close'),
      btnOkColor: Colors.red,
      titleTextStyle: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 20.sp,
        fontFamily: 'Tajawal',
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: 16.sp,
        fontFamily: 'Tajawal',
      ),
      btnOkOnPress: () {},
    )..show();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isArabic = localeProvider.locale.languageCode == 'ar';

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) async {
        if (state is AuthLoading && state.type == 'register') {
          await _dismissCurrentDialog();
        }
        else if (state is AuthEmailVerificationSent) {
          await _showVerificationDialog(context, state.email);
        }
        else if (state is AuthError) {
          await _dismissCurrentDialog();
          _showErrorDialog(context, state.message);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: themeProvider.isDarkMode
                ? LinearGradient(
              colors: [AppColors.darkSurface, AppColors.darkBackground],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            )
                : const LinearGradient(
              colors: [AppColors.primaryColor, AppColors.secondaryColor],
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
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.disabled,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      /// Header with back button and toggles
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
                          Container(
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
                                Icons.arrow_back_rounded,
                                color: _getTextColor(context),
                                size: 20.sp,
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                        ]
                            : [
                          Container(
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
                                Icons.arrow_back_rounded,
                                color: _getTextColor(context),
                                size: 20.sp,
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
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
                      ).animate().scale(duration: 500.ms).fadeIn(),

                      SizedBox(height: 12.h),

                      /// Tagline
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32.w),
                        child: Text(
                          AppLocalizations.of(context)!.translate('join_our_community'),
                          style: AppStyles.bodySmall.copyWith(
                            color: _getTextColor(context).withOpacity(0.8),
                            fontSize: 15.sp,
                            fontFamily: 'Tajawal',
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ).animate().fadeIn(duration: 500.ms),

                      SizedBox(height: 32.h),

                      /// Registration Form Card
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
                        constraints: BoxConstraints(
                          maxWidth: 500.w,
                        ),
                        child: Column(
                          children: [
                            /// Name Field
                            Focus(
                              focusNode: _nameFocusNode,
                              child: Builder(
                                builder: (context) {
                                  return GestureDetector(
                                    onTap: () {
                                      _nameFocusNode.requestFocus();
                                    },
                                    child: CustomTextField(
                                      label: AppLocalizations.of(context)!.translate('full_name'),
                                      prefixIcon: Icons.person_outline,
                                      controller: _nameController,
                                      validator: _nameValidator,
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 20.h),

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
                                      controller: _emailController,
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
                                      controller: _passwordController,
                                      validator: _passwordValidator,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword ? Icons.visibility_off : Icons.visibility,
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
                            SizedBox(height: 20.h),

                            /// Confirm Password Field
                            Focus(
                              focusNode: _confirmPasswordFocusNode,
                              child: Builder(
                                builder: (context) {
                                  return GestureDetector(
                                    onTap: () {
                                      _confirmPasswordFocusNode.requestFocus();
                                    },
                                    child: CustomTextField(
                                      label: AppLocalizations.of(context)!.translate('confirm_password'),
                                      prefixIcon: Icons.lock_outline,
                                      obscureText: _obscureConfirmPassword,
                                      controller: _confirmPasswordController,
                                      validator: _confirmPasswordValidator,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                                          color: _getHintTextColor(context),
                                          size: 20.sp,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscureConfirmPassword = !_obscureConfirmPassword;
                                          });
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 32.h),

                            /// Sign Up Button
                            BlocBuilder<AuthCubit, AuthState>(
                              builder: (context, state) {
                                final isLoading = _isLoading(state);

                                return CustomButton(
                                  text: AppLocalizations.of(context)!.translate('sign_up'),
                                  onPressed: isLoading
                                      ? null
                                      : () {
                                    if (_validateForm()) {
                                      context.read<AuthCubit>().signUp(
                                        _emailController.text.trim(),
                                        _passwordController.text.trim(),
                                        _nameController.text.trim(),
                                      );
                                    }
                                  },
                                  isLoading: isLoading,
                                );
                              },
                            ),

                            SizedBox(height: 24.h),

                            /// Divider
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: _getTextColor(context).withOpacity(0.2),
                                    thickness: 1.r,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                                  child: Text(
                                    AppLocalizations.of(context)!.translate('or_continue_with'),
                                    style: TextStyle(
                                      color: _getTextColor(context).withOpacity(0.6),
                                      fontSize: 12.sp,
                                      fontFamily: 'Tajawal',
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: _getTextColor(context).withOpacity(0.2),
                                    thickness: 1.r,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 24.h),

                            /// Google Sign Up Button
                            BlocBuilder<AuthCubit, AuthState>(
                              builder: (context, state) {
                                final isLoading = state is AuthLoading && state.type == 'google';
                                return GestureDetector(
                                  onTap: isLoading ? null : () => context.read<AuthCubit>().signInWithGoogle(),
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
                                ).animate().scale(duration: 400.ms).fadeIn();
                              },
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 32.h),

                      /// Already have account link - UPDATED FOR RTL
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: isArabic
                            ? [
                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const LoginScreen()),
                              );
                            },
                            child: Text(
                              AppLocalizations.of(context)!.translate('login'),
                              style: TextStyle(
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.sp,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            AppLocalizations.of(context)!.translate('already_have_account'),
                            style: TextStyle(
                              color: _getTextColor(context),
                              fontSize: 13.sp,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ]
                            : [
                          Text(
                            AppLocalizations.of(context)!.translate('already_have_account'),
                            style: TextStyle(
                              color: _getTextColor(context),
                              fontSize: 13.sp,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                          SizedBox(width: 4.w),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const LoginScreen()),
                              );
                            },
                            child: Text(
                              AppLocalizations.of(context)!.translate('login'),
                              style: TextStyle(
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.sp,
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 32.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}