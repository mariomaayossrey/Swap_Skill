import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:flutter/animation.dart';

import '../../../widgets/custom_text_field.dart';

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
  bool _hasSubmitted = false;
  final ScrollController _scrollController = ScrollController();
  double _keyboardPadding = 0.0;
  bool _isScrollingToField = false;
  late double _screenHeight;
  late double _screenWidth;

  // Animations
  late AnimationController _animationController;
  late Animation<double> _headerAnimation;
  late Animation<double> _formSlideAnimation;
  late Animation<double> _formOpacityAnimation;
  late Animation<double> _backgroundFadeAnimation;

  Color _getTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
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

    // Initialize animations
    _initializeAnimations();

    // Start animation after a small delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startEntryAnimation();
    });

    _emailFocusNode.addListener(() => _onFocusChange(_emailFocusNode));

    // Auto-focus email field
    Future.delayed(300.ms, () {
      if (mounted && !_emailFocusNode.hasFocus) {
        _emailFocusNode.requestFocus();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenHeight = 1.sh;
    _screenWidth = 1.sw;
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
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animationController.dispose();
    _scrollController.dispose();
    _emailFocusNode.removeListener(() => _onFocusChange(_emailFocusNode));
    _emailController.dispose();
    _emailFocusNode.dispose();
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
        _keyboardPadding = _keyboardVisible ? bottomInset : 0.0;
      });
    }
  }

  void _onFocusChange(FocusNode focusNode) {
    if (focusNode.hasFocus) {
      _scrollToField(focusNode);
    }
  }

  void _scrollToField(FocusNode focusNode) {
    if (_isScrollingToField) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !focusNode.hasFocus) return;

      double requiredScroll = 0;

      if (focusNode == _emailFocusNode) {
        requiredScroll = _screenHeight * 0.15;
      }

      if (requiredScroll > 0 && requiredScroll > _scrollController.offset) {
        _isScrollingToField = true;
        _scrollController.animateTo(
          requiredScroll,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        ).then((_) {
          _isScrollingToField = false;
        });
      }
    });
  }

  Future<void> _startEntryAnimation() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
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

        final safeFadeOpacity = fadeValue.clamp(0.0, 1.0);
        final safeHeaderOpacity = headerValue.clamp(0.0, 1.0);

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
                    SizedBox(height: 70.h),

                    // Icon with premium styling
                    Transform.translate(
                      offset: Offset(0, -10.h * (1 - headerValue)),
                      child: Consumer<AppThemeProvider>(
                        builder: (context, themeProvider, child) {
                          return Container(
                            width: 120.w,
                            height: 120.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  themeProvider.isDarkMode
                                      ? AppColors.darkPrimaryColor
                                      : AppColors.primaryColor,
                                  themeProvider.isDarkMode
                                      ? AppColors.darkSecondaryColor
                                      : AppColors.secondaryColor,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (themeProvider.isDarkMode
                                      ? AppColors.darkPrimaryColor
                                      : AppColors.primaryColor)
                                      .withOpacity(0.4),
                                  blurRadius: 30.r,
                                  spreadRadius: 3.r,
                                ),
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 15.r,
                                  spreadRadius: -8.r,
                                  offset: const Offset(3, 3),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Container(
                                width: 100.w,
                                height: 100.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: themeProvider.isDarkMode
                                      ? AppColors.darkCard
                                      : Colors.white,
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
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 20.r,
                                      offset: const Offset(0, 5),
                                    ),
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.15),
                                      blurRadius: 10.r,
                                      spreadRadius: -3.r,
                                      offset: const Offset(-3, -3),
                                    ),
                                  ],
                                  border: Border.all(
                                    color: (themeProvider.isDarkMode
                                        ? AppColors.darkPrimaryColor
                                        : AppColors.primaryColor)
                                        .withOpacity(0.2),
                                    width: 2.r,
                                  ),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.lock_reset_rounded,
                                    size: 45.sp,
                                    color: themeProvider.isDarkMode
                                        ? AppColors.darkPrimaryColor
                                        : AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Title
                    FadeIn(
                      delay: 600,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 10.h),
                        child: Consumer<AppThemeProvider>(
                          builder: (context, themeProvider, child) {
                            return Column(
                              children: [
                                Text(
                                  AppLocalizations.of(context)!.translate('forget_password'),
                                  style: TextStyle(
                                    fontSize: 28.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    fontFamily: 'Tajawal',
                                    letterSpacing: 0.5,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 15.r,
                                        offset: const Offset(0, 3),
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
                                    color: Colors.white.withOpacity(0.85),
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Tajawal',
                                    letterSpacing: 0.3,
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

  Widget _buildForgotPasswordForm(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final slideValue = _formSlideAnimation.value;
        final opacityValue = _formOpacityAnimation.value;

        final safeSlideValue = slideValue.clamp(0.0, 1.0);
        final safeOpacityValue = opacityValue.clamp(0.0, 1.0);

        final translateY = _screenHeight * safeSlideValue;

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
            padding: EdgeInsets.only(
              left: 24.w,
              right: 24.w,
              top: 28.h,
              bottom: 28.h + (_keyboardVisible ? 20.h : 0),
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
                textInputAction: TextInputAction.done,
              ),
            ),
          ),

          SizedBox(height: 40.h),

          // RESET PASSWORD BUTTON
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
                        themeProvider.isDarkMode ? Color(0xFF1E2F3C) : Color(0xFF5A9BC6),
                        themeProvider.isDarkMode ? Color(0xFF2A3F54) : AppColors.secondaryColor,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      if (!_isLoading)
                        BoxShadow(
                          color: (themeProvider.isDarkMode
                              ? AppColors.darkPrimaryColor.withOpacity(0.5)
                              : AppColors.primaryColor.withOpacity(0.5)),
                          blurRadius: 15.r,
                          offset: const Offset(0, 8),
                          spreadRadius: 1.r,
                        ),
                    ],
                  ),
                  child: Center(
                    child: _isLoading
                        ? SizedBox(
                      width: 26.w,
                      height: 26.h,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.0,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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
                      SizedBox(height: 6.h),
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

          SizedBox(height: _keyboardVisible ? 20.h : 25.h),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                          event.logicalKey == LogicalKeyboardKey.numpadEnter) {
                        if (_emailFocusNode.hasFocus) {
                          _emailFocusNode.unfocus();
                          _resetPassword();
                        }
                      }
                    }
                  },
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        controller: _scrollController,
                        physics: _keyboardVisible
                            ? const ClampingScrollPhysics()
                            : const NeverScrollableScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                                SizedBox(height: 20.h),
                                _buildHeader(context),

                                // Spacer to push form to bottom when no keyboard
                                if (!_keyboardVisible)
                                  Expanded(
                                    child: SizedBox(),
                                  ),

                                // Form at the bottom
                                _buildForgotPasswordForm(context),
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
}

// Helper Animation Widgets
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
          offset: Offset(0, 20.h * (1 - value)),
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