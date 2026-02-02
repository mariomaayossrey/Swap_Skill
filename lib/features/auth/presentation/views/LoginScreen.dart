import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/animation.dart';

import 'package:swapskill/features/auth/presentation/views/widgets/EmailTextField.dart';
import 'package:swapskill/features/auth/presentation/views/widgets/GoogleSignInButton.dart';
import 'package:swapskill/features/auth/presentation/views/widgets/LoginWidgets/LoginButtonRow.dart';
import 'package:swapskill/features/auth/presentation/views/widgets/LoginWidgets/LoginFormContainer.dart';
import 'package:swapskill/features/auth/presentation/views/widgets/LoginWidgets/LoginHeader.dart';
import 'package:swapskill/features/auth/presentation/views/widgets/LoginWidgets/RememberMeAndForgotPasswordRow.dart';
import 'package:swapskill/features/auth/presentation/views/widgets/LoginWidgets/SignUpSection.dart';
import 'package:swapskill/features/auth/presentation/views/widgets/OrDividerWidget.dart';
import 'package:swapskill/features/auth/presentation/views/widgets/PasswordTextField.dart';

import '../../../../BottomNavigation.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../widgets/custom_text_field.dart';

import '../cubit/AuthCubit.dart';
import '../cubit/AuthState.dart';
import 'ForgotPasswordScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  AwesomeDialog? _currentDialog;
  bool rememberMe = false;
  bool _obscurePassword = true;
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  bool _isLoadingDialogShowing = false;
  late AnimationController _animationController;
  late Animation<double> _headerAnimation;
  late Animation<double> _formSlideAnimation;
  late Animation<double> _formOpacityAnimation;
  late Animation<double> _backgroundFadeAnimation;
  late Animation<double> _signUpButtonAnimation;
  bool _keyboardVisible = false;
  double _logoSize = 120.0.sp;
  final double _maxLogoSize = 140.0.sp;
  final double _minLogoSize = 100.0.sp;
  final ValueNotifier<bool> _formValidNotifier = ValueNotifier<bool>(false);
  bool _hasSubmitted = false;
  final ScrollController _scrollController = ScrollController();
  double _keyboardPadding = 0.0;
  late Animation<double> _logoGlowAnimation;
  late double _screenHeight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _initializeAnimations();
    _loadSavedEmail();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startEntryAnimation();
    });

    _emailFocusNode.addListener(_onEmailFocusChange);
    _passwordFocusNode.addListener(_onPasswordFocusChange);

    emailController.addListener(_updateButtonState);
    passwordController.addListener(_updateButtonState);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenHeight = 1.sh;
  }

  void _initializeAnimations() {
    _backgroundFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    _headerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.1, 0.5, curve: Curves.elasticOut),
      ),
    );

    _logoGlowAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.7),
        weight: 1,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeInOut),
      ),
    );

    // استخدام SlideTransition يبدأ من 1.0 وينتهي عند 0.0
    _formSlideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
      ),
    );

    _formOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 0.9, curve: Curves.easeIn),
      ),
    );

    _signUpButtonAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animationController.dispose();
    _scrollController.dispose();
    _emailFocusNode.removeListener(_onEmailFocusChange);
    _passwordFocusNode.removeListener(_onPasswordFocusChange);
    emailController.removeListener(_updateButtonState);
    passwordController.removeListener(_updateButtonState);
    _formValidNotifier.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    final bottomInset = WidgetsBinding.instance.window.viewInsets.bottom;
    final keyboardVisible = bottomInset > 100;

    if (_keyboardVisible != keyboardVisible) {
      setState(() {
        _keyboardVisible = keyboardVisible;
        _logoSize = _keyboardVisible ? _minLogoSize : _maxLogoSize;
        _keyboardPadding = _keyboardVisible ? bottomInset : 0.0;
      });
    }
  }

  void _onEmailFocusChange() {
    setState(() {
      _emailFocusNode.hasFocus;
    });
  }

  void _onPasswordFocusChange() {
    setState(() {
      _passwordFocusNode.hasFocus;
    });
  }

  void _updateButtonState() {
    final bool isEmailValid = emailController.text.trim().isNotEmpty;
    final bool isPasswordValid = passwordController.text.trim().isNotEmpty;
    final bool isFormValid = isEmailValid && isPasswordValid;

    if (_formValidNotifier.value != isFormValid) {
      _formValidNotifier.value = isFormValid;
    }
  }

  Future<void> _startEntryAnimation() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      _animationController.forward();
    }
  }

  Future<void> _loadSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email');
    if (savedEmail != null && savedEmail.isNotEmpty) {
      if (mounted) {
        setState(() {
          emailController.text = savedEmail;
          rememberMe = true;
          _updateButtonState();
        });
      }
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

  Widget _buildLoginForm() {
    return LoginFormContainer(
      animationController: _animationController,
      formSlideAnimation: _formSlideAnimation,
      formOpacityAnimation: _formOpacityAnimation,
      isKeyboardVisible: _keyboardVisible,
      child: _buildFormContent(),
    );
  }

  Widget _buildFormContent() {
    return Form(
      key: formKey,
      autovalidateMode: _hasSubmitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EmailTextField(
              focusNode: _emailFocusNode,
              controller: emailController,
              hasSubmitted: _hasSubmitted,
              onChanged: (value) {
                if (_hasSubmitted) {
                  formKey.currentState?.validate();
                }
              },
            ),
        
            SizedBox(height: 10.h),
        
            PasswordTextField(
              focusNode: _passwordFocusNode,
              controller: passwordController,
              hasSubmitted: _hasSubmitted,
              obscureText: _obscurePassword,
              onChanged: (value) {
                if (_hasSubmitted) {
                  formKey.currentState?.validate();
                }
              },
              onToggleVisibility: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
        
            SizedBox(height: 30.h),
        
            RememberMeAndForgotPasswordRow(
              rememberMe: rememberMe,
              onRememberMeChanged: (value) {
                setState(() {
                  rememberMe = value;
                });
              },
              onForgotPasswordPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ForgotPasswordScreen(),
                  ),
                );
              },
            ),
        
            SizedBox(height: 25.h),
        
            LoginButtonRow(
              formKey: formKey,
              emailController: emailController,
              passwordController: passwordController,
              formValidNotifier: _formValidNotifier,
              hasSubmitted: _hasSubmitted,
              onHasSubmittedChanged: (value) {
                setState(() {
                  _hasSubmitted = value;
                });
              },
            ),
        
            SizedBox(height: 25.h),
        
            OrDividerWidget(),
        
            SizedBox(height: 10.h),
        
            GoogleSignInButton(),
        
            SizedBox(height: 25.h),
        
            SignUpSection(
              animationController: _animationController,
              signUpButtonAnimation: _signUpButtonAnimation,
            ),
        
            SizedBox(height: _keyboardVisible ? 20.h : 25.h),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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

          final userFriendlyMessage =
          _getUserFriendlyErrorMessage(context, state.message);

          if (state.message.toLowerCase().contains('verify your email') ||
              state.message.toLowerCase().contains('email-not-verified')) {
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
            AppLocalizations.of(context)!.translate('login_success') ??
                'Login successful!',
          );
        } else if (state is AuthUnauthenticated) {
          _isLoadingDialogShowing = false;
          await _dismissCurrentDialog();
        }
      },
      child: _buildScaffold(),
    );
  }

  Widget _buildScaffold() {
    return PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Consumer<AppThemeProvider>(
          builder: (context, themeProvider, child) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: themeProvider.isDarkMode
                    ? LinearGradient(
                  colors: [
                    Color(0xFF0A0F1C),
                    Color(0xFF1A1F2C),
                    Color(0xFF2A2F3C),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.6, 1.0],
                )
                    : LinearGradient(
                  colors: [
                    AppColors.primaryColor,
                    Color(0xFF4A8FB9),
                    AppColors.secondaryColor,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.7, 1.0],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: KeyboardListener(
                  focusNode: FocusNode(),
                  onKeyEvent: (KeyEvent event) {
                    if (event is KeyDownEvent) {
                      if (event.logicalKey == LogicalKeyboardKey.enter ||
                          event.logicalKey ==
                              LogicalKeyboardKey.numpadEnter) {
                        _handleEnterKey();
                      }
                    }
                  },
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        controller: _scrollController,
                        physics: _keyboardVisible
                            ? const ClampingScrollPhysics()
                            : null,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                                SizedBox(height: 20.h),
                                _buildHeader(),

                                if (!_keyboardVisible)
                                  Expanded(
                                    child: SizedBox(),
                                  ),

                                _buildLoginForm(),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return LoginHeader(
      animationController: _animationController,
      headerAnimation: _headerAnimation,
      backgroundFadeAnimation: _backgroundFadeAnimation,
      logoGlowAnimation: _logoGlowAnimation,
      isKeyboardVisible: _keyboardVisible,
      logoSize: _logoSize,
      minLogoSize: _minLogoSize,
      maxLogoSize: _maxLogoSize,
    );
  }

  void _handleEnterKey() {
    if (_emailFocusNode.hasFocus) {
      _passwordFocusNode.requestFocus();
    } else if (_passwordFocusNode.hasFocus) {
      _passwordFocusNode.unfocus();
      final bool isFormValid = _formValidNotifier.value;
      if (isFormValid) {
        HapticFeedback.lightImpact();
        context.read<AuthCubit>().signIn(
          emailController.text.trim(),
          passwordController.text.trim(),
        );
      }
    }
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

  String _getUserFriendlyErrorMessage(BuildContext context, String error) {
    final appLocalizations = AppLocalizations.of(context)!;
    final errorLower = error.toLowerCase();

    if (errorLower.contains('invalid-credential') ||
        errorLower.contains('wrong-password') ||
        errorLower.contains('user-not-found') ||
        errorLower.contains('the password is invalid') ||
        errorLower.contains('there is no user record')) {
      return appLocalizations.translate('invalid_credentials') ??
          'Invalid email or password';
    } else if (errorLower.contains('network') ||
        errorLower.contains('socket') ||
        errorLower.contains('timeout') ||
        errorLower.contains('connection') ||
        errorLower.contains('network request failed')) {
      return appLocalizations.translate('network_error') ??
          'Network error. Please check your connection';
    } else if (errorLower.contains('too-many-requests') ||
        errorLower.contains('too many requests') ||
        errorLower.contains('we have blocked all requests')) {
      return appLocalizations.translate('too_many_attempts') ??
          'Too many attempts. Please try again later';
    } else if (errorLower.contains('email-already-in-use') ||
        errorLower.contains('the email address is already in use')) {
      return appLocalizations.translate('email_already_used') ??
          'Email already in use';
    } else if (errorLower.contains('weak-password') ||
        errorLower.contains('password should be at least')) {
      return appLocalizations.translate('weak_password') ??
          'Password is too weak';
    } else if (errorLower.contains('user-disabled') ||
        errorLower.contains('the user account has been disabled')) {
      return appLocalizations.translate('account_disabled') ??
          'Account has been disabled';
    } else if (errorLower.contains('verify your email') ||
        errorLower.contains('email not verified') ||
        errorLower.contains('requires verification') ||
        errorLower.contains('email-not-verified')) {
      return appLocalizations.translate('email_not_verified') ??
          'Please verify your email first';
    } else if (errorLower.contains('invalid-email') ||
        errorLower.contains('the email address is badly formatted') ||
        errorLower.contains('malformed email address')) {
      return appLocalizations.translate('invalid_email_format') ??
          'Invalid email format';
    } else if (errorLower.contains('operation-not-allowed') ||
        errorLower.contains('this operation is not allowed')) {
      return appLocalizations.translate('login_error_generic') ??
          'Login failed';
    } else if (errorLower.contains('requires-recent-login') ||
        errorLower.contains('this operation is sensitive')) {
      return appLocalizations.translate('login_error_generic') ??
          'Login failed';
    } else if (errorLower.contains('provider-already-linked')) {
      return appLocalizations.translate('email_already_used') ??
          'Email already in use';
    } else if (errorLower.contains('credential-already-in-use')) {
      return appLocalizations.translate('email_already_used') ??
          'Email already in use';
    } else if (errorLower.contains('biometric')) {
      return error;
    } else {
      return appLocalizations.translate('login_error_generic') ??
          'Login failed';
    }
  }

  Future<void> _showEmailVerificationErrorDialog(
      BuildContext context, String message) async {
    await _dismissCurrentDialog();
    final userFriendlyMessage = _getUserFriendlyErrorMessage(context, message);

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('email_verification'),
      desc: userFriendlyMessage,
      btnOkText: AppLocalizations.of(context)!.translate('ok') ?? 'OK',
      btnOkOnPress: () {
        _currentDialog!.autoHide;
      },
      titleTextStyle: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.bold,
      ),
      descTextStyle: TextStyle(fontSize: 14.sp),
    )..show();
  }

  void _showErrorDialog(BuildContext context, String message) {
    final themeProvider =
    Provider.of<AppThemeProvider>(context, listen: false);
    final textColor =
    themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('error') ?? 'Error',
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('close') ?? 'Close',
      btnOkOnPress: (){
        _currentDialog!.autoHide;
      },
      btnOkColor: Colors.red,
      titleTextStyle: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 18.sp,
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: 14.sp,
      ),
    )..show();
  }

  void _showSuccessDialog(BuildContext context, String message) {
    final themeProvider =
    Provider.of<AppThemeProvider>(context, listen: false);
    final textColor =
    themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('success') ?? 'Success',
      desc: message,
      titleTextStyle: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 18.sp,
      ),
      descTextStyle: TextStyle(
        color: textColor.withOpacity(0.8),
        fontSize: 14.sp,
      ),
    )..show();

    Future.delayed(const Duration(seconds: 2), () {
      _currentDialog?.dismiss();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const BottomNavigation(initialIndex: 0),
        ),
            (route) => false,
      );
    });
  }
}