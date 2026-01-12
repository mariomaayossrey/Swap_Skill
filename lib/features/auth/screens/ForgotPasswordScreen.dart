import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/widgets/custom_button.dart';
import 'package:swapskill/widgets/custom_text_field.dart';
import 'package:flutter/animation.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  AwesomeDialog? _currentDialog;
  final FocusNode _emailFocusNode = FocusNode();
  bool _keyboardVisible = false;
  double _keyboardPadding = 0.0;
  double _logoSize = 140.0.sp;
  final double _maxLogoSize = 160.0.sp;
  final double _minLogoSize = 100.0.sp;
  bool _showForm = false;
  bool _hasSubmitted = false;
  final GlobalKey _formContainerKey = GlobalKey();

  // Animations
  late AnimationController _animationController;
  late Animation<double> _headerAnimation;
  late Animation<double> _formSlideAnimation;
  late Animation<double> _formOpacityAnimation;
  late Animation<double> _backgroundFadeAnimation;
  late Animation<double> _logoGlowAnimation;

  Color _getTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
  }

  Color _getCardColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkCard : Colors.white;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _initializeAnimations();

    // Start animation after a small delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startEntryAnimation();
    });

    _emailFocusNode.addListener(_onEmailFocusChange);

    // Auto-focus email field
    Future.delayed(300.ms, () {
      if (mounted && _emailFocusNode.hasFocus) {
        _emailFocusNode.requestFocus();
      }
    });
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

    // Logo glow animation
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

    // Form slides up from bottom of screen (100% height to 0%)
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
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewInsets = MediaQuery.of(context).viewInsets;
      final keyboardVisible = viewInsets.bottom > 100;
      if (_keyboardVisible != keyboardVisible) {
        setState(() {
          _keyboardVisible = keyboardVisible;
          _logoSize = _keyboardVisible ? _minLogoSize : _maxLogoSize;
          _keyboardPadding = _keyboardVisible ? viewInsets.bottom : 0.0;
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animationController.dispose();
    _emailFocusNode.removeListener(_onEmailFocusChange);
    _emailController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 100;
    if (_keyboardVisible != keyboardVisible) {
      final viewInsets = MediaQuery.of(context).viewInsets;
      setState(() {
        _keyboardVisible = keyboardVisible;
        _logoSize = _keyboardVisible ? _minLogoSize : _maxLogoSize;
        _keyboardPadding = _keyboardVisible ? viewInsets.bottom : 0.0;
      });
    }
  }

  void _onEmailFocusChange() {
    setState(() {});
  }

  Future<void> _startEntryAnimation() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      setState(() {
        _showForm = true;
      });
      _animationController.forward();
    }
  }

  void _resetPassword() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(
          email: _emailController.text.trim(),
        );

        setState(() {
          _isLoading = false;
        });

        _showSuccessDialog(
          context,
          AppLocalizations.of(context)!.translate('reset_link_sent'),
        );

        // Navigate back after success
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pop(context);
        });

      } on FirebaseAuthException catch (e) {
        setState(() {
          _isLoading = false;
        });

        String title = '';
        String message = '';
        DialogType dialogType = DialogType.error;

        if (e.code == 'user-not-found') {
          title = AppLocalizations.of(context)!.translate('email_not_found');
          message = AppLocalizations.of(context)!.translate('email_not_found');
        } else if (e.code == 'invalid-email') {
          title = AppLocalizations.of(context)!.translate('email_invalid');
          message = AppLocalizations.of(context)!.translate('email_invalid');
        } else if (e.code == 'network-request-failed') {
          title = AppLocalizations.of(context)!.translate('network_error');
          message = AppLocalizations.of(context)!.translate('network_error');
        } else if (e.code == 'too-many-requests') {
          title = AppLocalizations.of(context)!.translate('too_many_attempts');
          message = AppLocalizations.of(context)!.translate('too_many_attempts');
        } else {
          title = AppLocalizations.of(context)!.translate('error');
          message = e.message ?? AppLocalizations.of(context)!.translate('something_went_wrong');
        }

        _showErrorDialog(context, message);

      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        _showErrorDialog(
          context,
          AppLocalizations.of(context)!.translate('something_went_wrong'),
        );
      }
    } else {
      setState(() {
        _hasSubmitted = true;
      });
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

  void _showSuccessDialog(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('success'),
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
  }

  void _showErrorDialog(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('error'),
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('close'),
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

  Widget _buildHeader(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final headerValue = _headerAnimation.value;
        final fadeValue = _backgroundFadeAnimation.value;
        final glowValue = _logoGlowAnimation.value;

        final safeFadeOpacity = fadeValue.clamp(0.0, 1.0);
        final safeHeaderOpacity = headerValue.clamp(0.0, 1.0);
        final safeGlowValue = glowValue.clamp(0.0, 1.0);

        return Transform.translate(
          offset: Offset(0, 30.h * (1 - headerValue)),
          child: Opacity(
            opacity: safeFadeOpacity,
            child: Transform.scale(
              scale: 0.95 + (headerValue * 0.05),
              child: Opacity(
                opacity: safeHeaderOpacity,
                child: Column(
                  children: [
                    // Floating controls at top
                    SlideInRow(
                      delay: 100,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildBackButton(context),
                            _buildLanguageToggle(context),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 30.h),

                    // Main logo with enhanced effects
                    Transform.translate(
                      offset: Offset(0, -20.h * (1 - headerValue)),
                      child: Consumer<AppThemeProvider>(
                        builder: (context, themeProvider, child) {
                          return PremiumLogoContainer(
                            isKeyboardVisible: _keyboardVisible,
                            logoSize: _logoSize,
                            themeProvider: themeProvider,
                            glowIntensity: safeGlowValue,
                          );
                        },
                      ),
                    ),

                    SizedBox(height: 10.h),

                    // Title
                    FadeIn(
                      delay: 600,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40.w),
                        child: Consumer<AppThemeProvider>(
                          builder: (context, themeProvider, child) {
                            return Column(
                              children: [
                                Text(
                                  AppLocalizations.of(context)!.translate('forget_password'),
                                  style: TextStyle(
                                    fontSize: 25.sp,
                                    fontWeight: FontWeight.w800,
                                    color: themeProvider.isDarkMode
                                        ? Colors.white
                                        : Colors.white,
                                    fontFamily: 'Tajawal',
                                    letterSpacing: 0.5,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 10.r,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  AppLocalizations.of(context)!.translate('reset_password_description'),
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: themeProvider.isDarkMode
                                        ? Colors.white.withOpacity(0.9)
                                        : Colors.white.withOpacity(0.9),
                                    fontFamily: 'Tajawal',
                                    letterSpacing: 0.3,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return Consumer<AppThemeProvider>(
      builder: (context, themeProvider, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 50.w,
          height: 50.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: themeProvider.isDarkMode
                  ? [
                Colors.black.withOpacity(0.4),
                Colors.black.withOpacity(0.6),
              ]
                  : [
                Colors.white.withOpacity(0.2),
                Colors.white.withOpacity(0.4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 15.r,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.1),
                blurRadius: 5.r,
                offset: const Offset(-2, -2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              borderRadius: BorderRadius.circular(30.r),
              onTap: () => Navigator.pop(context),
              splashColor: Colors.white.withOpacity(0.2),
              highlightColor: Colors.white.withOpacity(0.1),
              child: Icon(
                Icons.arrow_back_rounded,
                size: 22.sp,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageToggle(BuildContext context) {
    return Consumer2<LocaleProvider, AppThemeProvider>(
      builder: (context, localeProvider, themeProvider, child) {
        final isArabic = localeProvider.locale.languageCode == 'ar';

        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 50.w,
          height: 50.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: themeProvider.isDarkMode
                  ? [
                Colors.black.withOpacity(0.4),
                Colors.black.withOpacity(0.6),
              ]
                  : [
                Colors.white.withOpacity(0.2),
                Colors.white.withOpacity(0.4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 15.r,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.1),
                blurRadius: 5.r,
                offset: const Offset(-2, -2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              borderRadius: BorderRadius.circular(30.r),
              onTap: () => localeProvider.toggleLanguage(),
              splashColor: Colors.white.withOpacity(0.2),
              highlightColor: Colors.white.withOpacity(0.1),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                transitionBuilder: (child, animation) {
                  return RotationTransition(
                    turns: Tween<double>(begin: 0.5, end: 1.0).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutBack,
                      ),
                    ),
                    child: ScaleTransition(
                      scale: animation,
                      child: child,
                    ),
                  );
                },
                child: Text(
                  isArabic ? 'EN' : 'AR',
                  key: ValueKey(isArabic ? 'en' : 'ar'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Tajawal',
                    letterSpacing: 1.5,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 5.r,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildForgotPasswordForm(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final slideValue = _formSlideAnimation.value;
        final opacityValue = _formOpacityAnimation.value;

        final safeSlideValue = slideValue.clamp(0.0, 1.0);
        final safeOpacityValue = opacityValue.clamp(0.0, 1.0);

        final translateY = 1.sh * safeSlideValue;

        return Transform.translate(
          offset: Offset(0, translateY),
          child: Opacity(
            opacity: safeOpacityValue,
            child: child,
          ),
        );
      },
      child: Consumer<AppThemeProvider>(
        builder: (context, themeProvider, child) {
          return Container(
            key: _formContainerKey,
            decoration: BoxDecoration(
              color: themeProvider.isDarkMode
                  ? AppColors.darkSurface
                  : Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(40.r),
              ),
              boxShadow: [
                BoxShadow(
                  color: themeProvider.isDarkMode
                      ? Colors.black.withOpacity(0.8)
                      : Colors.black.withOpacity(0.2),
                  blurRadius: 50.r,
                  offset: const Offset(0, -20),
                  spreadRadius: -15,
                ),
                BoxShadow(
                  color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                      .withOpacity(themeProvider.isDarkMode ? 0.1 : 0.08),
                  blurRadius: 30.r,
                  spreadRadius: 2.r,
                ),
              ],
            ),
            constraints: BoxConstraints(
              maxHeight: 0.55.sh,
              minHeight: 0.48.sh,
            ),
            padding: EdgeInsets.only(
              left: 24.w,
              right: 24.w,
              top: 28.h,
              bottom: 28.h + _keyboardPadding,
            ),
            child: _buildFormContent(context, themeProvider),
          );
        },
      ),
    );
  }

  Widget _buildFormContent(BuildContext context, AppThemeProvider themeProvider) {
    return Form(
      key: _formKey,
      autovalidateMode: _hasSubmitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SlideIn(
              delay: 100,
              child: Focus(
                focusNode: _emailFocusNode,
                child: CustomTextField(
                  label: AppLocalizations.of(context)!.translate('email'),
                  prefixIcon: Icons.email_outlined,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (!_hasSubmitted) return null;
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)!.translate('email_required');
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return AppLocalizations.of(context)!.translate('invalid_email_format');
                    }
                    return null;
                  },
                  onChanged: (value) {
                    if (_hasSubmitted) {
                      _formKey.currentState?.validate();
                    }
                  },
                ),
              ),
            ),

            SizedBox(height: 40.h),

            SlideIn(
              delay: 200,
              child: MouseRegion(
                cursor: _isLoading ? SystemMouseCursors.wait : SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: _isLoading ? null : _resetPassword,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    height: 56.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18.r),
                      gradient: LinearGradient(
                        colors: _isLoading
                            ? [
                          Colors.grey.shade400,
                          Colors.grey.shade500,
                        ]
                            : [
                          themeProvider.isDarkMode ? Color(0xFF0A1929) : AppColors.primaryColor,
                          themeProvider.isDarkMode ? AppColors.darkBackground : Color(0xFF5A9BC6),
                          themeProvider.isDarkMode ? AppColors.darkSurface : AppColors.secondaryColor,
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        stops: !_isLoading ? [0.0, 0.5, 1.0] : null,
                      ),
                      boxShadow: [
                        if (!_isLoading)
                          BoxShadow(
                            color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                                .withOpacity(0.5),
                            blurRadius: 20.r,
                            offset: const Offset(0, 10),
                            spreadRadius: 2.r,
                          ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        if (!_isLoading)
                          const Positioned.fill(
                            child: ShimmerOverlay(),
                          ),

                        Center(
                          child: _isLoading
                              ? SizedBox(
                            width: 26.w,
                            height: 26.h,
                            child: CircularProgressIndicator(
                              strokeWidth: 3.0,
                              valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                              : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.translate('reset_password'),
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.8,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 4.r,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 20.sp,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 25.h),

            FadeIn(
              delay: 300,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: Colors.transparent,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.translate('remember_password'),
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: _getTextColor(context).withOpacity(0.7),
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back_rounded,
                              color: AppColors.primaryColor.withOpacity(0.9),
                              size: 14.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              AppLocalizations.of(context)!.translate('back_to_login'),
                              style: TextStyle(
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.sp,
                                fontFamily: 'Tajawal',
                                decoration: TextDecoration.underline,
                                decorationThickness: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 25.h + _keyboardPadding),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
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
                          event.logicalKey == LogicalKeyboardKey.numpadEnter) {
                        if (_emailFocusNode.hasFocus) {
                          _emailFocusNode.unfocus();
                          _resetPassword();
                        }
                      }
                    }
                  },
                  child: Stack(
                    children: [
                      // Floating particles background
                      if (!_keyboardVisible)
                        Positioned.fill(
                          child: AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              return Opacity(
                                opacity: _backgroundFadeAnimation.value,
                                child: CustomPaint(
                                  painter: ParticlePainter(
                                    animationValue: _animationController.value,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                      // Background content with header
                      Positioned.fill(
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: SizedBox(
                            height: 1.sh,
                            child: Column(
                              children: [
                                Expanded(
                                  child: _buildHeader(context),
                                ),
                                SizedBox(height: 20.h),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Form positioned at bottom
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _buildForgotPasswordForm(context),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Copy the same helper classes from login screen:

// Premium Logo Container with Enhanced Effects
class PremiumLogoContainer extends StatelessWidget {
  final bool isKeyboardVisible;
  final double logoSize;
  final AppThemeProvider themeProvider;
  final double glowIntensity;

  const PremiumLogoContainer({
    Key? key,
    required this.isKeyboardVisible,
    required this.logoSize,
    required this.themeProvider,
    required this.glowIntensity,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Adjust size based on keyboard visibility
    final displayLogoSize = isKeyboardVisible ? logoSize * 0.9 : logoSize;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glowing ring
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: displayLogoSize * 1.4,
          height: displayLogoSize * 1.4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                    .withOpacity(0.3 * glowIntensity),
                Colors.transparent,
              ],
              stops: [0.1, 0.9],
            ),
          ),
        ),

        // Pulsating glow effect
        AnimatedContainer(
          duration: const Duration(milliseconds: 1500),
          width: displayLogoSize * 1.2,
          height: displayLogoSize * 1.2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                    .withOpacity(0.2 * glowIntensity),
                Colors.transparent,
              ],
              stops: [0.2, 0.8],
            ),
          ),
        ),

        // Main logo container
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: displayLogoSize,
          height: displayLogoSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                    .withOpacity(0.6),
                (themeProvider.isDarkMode ? AppColors.darkSecondaryColor : AppColors.secondaryColor)
                    .withOpacity(0.6),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              // Outer shadow with glow
              BoxShadow(
                color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                    .withOpacity(0.4),
                blurRadius: 40.r,
                spreadRadius: 5.r,
              ),
              // Inner shadow for depth
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 20.r,
                spreadRadius: -10.r,
                offset: const Offset(5, 5),
              ),
              // Top light reflection
              BoxShadow(
                color: Colors.white.withOpacity(0.15),
                blurRadius: 15.r,
                spreadRadius: -5.r,
                offset: const Offset(-3, -3),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: displayLogoSize * 0.9,
              height: displayLogoSize * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
                gradient: themeProvider.isDarkMode
                    ? LinearGradient(
                  colors: [
                    AppColors.darkCard,
                    AppColors.darkSurface,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
                    : LinearGradient(
                  colors: [
                    Colors.white,
                    Colors.grey.shade50,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 25.r,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.2),
                    blurRadius: 15.r,
                    spreadRadius: -5.r,
                    offset: const Offset(-5, -5),
                  ),
                ],
                border: Border.all(
                  color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                      .withOpacity(0.3),
                  width: 3.r,
                ),
              ),
              child: Center(
                child: Container(
                  width: displayLogoSize * 0.75,
                  height: displayLogoSize * 0.75,
                  padding: EdgeInsets.all(displayLogoSize * 0.15),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                  ),
                  child: Icon(
                    Icons.lock_reset_rounded,
                    color: themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor,
                    size: displayLogoSize * 0.35,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Particle Background Painter
class ParticlePainter extends CustomPainter {
  final double animationValue;

  ParticlePainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    // Draw particles
    for (int i = 0; i < 20; i++) {
      final x = (size.width * 0.3 + i * 40 + animationValue * 100) % size.width;
      final y = (size.height * 0.2 + i * 30 + animationValue * 80) % size.height;
      final radius = 1.0 + (i % 3).toDouble();

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Helper Animation Widgets
class GradientText extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Gradient? gradient;

  const GradientText({
    Key? key,
    required this.text,
    this.fontSize = 22,
    this.fontWeight = FontWeight.w700,
    this.gradient,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) {
        return (gradient ??
            LinearGradient(
              colors: [
                AppColors.primaryColor,
                AppColors.secondaryColor,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ))
            .createShader(bounds);
      },
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize.sp,
          fontWeight: fontWeight,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class ShimmerOverlay extends StatefulWidget {
  const ShimmerOverlay({Key? key}) : super(key: key);

  @override
  State<ShimmerOverlay> createState() => _ShimmerOverlayState();
}

class _ShimmerOverlayState extends State<ShimmerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final shimmerValue = _controller.value.clamp(0.0, 1.0);
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.3),
                Colors.white.withOpacity(0.1),
              ],
              stops: [
                shimmerValue - 0.5,
                shimmerValue,
                shimmerValue + 0.5,
              ].map((e) => e.clamp(0.0, 1.0)).toList(),
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        );
      },
    );
  }
}

class SlideIn extends StatelessWidget {
  final Widget child;
  final int delay;

  const SlideIn({Key? key, required this.child, this.delay = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 500 + delay),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        final safeValue = value.clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(0, 25.h * (1 - value)),
          child: Opacity(
            opacity: safeValue,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class SlideInRow extends StatelessWidget {
  final Widget child;
  final int delay;

  const SlideInRow({Key? key, required this.child, this.delay = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOutBack,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        final safeValue = value.clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(50.w * (1 - value), 0),
          child: Opacity(
            opacity: safeValue,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class FadeIn extends StatelessWidget {
  final Widget child;
  final int delay;

  const FadeIn({Key? key, required this.child, this.delay = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 800 + delay),
      curve: Curves.easeIn,
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, value, child) {
        final safeValue = value.clamp(0.0, 1.0);
        return Opacity(
          opacity: safeValue,
          child: child,
        );
      },
      child: child,
    );
  }
}