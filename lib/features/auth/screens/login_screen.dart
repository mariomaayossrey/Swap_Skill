import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/screens/register_screen.dart';
import 'package:flutter/animation.dart';
import '../../../BottomNavigation.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../widgets/custom_text_field.dart';
import '../cubit/auth_state.dart';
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
  double _logoSize = 120.0.sp; // Reduced logo size
  bool _isPasswordFocused = false;
  bool _isEmailFocused = false;
  Color _emailIconColor = Colors.grey;
  Color _passwordIconColor = Colors.grey;
  final double _maxLogoSize = 140.0.sp; // Reduced max size
  final double _minLogoSize = 100.0.sp; // Reduced min size
  final ValueNotifier<bool> _formValidNotifier = ValueNotifier<bool>(false);
  bool _showValidationErrors = false;
  bool _showForm = false;
  bool _hasSubmitted = false;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _formKey = GlobalKey();
  double _keyboardPadding = 0.0;
  late Animation<double> _logoGlowAnimation;
  double _scrollOffset = 0.0;
  bool _isScrollingToField = false;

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
    _initializeAnimations(); // Moved this up before _loadSavedEmail

    _loadSavedEmail();
    // Start animation after a small delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startEntryAnimation();
    });

    _emailFocusNode.addListener(_onEmailFocusChange);
    _passwordFocusNode.addListener(_onPasswordFocusChange);

    // Listen to text changes to update button state
    emailController.addListener(_updateButtonState);
    passwordController.addListener(_updateButtonState);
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

    // Sign-up button animation starts slightly after form begins
    _signUpButtonAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check initial keyboard state using ScreenUtil
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Calculate keyboard visibility using viewInsets
      final viewInsets = MediaQuery.of(context).viewInsets;
      final keyboardVisible = viewInsets.bottom > 100;
      if (_keyboardVisible != keyboardVisible) {
        setState(() {
          _keyboardVisible = keyboardVisible;
          // Adjust logo size when keyboard appears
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
    // Track keyboard visibility
    final viewInsets = MediaQuery.of(context).viewInsets;
    final keyboardVisible = viewInsets.bottom > 100;

    if (_keyboardVisible != keyboardVisible) {
      setState(() {
        _keyboardVisible = keyboardVisible;
        // Adjust logo size when keyboard appears/disappears
        _logoSize = _keyboardVisible ? _minLogoSize : _maxLogoSize;
        _keyboardPadding = _keyboardVisible ? viewInsets.bottom : 0.0;
      });

      // When keyboard appears, calculate scroll offset
      if (_keyboardVisible) {
        _calculateAndScrollToPosition();
      } else {
        // When keyboard disappears, scroll back to top
        _scrollToTop();
      }
    }
  }

  void _calculateAndScrollToPosition() {
    if (_isScrollingToField) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_keyboardVisible) return;

      final screenHeight = MediaQuery.of(context).size.height;
      final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
      final availableHeight = screenHeight - keyboardHeight;

      // Calculate how much we need to scroll
      // We want to make sure the form is fully visible
      final formTopPosition = screenHeight * 0.35; // Approximate form position
      final requiredScroll = formTopPosition - (availableHeight * 0.6);

      if (requiredScroll > 0) {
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

  void _scrollToTop() {
    if (_isScrollingToField) return;

    _isScrollingToField = true;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    ).then((_) {
      _isScrollingToField = false;
    });
  }

  void _scrollToField(FocusNode focusNode) {
    if (_isScrollingToField) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !focusNode.hasFocus) return;

      final screenHeight = MediaQuery.of(context).size.height;
      final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
      final availableHeight = screenHeight - keyboardHeight;

      // Calculate scroll position based on which field is focused
      double requiredScroll = 0;

      if (focusNode == _emailFocusNode) {
        // For email field, scroll less
        requiredScroll = screenHeight * 0.15;
      } else if (focusNode == _passwordFocusNode) {
        // For password field, scroll a bit more
        requiredScroll = screenHeight * 0.2;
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

  void _onEmailFocusChange() {
    setState(() {
      _isEmailFocused = _emailFocusNode.hasFocus;
      _emailIconColor = _isEmailFocused ? AppColors.primaryColor : Colors.grey;
    });

    if (_emailFocusNode.hasFocus) {
      _scrollToField(_emailFocusNode);
    }
  }

  void _onPasswordFocusChange() {
    setState(() {
      _isPasswordFocused = _passwordFocusNode.hasFocus;
      _passwordIconColor = _isPasswordFocused ? AppColors.primaryColor : Colors.grey;
    });

    if (_passwordFocusNode.hasFocus) {
      _scrollToField(_passwordFocusNode);
    }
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
      setState(() {
        _showForm = true;
      });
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
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SlideInRow(
                            delay: 100,
                            child: _buildThemeToggle(context),
                          ),
                          SlideInRow(
                            delay: 150,
                            child: _buildLanguageToggle(context),
                          ),
                        ],
                      ),
                    ),

                    // Logo with reduced size
                    Transform.translate(
                      offset: Offset(0, -10.h * (1 - headerValue)),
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

                    // Welcome text
                    FadeIn(
                      delay: 600,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 15.h),
                        child: Column(
                          children: [
                            Consumer<AppThemeProvider>(
                              builder: (context, themeProvider, child) {
                                return Text(
                                  AppLocalizations.of(context)!.translate('welcome_back') ,
                                  style: TextStyle(
                                    fontSize: 28.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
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
                                );
                              },
                            ),
                          ],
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

  Widget _buildThemeToggle(BuildContext context) {
    return Consumer<AppThemeProvider>(
      builder: (context, themeProvider, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 45.w, // Slightly smaller
          height: 45.h, // Slightly smaller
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
                blurRadius: 10.r,
                offset: const Offset(0, 3),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.1),
                blurRadius: 3.r,
                offset: const Offset(-1, -1),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              borderRadius: BorderRadius.circular(30.r),
              onTap: () => themeProvider.toggleTheme(),
              splashColor: Colors.white.withOpacity(0.2),
              highlightColor: Colors.white.withOpacity(0.1),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  );
                },
                child: themeProvider.isDarkMode
                    ? Icon(Icons.light_mode_outlined,
                    key: const ValueKey('light'),
                    size: 20.sp,
                    color: Colors.yellow.shade300)
                    : Icon(Icons.dark_mode_outlined,
                    key: const ValueKey('dark'),
                    size: 20.sp,
                    color: Colors.white),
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
          width: 45.w, // Slightly smaller
          height: 45.h, // Slightly smaller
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
                blurRadius: 10.r,
                offset: const Offset(0, 3),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.1),
                blurRadius: 3.r,
                offset: const Offset(-1, -1),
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
                duration: const Duration(milliseconds: 300),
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
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Tajawal',
                    letterSpacing: 1.2,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 3.r,
                        offset: const Offset(0, 1),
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

  Widget _buildLoginForm(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final slideValue = _formSlideAnimation.value;
        final opacityValue = _formOpacityAnimation.value;

        final safeSlideValue = slideValue.clamp(0.0, 1.0);
        final safeOpacityValue = opacityValue.clamp(0.0, 1.0);

        // Calculate position: 1.0 means 100% height below (hidden), 0.0 means normal position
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
              maxHeight: 0.65.sh,
              minHeight: 0.58.sh,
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
      key: formKey,
      autovalidateMode: _hasSubmitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
      child: Column(
        key: _formKey,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SlideIn(
            delay: 100,
            child: Focus(
              focusNode: _emailFocusNode,
              child: CustomTextField(
                label: AppLocalizations.of(context)!.translate('email') ?? 'Email',
                prefixIcon: Icons.email_outlined,
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (!_hasSubmitted) return null;
                  if (value == null || value.isEmpty) {
                    return AppLocalizations.of(context)!.translate('email_required') ?? 'Email is required';
                  }
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return AppLocalizations.of(context)!.translate('invalid_email_format') ?? 'Invalid email format';
                  }
                  return null;
                },
                onChanged: (value) {
                  if (_hasSubmitted) {
                    formKey.currentState?.validate();
                  }
                },
              ),
            ),
          ),

          SizedBox(height: 10.h),

          SlideIn(
            delay: 200,
            child: Focus(
              focusNode: _passwordFocusNode,
              child: CustomTextField(
                label: AppLocalizations.of(context)!.translate('password') ,
                prefixIcon: Icons.lock_outline,
                obscureText: _obscurePassword,
                controller: passwordController,
                validator: (value) {
                  if (!_hasSubmitted) return null;
                  if (value == null || value.isEmpty) {
                    return AppLocalizations.of(context)!.translate('password_required') ;
                  }
                  if (value.length < 6) {
                    return AppLocalizations.of(context)!.translate('password_min_length') ;
                  }
                  return null;
                },
                onChanged: (value) {
                  if (_hasSubmitted) {
                    formKey.currentState?.validate();
                  }
                },
                suffixIcon: IconButton(
                  icon: Consumer<AppThemeProvider>(
                    builder: (context, themeProvider, child) {
                      return Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        color: themeProvider.isDarkMode
                            ? AppColors.darkText.withOpacity(0.6)
                            : AppColors.darkBlue.withOpacity(0.6),
                        size: 22.sp,
                      );
                    },
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
            ),
          ),

          SizedBox(height:30.h),

          SlideIn(
            delay: 250,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Consumer<AppThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          rememberMe = !rememberMe;
                        });
                      },
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: EdgeInsets.all(6.r),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            color: rememberMe
                                ? (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                                .withOpacity(0.15)
                                : Colors.transparent,
                            border: Border.all(
                              color: rememberMe
                                  ? (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                                  : (themeProvider.isDarkMode
                                  ? AppColors.darkText.withOpacity(0.3)
                                  : AppColors.darkBlue.withOpacity(0.3)),
                              width: 1.5.r,
                            ),
                          ),
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 20.w,
                                height: 20.h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6.r),
                                  color: rememberMe
                                      ? (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                                      : Colors.transparent,
                                  boxShadow: rememberMe
                                      ? [
                                    BoxShadow(
                                      color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                                          .withOpacity(0.4),
                                      blurRadius: 8.r,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                      : [],
                                ),
                                child: Center(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    transitionBuilder: (child, animation) {
                                      return ScaleTransition(
                                        scale: animation,
                                        child: child,
                                      );
                                    },
                                    child: rememberMe
                                        ? Icon(
                                      Icons.check,
                                      key: const ValueKey('checked'),
                                      size: 14.sp,
                                      color: Colors.white,
                                    )
                                        : const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                AppLocalizations.of(context)!.translate('remember_me'),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: themeProvider.isDarkMode
                                      ? AppColors.darkText.withOpacity(0.9)
                                      : AppColors.darkBlue.withOpacity(0.9),
                                  fontWeight: rememberMe ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        gradient: LinearGradient(
                          colors: [
                            (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                                .withOpacity(0.1),
                            (themeProvider.isDarkMode ? AppColors.darkSecondaryColor : AppColors.secondaryColor)
                                .withOpacity(0.1),
                          ],
                        ),
                        border: Border.all(
                          color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                              .withOpacity(0.2),
                          width: 1.r,
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.translate('forget_password') ?? 'Forgot Password?',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 25.h),

          SlideIn(
            delay: 300,
            child: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final loading = state is AuthLoading && state.type == 'email';
                return ValueListenableBuilder<bool>(
                  valueListenable: _formValidNotifier,
                  builder: (context, isFormValid, child) {
                    final bool canSubmit = isFormValid && !loading;

                    return MouseRegion(
                      cursor: canSubmit ? SystemMouseCursors.click : SystemMouseCursors.basic,
                      child: GestureDetector(
                        onTap: canSubmit
                            ? () {
                          setState(() {
                            _hasSubmitted = true;
                          });

                          formKey.currentState?.validate();

                          if (formKey.currentState?.validate() ?? false) {
                            HapticFeedback.lightImpact();
                            context.read<AuthCubit>().signIn(
                              emailController.text.trim(),
                              passwordController.text.trim(),
                            );
                          }
                        }
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          height: 56.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18.r),
                            gradient: LinearGradient(
                              colors: loading
                                  ? [
                                Colors.grey.shade400,
                                Colors.grey.shade500,
                              ]
                                  : canSubmit
                                  ? [
                                themeProvider.isDarkMode ? Color(0xFF0A1929) : AppColors.primaryColor,
                                themeProvider.isDarkMode ? AppColors.darkBackground : Color(0xFF5A9BC6),
                                themeProvider.isDarkMode ? AppColors.darkSurface : AppColors.secondaryColor,
                              ]
                                  : [
                                Colors.grey.shade300,
                                Colors.grey.shade400,
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              stops: canSubmit ? [0.0, 0.5, 1.0] : null,
                            ),
                            boxShadow: [
                              if (canSubmit && !loading)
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
                              if (canSubmit && !loading)
                                Positioned.fill(
                                  child: ShimmerOverlay(),
                                ),

                              Center(
                                child: loading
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
                                      AppLocalizations.of(context)!.translate('login') ?? 'Login',
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w800,
                                        color: canSubmit ? Colors.white : Colors.grey.shade700,
                                        letterSpacing: 0.8,
                                        shadows: canSubmit
                                            ? [
                                          Shadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 4.r,
                                            offset: const Offset(0, 1),
                                          ),
                                        ]
                                            : [],
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 20.sp,
                                      color: canSubmit ? Colors.white : Colors.grey.shade700,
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
                );
              },
            ),
          ),

          SizedBox(height: 25.h),

          FadeIn(
            delay: 400,
            child: Consumer<AppThemeProvider>(
              builder: (context, themeProvider, child) {
                return Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: themeProvider.isDarkMode
                            ? AppColors.darkText.withOpacity(0.25)
                            : AppColors.darkBlue.withOpacity(0.25),
                        thickness: 1.5,
                        endIndent: 10.w,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Text(
                        AppLocalizations.of(context)!.translate('or_continue_with') ?? 'Or continue with',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: themeProvider.isDarkMode
                              ? AppColors.darkText.withOpacity(0.6)
                              : AppColors.darkBlue.withOpacity(0.6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: themeProvider.isDarkMode
                            ? AppColors.darkText.withOpacity(0.25)
                            : AppColors.darkBlue.withOpacity(0.25),
                        thickness: 1.5,
                        indent: 10.w,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          SizedBox(height: 10.h),

          // Clean Google Sign-In Button
          SlideIn(
            delay: 500,
            child: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                final loading = state is AuthLoading && state.type == 'google';
                return Consumer<AppThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return _buildGoogleSignInButton(context, themeProvider, loading);
                  },
                );
              },
            ),
          ),

          SizedBox(height: 25.h),

          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              final signUpValue = _signUpButtonAnimation.value;
              final safeSignUpValue = signUpValue.clamp(0.0, 1.0);

              return Transform.translate(
                offset: Offset(0, 40.h * (1 - safeSignUpValue)),
                child: Opacity(
                  opacity: safeSignUpValue,
                  child: child,
                ),
              );
            },
            child: Consumer<AppThemeProvider>(
              builder: (context, themeProvider, child) {
                return Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8.w,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.translate('dont_have_account') ?? "Don't have an account?",
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: themeProvider.isDarkMode
                              ? AppColors.darkText.withOpacity(0.8)
                              : AppColors.darkBlue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20.r),
                              gradient: LinearGradient(
                                colors: [
                                  themeProvider.isDarkMode ? Color(0xFF0A1929) : AppColors.primaryColor,
                                  themeProvider.isDarkMode ? AppColors.darkBackground : Color(0xFF5A9BC6),
                                  themeProvider.isDarkMode ? AppColors.darkSurface : AppColors.secondaryColor,
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                                      .withOpacity(0.4),
                                  blurRadius: 12.r,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppLocalizations.of(context)!.translate('sign_up') ?? 'Sign Up',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.4,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 4.r,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 6.w),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14.sp,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          SizedBox(height: 25.h + _keyboardPadding),
        ],
      ),
    );
  }

  Widget _buildGoogleSignInButton(BuildContext context, AppThemeProvider themeProvider, bool loading) {
    return Center(
      child: MouseRegion(
        cursor: loading ? SystemMouseCursors.wait : SystemMouseCursors.click,
        child: GestureDetector(
          onTap: loading
              ? null
              : () {
            HapticFeedback.lightImpact();
            context.read<AuthCubit>().signInWithGoogle();
          },
          child: Container(
            width: 56.w,
            height: 56.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.transparent,
            ),
            child: loading
                ? Center(
              child: SizedBox(
                width: 26.w,
                height: 26.h,
                child: CircularProgressIndicator(
                  strokeWidth: 3.0,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor,
                  ),
                ),
              ),
            )
                : Image.asset(
              "assets/images/google.png",
              width: 40.w,
              height: 40.h,
              fit: BoxFit.contain,
            ),
          ),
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
            AppLocalizations.of(context)!.translate('login_success') ?? 'Login successful!',
          );
        } else if (state is AuthUnauthenticated) {
          _isLoadingDialogShowing = false;
          await _dismissCurrentDialog();
        }
      },
      child: PopScope(
        canPop: false,
        child: Scaffold(
          resizeToAvoidBottomInset: true, // Changed back to true for proper keyboard handling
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
                            _passwordFocusNode.requestFocus();
                          } else if (_passwordFocusNode.hasFocus) {
                            _passwordFocusNode.unfocus();
                            setState(() {
                              _hasSubmitted = true;
                            });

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
                      }
                    },
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          controller: _scrollController,
                          physics: _keyboardVisible
                              ? const ClampingScrollPhysics() // Limit scrolling when keyboard is visible
                              : const NeverScrollableScrollPhysics(), // Disable scrolling when no keyboard
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: IntrinsicHeight(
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

                                  // Main content column
                                  Column(
                                    children: [
                                      SizedBox(height: 20.h), // Add some space at the top
                                      _buildHeader(context),

                                      // Spacer to push form to bottom when no keyboard
                                      if (!_keyboardVisible)
                                        Expanded(
                                          child: SizedBox(),
                                        ),

                                      // Form at the bottom
                                      _buildLoginForm(context),
                                    ],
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
              );
            },
          ),
        ),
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

  String _getUserFriendlyErrorMessage(BuildContext context, String error) {
    final appLocalizations = AppLocalizations.of(context)!;
    final errorLower = error.toLowerCase();

    if (errorLower.contains('invalid-credential') ||
        errorLower.contains('wrong-password') ||
        errorLower.contains('user-not-found') ||
        errorLower.contains('the password is invalid') ||
        errorLower.contains('there is no user record')) {
      return appLocalizations.translate('invalid_credentials') ?? 'Invalid email or password';
    } else if (errorLower.contains('network') ||
        errorLower.contains('socket') ||
        errorLower.contains('timeout') ||
        errorLower.contains('connection') ||
        errorLower.contains('network request failed')) {
      return appLocalizations.translate('network_error') ?? 'Network error. Please check your connection';
    } else if (errorLower.contains('too-many-requests') ||
        errorLower.contains('too many requests') ||
        errorLower.contains('we have blocked all requests')) {
      return appLocalizations.translate('too_many_attempts') ?? 'Too many attempts. Please try again later';
    } else if (errorLower.contains('email-already-in-use') ||
        errorLower.contains('the email address is already in use')) {
      return appLocalizations.translate('email_already_used') ?? 'Email already in use';
    } else if (errorLower.contains('weak-password') ||
        errorLower.contains('password should be at least')) {
      return appLocalizations.translate('weak_password') ?? 'Password is too weak';
    } else if (errorLower.contains('user-disabled') ||
        errorLower.contains('the user account has been disabled')) {
      return appLocalizations.translate('account_disabled') ?? 'Account has been disabled';
    } else if (errorLower.contains('verify your email') ||
        errorLower.contains('email not verified') ||
        errorLower.contains('requires verification') ||
        errorLower.contains('email-not-verified')) {
      return appLocalizations.translate('email_not_verified') ?? 'Please verify your email first';
    } else if (errorLower.contains('invalid-email') ||
        errorLower.contains('the email address is badly formatted') ||
        errorLower.contains('malformed email address')) {
      return appLocalizations.translate('invalid_email_format') ?? 'Invalid email format';
    } else if (errorLower.contains('operation-not-allowed') ||
        errorLower.contains('this operation is not allowed')) {
      return appLocalizations.translate('login_error_generic') ?? 'Login failed';
    } else if (errorLower.contains('requires-recent-login') ||
        errorLower.contains('this operation is sensitive')) {
      return appLocalizations.translate('login_error_generic') ?? 'Login failed';
    } else if (errorLower.contains('provider-already-linked')) {
      return appLocalizations.translate('email_already_used') ?? 'Email already in use';
    } else if (errorLower.contains('credential-already-in-use')) {
      return appLocalizations.translate('email_already_used') ?? 'Email already in use';
    } else {
      return appLocalizations.translate('login_error_generic') ?? 'Login failed';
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
      title: AppLocalizations.of(context)!.translate('email_verification') ?? 'Email Verification',
      desc: userFriendlyMessage,
      btnOkText: AppLocalizations.of(context)!.translate('ok') ?? 'OK',
      btnOkOnPress: () {},
      titleTextStyle: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.bold,
      ),
      descTextStyle: TextStyle(fontSize: 14.sp),
    )..show();
  }

  void _showErrorDialog(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('error') ?? 'Error',
      desc: message,
      btnOkText: AppLocalizations.of(context)!.translate('close') ?? 'Close',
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
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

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
          width: displayLogoSize * 1.1,
          height: displayLogoSize * 1.1,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                    .withOpacity(0.2 * glowIntensity),
                Colors.transparent,
              ],
              stops: [0.1, 0.9],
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
                    .withOpacity(0.3),
                blurRadius: 30.r,
                spreadRadius: 3.r,
              ),
              // Inner shadow for depth
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 15.r,
                spreadRadius: -8.r,
                offset: const Offset(3, 3),
              ),
              // Top light reflection
              BoxShadow(
                color: Colors.white.withOpacity(0.1),
                blurRadius: 10.r,
                spreadRadius: -3.r,
                offset: const Offset(-2, -2),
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
                  color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                      .withOpacity(0.2),
                  width: 2.r,
                ),
              ),
              child: Center(
                child: Container(
                  width: displayLogoSize * 0.98,
                  height: displayLogoSize * 0.98,
                  padding: EdgeInsets.all(displayLogoSize * 0.15),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                  ),
                  child: Image.asset(
                    'assets/images/SwapSkill_Logo.png',
                    fit: BoxFit.fitWidth,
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
    for (int i = 0; i < 15; i++) { // Reduced number of particles
      final x = (size.width * 0.3 + i * 50 + animationValue * 100) % size.width;
      final y = (size.height * 0.2 + i * 40 + animationValue * 80) % size.height;
      final radius = 0.8 + (i % 2).toDouble(); // Smaller radius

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
          offset: Offset(0, 20.h * (1 - value)), // Reduced offset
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
          offset: Offset(30.w * (1 - value), 0), // Reduced offset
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