import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/screens/register_screen.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../../home/screens/home_screen.dart';
import '../cubit/auth_state.dart';
import 'forgot_password_screen.dart';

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
  NavigatorState? _navigator;

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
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
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final isArabic = localeProvider.locale.languageCode == 'ar';

    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: _getIconButtonColor(context),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Text(
          isArabic ? 'EN' : 'AR',
          style: TextStyle(
            color: _getTextColor(context),
            fontSize: 12,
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
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: _getIconButtonColor(context),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(
          themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
          color: _getTextColor(context),
          size: 20,
        ),
        onPressed: () => themeProvider.toggleTheme(),
      ),
    );
  }

  void _dismissCurrentDialog() {
    if (_currentDialog != null) {
      try {
        _navigator?.pop();
      } catch (_) {}
      _currentDialog = null;
    }
  }

  bool _isEmailLoading(AuthState state) =>
      state is AuthLoading && state.type == 'email';

  bool _isGoogleLoading(AuthState state) =>
      state is AuthLoading && state.type == 'google';

  void _showEmailVerificationErrorDialog(BuildContext context, String message) {
    _dismissCurrentDialog();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.email, color: Colors.orange),
            SizedBox(width: 10),
            Text('Email Not Verified'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height = media.size.height;
    final width = media.size.width;
    final isTablet = width > 600;
    final themeProvider = Provider.of<AppThemeProvider>(context);

    double basePadding = isTablet ? 40 : 20;
    double textFieldSpacing = isTablet ? 30 : 20;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) async {
        if (state is AuthLoading) {
          _showLoadingDialog(
            context,
            AppLocalizations.of(context)!.translate(
              state.type == 'email' ? 'signing_in' : 'connecting_google',
            ),
          );
        } else if (state is AuthError) {
          _dismissCurrentDialog();

          // SPECIAL HANDLING FOR EMAIL VERIFICATION ERRORS
          if (state.message.contains('verify your email')) {
            _showEmailVerificationErrorDialog(context, state.message);
          } else {
            _showErrorDialog(context, state.message);
          }
        } else if (state is AuthAuthenticated) {
          await _saveEmail();
          _showSuccessDialog(
            context,
            AppLocalizations.of(context)!.translate('login_success'),
          );
        }
      },
      child: Scaffold(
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: basePadding * 1.5,
                      vertical: basePadding,
                    ),
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildThemeToggleIcon(context)
                                  .animate()
                                  .scale(duration: 400.ms)
                                  .fadeIn(),
                              _buildLanguageToggleIcon(context)
                                  .animate()
                                  .scale(duration: 400.ms)
                                  .fadeIn(),
                            ],
                          ),
                          SizedBox(height: height * 0.02),
                          Image.asset(
                            'assets/images/Logo_removeback.png',
                            width: isTablet ? 160 : 120,
                            height: isTablet ? 160 : 120,
                            color: themeProvider.isDarkMode
                                ? Colors.white
                                : null,
                          ).animate().scale(duration: 500.ms).fadeIn(),
                          SizedBox(height: height * 0.015),
                          Text(
                            AppLocalizations.of(context)!.translate('tagline'),
                            style: AppStyles.bodySmall.copyWith(
                              color: _getTextColor(context),
                              fontSize: isTablet ? 18 : 14,
                              fontFamily: 'Tajawal',
                            ),
                            textAlign: TextAlign.center,
                          ).animate().fadeIn(duration: 400.ms),
                          SizedBox(height: height * 0.04),

                          // Card
                          Container(
                            padding: EdgeInsets.all(basePadding),
                            decoration: BoxDecoration(
                              color: _getCardColor(context),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            constraints: BoxConstraints(
                              maxWidth: isTablet ? 500 : double.infinity,
                            ),
                            child: Column(
                              children: [
                                CustomTextField(
                                  label: AppLocalizations.of(
                                    context,
                                  )!.translate('email'),
                                  prefixIcon: Icons.email_outlined,
                                  controller: emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return AppLocalizations.of(
                                        context,
                                      )!.translate('email_required');
                                    }
                                    if (!value.contains('@')) {
                                      return AppLocalizations.of(
                                        context,
                                      )!.translate('email_invalid');
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: textFieldSpacing),
                                CustomTextField(
                                  label: AppLocalizations.of(
                                    context,
                                  )!.translate('password'),
                                  prefixIcon: Icons.lock_outline,
                                  obscureText: _obscurePassword,
                                  controller: passwordController,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: _getHintTextColor(context),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return AppLocalizations.of(
                                        context,
                                      )!.translate('password_required');
                                    }
                                    if (value.length < 6) {
                                      return AppLocalizations.of(
                                        context,
                                      )!.translate('password_length');
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: textFieldSpacing * 1.2),

                                BlocBuilder<AuthCubit, AuthState>(
                                  builder: (context, state) {
                                    final isLoading = _isEmailLoading(state);
                                    return CustomButton(
                                      text: AppLocalizations.of(
                                        context,
                                      )!.translate('login'),
                                      onPressed: isLoading
                                          ? () {}
                                          : () {
                                        if (formKey.currentState!
                                            .validate()) {
                                          context
                                              .read<AuthCubit>()
                                              .signIn(
                                            emailController.text.trim(),
                                            passwordController.text.trim(),
                                          );
                                        }
                                      },
                                      isLoading: isLoading,
                                    ).animate().scale(duration: 400.ms).fadeIn();
                                  },
                                ),

                                // Remember me and Forgot password section
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8.0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                    children: [
                                      InkWell(
                                        borderRadius: BorderRadius.circular(6),
                                        onTap: () {
                                          setState(() {
                                            rememberMe = !rememberMe;
                                          });
                                        },
                                        child: Row(
                                          children: [
                                            Theme(
                                              data: Theme.of(context).copyWith(
                                                unselectedWidgetColor:
                                                themeProvider.isDarkMode
                                                    ? AppColors.darkText
                                                    .withOpacity(0.7)
                                                    : AppColors.accentColor
                                                    .withOpacity(0.6),
                                              ),
                                              child: Checkbox(
                                                value: rememberMe,
                                                onChanged: (value) {
                                                  setState(() {
                                                    rememberMe = value ?? false;
                                                  });
                                                },
                                                activeColor:
                                                AppColors.primaryColor,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(4),
                                                ),
                                                side: BorderSide(
                                                  color: themeProvider.isDarkMode
                                                      ? AppColors.darkText
                                                      .withOpacity(0.7)
                                                      : AppColors.accentColor
                                                      .withOpacity(0.6),
                                                ),
                                              ),
                                            ),
                                            Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.translate('remember_me'),
                                              style: AppStyles.bodySmall
                                                  .copyWith(
                                                color: _getTextColor(context),
                                                fontWeight: FontWeight.w600,
                                                fontFamily: 'Tajawal',
                                                letterSpacing: 0.3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => const ForgotPasswordScreen(),
                                            ),
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(8),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6.0,
                                            vertical: 4.0,
                                          ),
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.translate('forget_password'),
                                            style: AppStyles.bodySmall.copyWith(
                                              color: AppColors.primaryColor,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Tajawal',
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 15),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.translate('dont_have_account'),
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: _getTextColor(context),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                            const RegisterScreen(),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.translate('sign_up'),
                                        style: TextStyle(
                                          color: AppColors.primaryColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 20),

                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        color: _getTextColor(context).withOpacity(0.2),
                                        thickness: 1,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                      child: Text(
                                        AppLocalizations.of(context)!.translate('or_continue_with'),
                                        style: TextStyle(
                                          color: _getTextColor(context).withOpacity(0.6),
                                          fontSize: 12,
                                          fontFamily: 'Tajawal',
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: _getTextColor(context).withOpacity(0.2),
                                        thickness: 1,
                                      ),
                                    ),
                                  ],
                                ),


                                const SizedBox(height: 20),

                                BlocBuilder<AuthCubit, AuthState>(
                                  builder: (context, state) {
                                    final isLoading = _isGoogleLoading(state);
                                    return GestureDetector(
                                      onTap: isLoading
                                          ? null
                                          : () => context
                                          .read<AuthCubit>()
                                          .signInWithGoogle(),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                        ),
                                        child: Image.asset(
                                          "assets/images/google.png",
                                          width: 50,
                                          height: 50,
                                        ),
                                      ),
                                    ).animate().scale(duration: 400.ms).fadeIn();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // Dialogs
  void _showErrorDialog(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor =
    themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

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
        fontSize: 20,
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: 16,
      ),
    )..show();
  }

  void _showSuccessDialog(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor =
    themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.bottomSlide,
      title: AppLocalizations.of(context)!.translate('success'),
      desc: message,
      titleTextStyle: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 20,
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: 16,
      ),
    )..show();

    Future.delayed(const Duration(seconds: 2), () {
      _currentDialog?.dismiss();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  void _showLoadingDialog(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor =
    themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.scale,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: AppStyles.bodyMedium.copyWith(
                color: textColor,
                fontFamily: 'Tajawal',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      dismissOnTouchOutside: false,
      dismissOnBackKeyPress: false,
    )..show();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _navigator = Navigator.of(context, rootNavigator: true);
  }
}