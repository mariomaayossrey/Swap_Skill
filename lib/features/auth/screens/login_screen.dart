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
import 'package:swapskill/features/auth/screens/register_screen.dart';
import 'package:swapskill/features/auth/screens/splash_screen.dart';

import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../../home/screens/home_screen.dart';
import '../cubit/auth_state.dart';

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

  // Language toggle method
  void _toggleLanguage(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);

    // Show confirmation dialog
    final newLanguage = localeProvider.locale.languageCode == 'en'
        ? 'Arabic'
        : 'English';
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('change_language'),
      desc: AppLocalizations.of(context)!.translateWithParams(
        'change_language_confirm',
        {'language': newLanguage},
      ),
      btnCancelText: AppLocalizations.of(context)!.translate('cancel'),
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: AppLocalizations.of(context)!.translate('confirm'),
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: () {
        // Toggle language
        localeProvider.toggleLanguage();

        // Show success message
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
        {'language': newLanguage},
      ),
      btnOkText: AppLocalizations.of(context)!.translate('restart_app'),
      btnOkColor: AppColors.primaryColor,
      btnOkOnPress: () {
        // Restart app by navigating to splash screen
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
        onPressed: () => localeProvider.toggleLanguage(),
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
      title: AppLocalizations.of(context)!.translate('error'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('close'),
      btnOkColor: Colors.red,
      btnOkOnPress: () {
        _currentDialog = null;
      },
      onDismissCallback: (type) {
        _currentDialog = null;
      },
    )
      ..show();
  }

  void _showSuccessDialog(BuildContext context, String message) {
    _dismissCurrentDialog();
    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.bottomSlide,
      title: AppLocalizations.of(context)!.translate('success'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('continue'),
      btnOkColor: Colors.green,
      btnOkOnPress: () {
        _currentDialog = null;
        // Navigate to home screen after successful login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      },
      onDismissCallback: (type) {
        _currentDialog = null;
      },
    )
      ..show();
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
    )
      ..show();
  }

  void _showGoogleSignInDialog(BuildContext context) {
    _dismissCurrentDialog();
    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.infoReverse,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('google_sign_in'),
      desc: AppLocalizations.of(context)!.translate('google_sign_in_desc'),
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
    )
      ..show();
  }

  void _dismissCurrentDialog() {
    if (_currentDialog != null) {
      Navigator.of(context, rootNavigator: true).pop();
      _currentDialog = null;
    }
  }

  bool _isEmailLoading(AuthState state) {
    return state is AuthLoading && state.type == 'email';
  }

  bool _isGoogleLoading(AuthState state) {
    return state is AuthLoading && state.type == 'google';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // Handle loading states
        if (state is AuthLoading) {
          if (state.type == 'email') {
            _showLoadingDialog(
              context,
              AppLocalizations.of(context)!.translate('signing_in'),
            );
          } else if (state.type == 'google') {
            _showLoadingDialog(
              context,
              AppLocalizations.of(context)!.translate('connecting_google'),
            );
          }
        }
        // Handle result states
        else if (state is AuthError) {
          _showErrorDialog(context, state.message);
        } else if (state is AuthAuthenticated) {
          // Determine which success message to show based on which flow was used
          final isEmailAuth = emailController.text
              .trim()
              .isNotEmpty;
          if (isEmailAuth) {
            _showSuccessDialog(
              context,
              AppLocalizations.of(context)!.translate('login_success'),
            );
          } else {
            _showSuccessDialog(
              context,
              AppLocalizations.of(context)!.translate('google_signin_success'),
            );
          }
        }
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 20,
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Language Toggle Icon at the top
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _buildLanguageToggleIcon(
                            context,
                          ).animate().scale(duration: 400.ms).fadeIn(),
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

                      // Login Card
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: AppStyles.cardDecoration,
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
                            )
                                .animate()
                                .slideX(begin: -0.3, duration: 400.ms)
                                .fadeIn(),

                            const SizedBox(height: 20),

                            CustomTextField(
                              label: AppLocalizations.of(
                                context,
                              )!.translate('password'),
                              prefixIcon: Icons.lock_outline,
                              obscureText: true,
                              controller: passwordController,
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
                            )
                                .animate()
                                .slideX(begin: -0.3, duration: 500.ms)
                                .fadeIn(),

                            const SizedBox(height: 30),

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
                                      context.read<AuthCubit>().signIn(
                                        emailController.text.trim(),
                                        passwordController.text.trim(),
                                      );
                                    }
                                  },
                                  isLoading: isLoading,
                                ).animate().scale(duration: 400.ms).fadeIn();
                              },
                            ),

                            Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onTap: () {},
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Text(
                                    AppLocalizations.of(context)!.translate('forget_password'),
                                    style: AppStyles.bodySmall.copyWith(
                                      color: AppColors.accentColor,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Tajawal',
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                            ).animate().fadeIn(duration: 400.ms),


                            const SizedBox(height: 15),

                            // This button should never be disabled by loading states
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.translate('dont_have_account'),
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: Text(
                            AppLocalizations.of(context)!.translate('sign_up'),
                            style: const TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ).animate().scale(duration: 400.ms).fadeIn(),


                    const SizedBox(height: 20),

                            BlocBuilder<AuthCubit, AuthState>(
                              builder: (context, state) {
                                final isLoading = _isGoogleLoading(state);

                                return GestureDetector(
                                  onTap: isLoading
                                      ? null
                                      : () {
                                    _showGoogleSignInDialog(context);
                                  },
                                  child: Image.asset(
                                    "assets/images/google.png",
                                    width: 50,
                                    height: 50,
                                  ),
                                )
                                    .animate()
                                    .scale(duration: 400.ms)
                                    .fadeIn();
                              },
                            ),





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
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
