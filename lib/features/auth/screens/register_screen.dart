import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/strings.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/helpers/validators.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/screens/splash_screen.dart';

import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../../profile/screens/profile_screen.dart';
import '../cubit/auth_state.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  AwesomeDialog? _currentDialog;

  // Language toggle method
  void _toggleLanguage(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);

    final newLanguage = localeProvider.locale.languageCode == 'en' ? 'Arabic' : 'English';
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('change_language'),
      desc: AppLocalizations.of(context)!.translateWithParams(
          'change_language_confirm',
          {'language': newLanguage}
      ),
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('confirm'),
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: () {
        localeProvider.toggleLanguage();
        _showLanguageChangeSuccess(context, newLanguage);
      },
    ).show();
  }

  void _showLanguageChangeSuccess(BuildContext context, String newLanguage) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('language_changed'),
      desc: AppLocalizations.of(context)!.translateWithParams(
          'language_changed_desc',
          {'language': newLanguage}
      ),
      btnOkText: AppLocalizations.of(context)!.translate('restart_app'),
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const SplashScreen()),
              (route) => false,
        );
      },
    ).show();
  }

  // Build language toggle icon
  Widget _buildLanguageToggleIcon(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isArabic = localeProvider.locale.languageCode == 'ar';

    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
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
        icon: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isArabic ? 'EN' : 'AR',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
        onPressed: () => _toggleLanguage(context),
        tooltip: isArabic
            ? AppLocalizations.of(context)!.translate('switch_to_english')
            : AppLocalizations.of(context)!.translate('switch_to_arabic'),
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    _dismissCurrentDialog();
    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.bottomSlide,
      title: AppLocalizations.of(context)!.translate('registration_failed'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('try_again'),
      btnOkColor: Colors.red,
      btnOkOnPress: () {
        _currentDialog = null;
      },
      onDismissCallback: (type) {
        _currentDialog = null;
      },
    )..show();
  }

  void _showSuccessDialog(BuildContext context, String message) {
    _dismissCurrentDialog();
    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.bottomSlide,
      title: AppLocalizations.of(context)!.translate('welcome_to_swapskill'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('get_started'),
      btnOkColor: Colors.green,
      btnOkOnPress: () {
        _currentDialog = null;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
      },
      onDismissCallback: (type) {
        _currentDialog = null;
      },
    )..show();
  }

  void _showLoadingDialog(BuildContext context, String message) {
    _dismissCurrentDialog();
    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.noHeader,
      animType: AnimType.scale,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: AppStyles.bodyMedium.copyWith(
                color: Colors.grey.shade700,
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

  void _showGoogleSignUpDialog(BuildContext context) {
    _dismissCurrentDialog();
    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.infoReverse,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('google_sign_up'),
      desc: AppLocalizations.of(context)!.translate('google_sign_up_desc'),
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {
        _currentDialog = null;
      },
      btnOkText: AppLocalizations.of(context)!.translate('continue'),
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: () {
        _currentDialog = null;
        context.read<AuthCubit>().signInWithGoogle();
      },
      onDismissCallback: (type) {
        _currentDialog = null;
      },
    )..show();
  }

  void _showPasswordMismatchDialog(BuildContext context) {
    _dismissCurrentDialog();
    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('password_mismatch'),
      desc: AppLocalizations.of(context)!.translate('password_mismatch_desc'),
      btnOkText: AppLocalizations.of(context)!.translate('okay'),
      btnOkColor: Colors.orange,
      btnOkOnPress: () {
        _currentDialog = null;
      },
      onDismissCallback: (type) {
        _currentDialog = null;
      },
    )..show();
  }

  void _showValidationSuccessDialog(BuildContext context) {
    _dismissCurrentDialog();
    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('almost_there'),
      desc: AppLocalizations.of(context)!.translate('validation_success_desc'),
      btnCancelText: AppLocalizations.of(context)!.translate('review'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {
        _currentDialog = null;
      },
      btnOkText: AppLocalizations.of(context)!.translate('create_account'),
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: () {
        _currentDialog = null;
        context.read<AuthCubit>().signUp(
          emailController.text.trim(),
          passwordController.text.trim(),
          nameController.text.trim(),
        );
      },
      onDismissCallback: (type) {
        _currentDialog = null;
      },
    )..show();
  }

  void _dismissCurrentDialog() {
    if (_currentDialog != null) {
      try {
        if (Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).pop();
        }
      } catch (e) {
        // Ignore errors if dialog is already dismissed
      }
      _currentDialog = null;
    }
  }

  bool _isEmailLoading(AuthState state) {
    return state is AuthLoading && state.type == 'register';
  }

  bool _isGoogleLoading(AuthState state) {
    return state is AuthLoading && state.type == 'google';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        print('Auth State Changed: $state');

        if (state is AuthLoading) {
          if (state.type == 'register') {
            _showLoadingDialog(context, AppLocalizations.of(context)!.translate('creating_account'));
          } else if (state.type == 'google') {
            _showLoadingDialog(context, AppLocalizations.of(context)!.translate('connecting_google'));
          }
        }
        else if (state is AuthError) {
          _dismissCurrentDialog();
          _showErrorDialog(context, state.message);
        } else if (state is AuthAuthenticated) {
          _dismissCurrentDialog();
          final isEmailRegistration = nameController.text.trim().isNotEmpty;
          if (isEmailRegistration) {
            _showSuccessDialog(context, AppLocalizations.of(context)!.translate('registration_success'));
          } else {
            _showSuccessDialog(context, AppLocalizations.of(context)!.translate('google_signup_success'));
          }
        }
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primaryColor, AppColors.secondaryColor],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Language Toggle Icon at the top
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _buildLanguageToggleIcon(context).animate().scale(duration: 400.ms).fadeIn(),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Logo
                      Image.asset(
                        'assets/images/Logo_removeback.png',
                        width: 120,
                        height: 120,
                      ).animate().scale(duration: 500.ms).fadeIn(),

                      const SizedBox(height: 10),

                      Text(
                        AppLocalizations.of(context)!.translate('tagline'),
                        style: AppStyles.bodySmall.copyWith(
                          color: AppColors.darkBlue,
                          fontFamily: 'Tajawal',
                        ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(duration: 400.ms),

                      const SizedBox(height: 30),

                      // Register Card
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: AppStyles.cardDecoration,
                        child: Column(
                          children: [
                            CustomTextField(
                              label: AppLocalizations.of(context)!.translate('full_name'),
                              prefixIcon: Icons.person,
                              controller: nameController,
                              validator: Validators.validateName,
                            ).animate().slideX(begin: -0.3, duration: 400.ms).fadeIn(),

                            const SizedBox(height: 20),

                            CustomTextField(
                              label: AppLocalizations.of(context)!.translate('email'),
                              prefixIcon: Icons.email,
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              validator: Validators.validateEmail,
                            ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(),

                            const SizedBox(height: 20),

                            CustomTextField(
                              label: AppLocalizations.of(context)!.translate('password'),
                              prefixIcon: Icons.lock,
                              obscureText: true,
                              controller: passwordController,
                              validator: Validators.validatePassword,
                            ).animate().slideX(begin: -0.3, duration: 600.ms).fadeIn(),

                            const SizedBox(height: 20),

                            CustomTextField(
                              label: AppLocalizations.of(context)!.translate('confirm_password'),
                              prefixIcon: Icons.lock_outline,
                              obscureText: true,
                              controller: confirmPasswordController,
                              validator: (value) => Validators.validateConfirmPassword(
                                value,
                                passwordController.text,
                              ),
                            ).animate().slideX(begin: -0.3, duration: 700.ms).fadeIn(),

                            const SizedBox(height: 30),

                            BlocBuilder<AuthCubit, AuthState>(
                              builder: (context, state) {
                                final isLoading = _isEmailLoading(state);
                                return CustomButton(
                                  text: AppLocalizations.of(context)!.translate('register'),
                                  onPressed: isLoading
                                      ? (){}
                                      : () {
                                    if (formKey.currentState!.validate()) {
                                      if (passwordController.text != confirmPasswordController.text) {
                                        _showPasswordMismatchDialog(context);
                                      } else {
                                        _showValidationSuccessDialog(context);
                                      }
                                    }
                                  },
                                  isLoading: isLoading,
                                ).animate().scale(duration: 400.ms).fadeIn();
                              },
                            ),

                            const SizedBox(height: 15),

                            // Google Sign Up Button
                            BlocBuilder<AuthCubit, AuthState>(
                              builder: (context, state) {
                                final isLoading = _isGoogleLoading(state);
                                return CustomButton(
                                  text: AppLocalizations.of(context)!.translate('sign_up_google'),
                                  onPressed: isLoading
                                      ? (){}
                                      : () {
                                    _showGoogleSignUpDialog(context);
                                  },
                                  isLoading: isLoading,
                                  isOutlined: true,
                                  icon: Icons.g_mobiledata,
                                ).animate().scale(duration: 400.ms).fadeIn();
                              },
                            ),

                            const SizedBox(height: 20),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  AppLocalizations.of(context)!.translate('already_have_account'),
                                  style: AppStyles.bodySmall.copyWith(
                                    color: AppColors.white,
                                    fontFamily: 'Tajawal',
                                  ),
                                ),
                                const SizedBox(width: 5),
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Text(
                                    AppLocalizations.of(context)!.translate('login'),
                                    style: AppStyles.bodySmall.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Tajawal',
                                    ),
                                  ),
                                ),
                              ],
                            ).animate().fadeIn(duration: 400.ms),
                          ],
                        ),
                      ).animate().slideY(begin: 0.3, duration: 600.ms).fadeIn(),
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

  @override
  void dispose() {
    _dismissCurrentDialog();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}