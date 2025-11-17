import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
  NavigatorState? _navigator;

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

  bool _isLoading(AuthState state) =>
      state is AuthLoading && state.type == 'register';

  void _showVerificationDialog(BuildContext context, String email) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.bottomSlide,
      title: AppLocalizations.of(context)!.translate('verify_your_email'),
      desc: AppLocalizations.of(context)!.translate('verification_email_sent'),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.email_outlined, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    email,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.translate('check_inbox_instructions'),
            style: TextStyle(
              color: textColor.withOpacity(0.8),
              fontSize: 14,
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
        fontSize: 20,
        fontFamily: 'Tajawal',
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: 16,
        fontFamily: 'Tajawal',
      ),
    )..show();
  }

  void _showErrorDialog(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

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
        fontFamily: 'Tajawal',
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: 16,
        fontFamily: 'Tajawal',
      ),
    )..show();
  }

  void _showLoadingDialog(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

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
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height = media.size.height;
    final width = media.size.width;
    final isTablet = width > 600;
    final themeProvider = Provider.of<AppThemeProvider>(context);

    double basePadding = isTablet ? 40 : 20;
    double textFieldSpacing = isTablet ? 25 : 16;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          _showLoadingDialog(context, AppLocalizations.of(context)!.translate('creating_account'));
        } else if (state is AuthEmailVerificationSent) {
          _dismissCurrentDialog();
          _showVerificationDialog(context, state.email);
        } else if (state is AuthError) {
          _dismissCurrentDialog();
          _showErrorDialog(context, state.message);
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
                      horizontal: basePadding,
                      vertical: basePadding,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Header with back button and toggles
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: _getCardColor(context).withOpacity(0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    Icons.arrow_back_rounded,
                                    color: _getTextColor(context),
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                              Row(
                                children: [
                                  _buildThemeToggleIcon(context),
                                  SizedBox(width: 10),
                                  _buildLanguageToggleIcon(context),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: height * 0.02),

                          // Logo
                          Image.asset(
                            'assets/images/Logo_removeback.png',
                            width: isTablet ? 140 : 100,
                            height: isTablet ? 140 : 100,
                            color: themeProvider.isDarkMode
                                ? Colors.white
                                : null,
                          ).animate().scale(duration: 500.ms).fadeIn(),
                          SizedBox(height: height * 0.02),

                          // Title
                          Text(
                            AppLocalizations.of(context)!.translate('create_account'),
                            style: TextStyle(
                              color: _getTextColor(context),
                              fontSize: isTablet ? 28 : 24,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Tajawal',
                            ),
                          ).animate().fadeIn(duration: 400.ms),
                          SizedBox(height: height * 0.01),

                          // Subtitle
                          Text(
                            AppLocalizations.of(context)!.translate('join_our_community'),
                            style: AppStyles.bodySmall.copyWith(
                              color: _getTextColor(context).withOpacity(0.8),
                              fontSize: isTablet ? 16 : 14,
                              fontFamily: 'Tajawal',
                            ),
                            textAlign: TextAlign.center,
                          ).animate().fadeIn(duration: 500.ms),
                          SizedBox(height: height * 0.04),

                          // Registration Card
                          Container(
                            padding: EdgeInsets.all(basePadding * 0.8),
                            decoration: BoxDecoration(
                              color: _getCardColor(context),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            constraints: BoxConstraints(
                              maxWidth: isTablet ? 500 : double.infinity,
                            ),
                            child: Column(
                              children: [
                                // Name Field
                                CustomTextField(
                                  label: AppLocalizations.of(context)!.translate('full_name'),
                                  prefixIcon: Icons.person_outline,
                                  controller: _nameController,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return AppLocalizations.of(context)!.translate('name_required');
                                    }
                                    if (value.length < 2) {
                                      return AppLocalizations.of(context)!.translate('name_length');
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: textFieldSpacing),

                                // Email Field
                                CustomTextField(
                                  label: AppLocalizations.of(context)!.translate('email'),
                                  prefixIcon: Icons.email_outlined,
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return AppLocalizations.of(context)!.translate('email_required');
                                    }
                                    if (!value.contains('@')) {
                                      return AppLocalizations.of(context)!.translate('email_invalid');
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: textFieldSpacing),

                                // Password Field
                                CustomTextField(
                                  label: AppLocalizations.of(context)!.translate('password'),
                                  prefixIcon: Icons.lock_outline,
                                  obscureText: _obscurePassword,
                                  controller: _passwordController,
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
                                      return AppLocalizations.of(context)!.translate('password_required');
                                    }
                                    if (value.length < 6) {
                                      return AppLocalizations.of(context)!.translate('password_length');
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: textFieldSpacing),

                                // Confirm Password Field
                                CustomTextField(
                                  label: AppLocalizations.of(context)!.translate('confirm_password'),
                                  prefixIcon: Icons.lock_outline,
                                  obscureText: _obscureConfirmPassword,
                                  controller: _confirmPasswordController,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscureConfirmPassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: _getHintTextColor(context),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscureConfirmPassword = !_obscureConfirmPassword;
                                      });
                                    },
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return AppLocalizations.of(context)!.translate('confirm_password_required');
                                    }
                                    if (value != _passwordController.text) {
                                      return AppLocalizations.of(context)!.translate('passwords_not_match');
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: textFieldSpacing * 1.5),

                                // Register Button
                                BlocBuilder<AuthCubit, AuthState>(
                                  builder: (context, state) {
                                    final isLoading = _isLoading(state);
                                    return CustomButton(
                                      text: AppLocalizations.of(context)!.translate('sign_up'),
                                      onPressed: isLoading
                                          ? () {}
                                          : () {
                                        if (_formKey.currentState!.validate()) {
                                          context.read<AuthCubit>().signUp(
                                            _emailController.text.trim(),
                                            _passwordController.text.trim(),
                                            _nameController.text.trim(),
                                          );
                                        }
                                      },
                                      isLoading: isLoading,
                                    ).animate().scale(duration: 400.ms).fadeIn();
                                  },
                                ),

                                SizedBox(height: 20),

                                // Already have account
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.translate('already_have_account'),
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: _getTextColor(context).withOpacity(0.8),
                                        fontFamily: 'Tajawal',
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => const LoginScreen(),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        AppLocalizations.of(context)!.translate('sign_in'),
                                        style: TextStyle(
                                          color: AppColors.primaryColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          fontFamily: 'Tajawal',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 20),

                                // Divider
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

                                SizedBox(height: 20),

                                // Google Sign In
                                BlocBuilder<AuthCubit, AuthState>(
                                  builder: (context, state) {
                                    final isLoading = state is AuthLoading && state.type == 'google';
                                    return GestureDetector(
                                      onTap: isLoading
                                          ? null
                                          : () => context.read<AuthCubit>().signInWithGoogle(),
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

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _navigator = Navigator.of(context, rootNavigator: true);
  }
}