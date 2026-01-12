import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/screens/login_screen.dart';
import 'package:flutter/animation.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../widgets/custom_text_field.dart';
import '../cubit/auth_state.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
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
  bool _isLoadingDialogShowing = false;
  late AnimationController _animationController;
  late Animation<double> _headerAnimation;
  late Animation<double> _formSlideAnimation;
  late Animation<double> _formOpacityAnimation;
  late Animation<double> _backgroundFadeAnimation;
  late Animation<double> _signUpButtonAnimation;
  late Animation<double> _logoGlowAnimation;
  late Animation<double> _titleAnimation;
  late Animation<double> _subtitleAnimation;
  bool _keyboardVisible = false;
  double _logoSize = 0.0;
  final ValueNotifier<bool> _formValidNotifier = ValueNotifier<bool>(false);
  bool _hasSubmitted = false;

  // Responsive dimensions
  double get _maxLogoSize => 0.12.sh; // 12% of screen height
  double get _minLogoSize => 0.07.sh; // 7% of screen height
  double get _headerHeight => _keyboardVisible ? 0.20.sh : 0.30.sh;
  double get _fieldSpacing => 14.h;
  double get _buttonHeight => 50.h;
  double get _smallButtonHeight => 40.h;
  double get _sectionSpacing => 18.h;
  double get _smallSectionSpacing => 10.h;
  double get _screenPadding => 20.w;
  double get _smallPadding => 8.w;

  // Font sizes based on screen size
  double get _titleFontSize {
    final screenHeight = MediaQuery.of(context).size.height;
    if (screenHeight < 600) return 16.sp;
    if (screenHeight < 700) return 18.sp;
    if (screenHeight < 800) return 20.sp;
    return 22.sp;
  }

  double get _subtitleFontSize {
    final screenHeight = MediaQuery.of(context).size.height;
    if (screenHeight < 600) return 10.sp;
    if (screenHeight < 700) return 11.sp;
    if (screenHeight < 800) return 12.sp;
    return 13.sp;
  }

  double get _buttonFontSize {
    final screenHeight = MediaQuery.of(context).size.height;
    if (screenHeight < 600) return 12.sp;
    if (screenHeight < 700) return 13.sp;
    if (screenHeight < 800) return 14.sp;
    return 15.sp;
  }

  double get _smallTextFontSize {
    final screenHeight = MediaQuery.of(context).size.height;
    if (screenHeight < 600) return 9.sp;
    if (screenHeight < 700) return 10.sp;
    if (screenHeight < 800) return 11.sp;
    return 12.sp;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize logo size based on initial context
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _logoSize = _maxLogoSize;
        });
      }
    });

    // Initialize animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );

    // Initialize animations
    _initializeAnimations();

    // Start animation after a small delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startEntryAnimation();
    });

    _nameFocusNode.addListener(() => _onFocusChange(_nameFocusNode));
    _emailFocusNode.addListener(() => _onFocusChange(_emailFocusNode));
    _passwordFocusNode.addListener(() => _onFocusChange(_passwordFocusNode));
    _confirmPasswordFocusNode.addListener(() => _onFocusChange(_confirmPasswordFocusNode));

    // Listen to text changes to update button state
    _nameController.addListener(_updateButtonState);
    _emailController.addListener(_updateButtonState);
    _passwordController.addListener(_updateButtonState);
    _confirmPasswordController.addListener(_updateButtonState);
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
        curve: const Interval(0.1, 0.6, curve: Curves.elasticOut),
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
        curve: const Interval(0.2, 0.8, curve: Curves.easeInOut),
      ),
    );

    // Title animation
    _titleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 0.7, curve: Curves.easeOutBack),
      ),
    );

    // Subtitle animation
    _subtitleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 0.8, curve: Curves.easeIn),
      ),
    );

    // Form slides up from bottom
    _formSlideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.9, curve: Curves.easeOutBack),
      ),
    );

    _formOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
      ),
    );

    // Sign-up button animation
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
    // Update logo size based on current screen
    final screenHeight = MediaQuery.of(context).size.height;
    _logoSize = _keyboardVisible ? _minLogoSize : _maxLogoSize;

    // Adjust for very small screens
    if (screenHeight < 600) {
      _logoSize = _keyboardVisible ? 0.06.sh : 0.10.sh;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animationController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _nameController.removeListener(_updateButtonState);
    _emailController.removeListener(_updateButtonState);
    _passwordController.removeListener(_updateButtonState);
    _confirmPasswordController.removeListener(_updateButtonState);
    _formValidNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    // Track keyboard visibility
    final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 100;
    if (_keyboardVisible != keyboardVisible) {
      setState(() {
        _keyboardVisible = keyboardVisible;
        _logoSize = _keyboardVisible ? _minLogoSize : _maxLogoSize;
      });
    }
  }

  void _onFocusChange(FocusNode focusNode) {
    // Optional: Add scroll logic if needed
  }

  void _updateButtonState() {
    final bool isNameValid = _nameController.text.trim().isNotEmpty;
    final bool isEmailValid = _emailController.text.trim().isNotEmpty;
    final bool isPasswordValid = _passwordController.text.trim().isNotEmpty;
    final bool isConfirmPasswordValid = _confirmPasswordController.text.trim().isNotEmpty;
    final bool isFormValid = isNameValid && isEmailValid && isPasswordValid && isConfirmPasswordValid;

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

  String? _nameValidator(String? value) {
    if (!_hasSubmitted) return null;
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('name_required');
    }
    if (value.length < 2) {
      return AppLocalizations.of(context)!.translate('name_length');
    }
    return null;
  }

  String? _emailValidator(String? value) {
    if (!_hasSubmitted) return null;
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('email_required');
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return AppLocalizations.of(context)!.translate('email_invalid');
    }
    return null;
  }

  String? _passwordValidator(String? value) {
    if (!_hasSubmitted) return null;
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('password_required');
    }
    if (value.length < 6) {
      return AppLocalizations.of(context)!.translate('password_length');
    }
    return null;
  }

  String? _confirmPasswordValidator(String? value) {
    if (!_hasSubmitted) return null;
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('confirm_password_required');
    }
    if (value != _passwordController.text) {
      return AppLocalizations.of(context)!.translate('passwords_not_match');
    }
    return null;
  }

  Widget _buildHeader(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final headerValue = _headerAnimation.value;
        final fadeValue = _backgroundFadeAnimation.value;
        final glowValue = _logoGlowAnimation.value;
        final titleValue = _titleAnimation.value;
        final subtitleValue = _subtitleAnimation.value;

        final safeFadeOpacity = fadeValue.clamp(0.0, 1.0);
        final safeHeaderOpacity = headerValue.clamp(0.0, 1.0);
        final safeGlowValue = glowValue.clamp(0.0, 1.0);
        final safeTitleValue = titleValue.clamp(0.0, 1.0);
        final safeSubtitleValue = subtitleValue.clamp(0.0, 1.0);

        return Transform.translate(
          offset: Offset(0, 30.h * (1 - headerValue)),
          child: Opacity(
            opacity: safeFadeOpacity,
            child: Transform.scale(
              scale: 0.9 + (headerValue * 0.1),
              child: Opacity(
                opacity: safeHeaderOpacity,
                child: Container(
                  height: _headerHeight,
                  padding: EdgeInsets.only(top: 10.h),
                  child:
                  Column(
                    children: [
                      // Floating controls at top
                      SlideInRow(
                        delay: 100,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: _screenPadding),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildThemeToggle(context),
                              _buildLanguageToggle(context),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 8.h),

                      // Main logo
                      Transform.translate(
                        offset: Offset(0, -6.h * (1 - headerValue)),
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

                      if (!_keyboardVisible) SizedBox(height: 12.h),

                      if (!_keyboardVisible)
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 300),
                          opacity: _keyboardVisible ? 0 : 1,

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

  Widget _buildThemeToggle(BuildContext context) {
    return Consumer<AppThemeProvider>(
      builder: (context, themeProvider, child) {
        final toggleSize = MediaQuery.of(context).size.height < 600 ? 35.w : 40.w;
        final iconSize = MediaQuery.of(context).size.height < 600 ? 16.sp : 18.sp;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: toggleSize,
          height: toggleSize,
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
                offset: const Offset(0, 4),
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
                duration: const Duration(milliseconds: 500),
                child: themeProvider.isDarkMode
                    ? Icon(Icons.light_mode_outlined,
                    key: const ValueKey('light'),
                    size: iconSize,
                    color: Colors.yellow.shade300)
                    : Icon(Icons.dark_mode_outlined,
                    key: const ValueKey('dark'),
                    size: iconSize,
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
        final toggleSize = MediaQuery.of(context).size.height < 600 ? 35.w : 40.w;
        final fontSize = MediaQuery.of(context).size.height < 600 ? 10.sp : 11.sp;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: toggleSize,
          height: toggleSize,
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
                offset: const Offset(0, 4),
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
                child: Text(
                  isArabic ? 'EN' : 'AR',
                  key: ValueKey(isArabic ? 'en' : 'ar'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Tajawal',
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRegisterForm(BuildContext context) {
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
            decoration: BoxDecoration(
              color: themeProvider.isDarkMode
                  ? AppColors.darkSurface
                  : Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(30.r),
              ),
              boxShadow: [
                BoxShadow(
                  color: themeProvider.isDarkMode
                      ? Colors.black.withOpacity(0.8)
                      : Colors.black.withOpacity(0.2),
                  blurRadius: 30.r,
                  offset: const Offset(0, -10),
                  spreadRadius: -10,
                ),
              ],
            ),
            child: _buildFormContent(context, themeProvider),
          );
        },
      ),
    );
  }

  Widget _buildFormContent(BuildContext context, AppThemeProvider themeProvider) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 600;

    return Form(
      key: _formKey,
      autovalidateMode: _hasSubmitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
      child: Padding(
        padding: EdgeInsets.only(
          left: _screenPadding,
          right: _screenPadding,
          top: isSmallScreen ? 15.h : 20.h,
          bottom: (isSmallScreen ? 15.h : 20.h) + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name Field
            SlideIn(
              delay: 100,
              child: Focus(
                focusNode: _nameFocusNode,
                child: CustomTextField(
                  label: AppLocalizations.of(context)!.translate('full_name'),
                  prefixIcon: Icons.person_outline,
                  controller: _nameController,
                  validator: _nameValidator,
                  onChanged: (value) {
                    if (_hasSubmitted) {
                      _formKey.currentState?.validate();
                    }
                  },
                  textInputAction: TextInputAction.next,
                ),
              ),
            ),

            SizedBox(height: isSmallScreen ? _fieldSpacing * 0.8 : _fieldSpacing),

            // Email Field
            SlideIn(
              delay: 150,
              child: Focus(
                focusNode: _emailFocusNode,
                child: CustomTextField(
                  label: AppLocalizations.of(context)!.translate('email'),
                  prefixIcon: Icons.email_outlined,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: _emailValidator,
                  onChanged: (value) {
                    if (_hasSubmitted) {
                      _formKey.currentState?.validate();
                    }
                  },
                  textInputAction: TextInputAction.next,
                ),
              ),
            ),

            SizedBox(height: isSmallScreen ? _fieldSpacing * 0.8 : _fieldSpacing),

            // Password Field
            SlideIn(
              delay: 200,
              child: Focus(
                focusNode: _passwordFocusNode,
                child: CustomTextField(
                  label: AppLocalizations.of(context)!.translate('password'),
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  controller: _passwordController,
                  validator: _passwordValidator,
                  onChanged: (value) {
                    if (_hasSubmitted) {
                      _formKey.currentState?.validate();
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
                          size: isSmallScreen ? 18.sp : 20.sp,
                        );
                      },
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  textInputAction: TextInputAction.next,
                ),
              ),
            ),

            SizedBox(height: isSmallScreen ? _fieldSpacing * 0.8 : _fieldSpacing),

            // Confirm Password Field
            SlideIn(
              delay: 250,
              child: Focus(
                focusNode: _confirmPasswordFocusNode,
                child: CustomTextField(
                  label: AppLocalizations.of(context)!.translate('confirm_password'),
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscureConfirmPassword,
                  controller: _confirmPasswordController,
                  validator: _confirmPasswordValidator,
                  onChanged: (value) {
                    if (_hasSubmitted) {
                      _formKey.currentState?.validate();
                    }
                  },
                  suffixIcon: IconButton(
                    icon: Consumer<AppThemeProvider>(
                      builder: (context, themeProvider, child) {
                        return Icon(
                          _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                          color: themeProvider.isDarkMode
                              ? AppColors.darkText.withOpacity(0.6)
                              : AppColors.darkBlue.withOpacity(0.6),
                          size: isSmallScreen ? 18.sp : 20.sp,
                        );
                      },
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                  textInputAction: TextInputAction.done,
                ),
              ),
            ),

            SizedBox(height: isSmallScreen ? _sectionSpacing * 0.8 : _sectionSpacing),

            // Sign Up Button
            SlideIn(
              delay: 300,
              child: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final loading = state is AuthLoading && state.type == 'register';
                  return ValueListenableBuilder<bool>(
                    valueListenable: _formValidNotifier,
                    builder: (context, isFormValid, child) {
                      final bool canSubmit = isFormValid && !loading;
                      final buttonHeight = isSmallScreen ? _buttonHeight * 0.9 : _buttonHeight;

                      return MouseRegion(
                        cursor: canSubmit ? SystemMouseCursors.click : SystemMouseCursors.basic,
                        child: GestureDetector(
                          onTap: canSubmit
                              ? () {
                            setState(() {
                              _hasSubmitted = true;
                            });

                            _formKey.currentState?.validate();

                            if (_formKey.currentState?.validate() ?? false) {
                              HapticFeedback.lightImpact();
                              context.read<AuthCubit>().signUp(
                                _emailController.text.trim(),
                                _passwordController.text.trim(),
                                _nameController.text.trim(),
                              );
                            }
                          }
                              : null,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            height: buttonHeight,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(isSmallScreen ? 12.r : 14.r),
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
                                    blurRadius: isSmallScreen ? 8.r : 12.r,
                                    offset: const Offset(0, 5),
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
                                    width: isSmallScreen ? 20.w : 22.w,
                                    height: isSmallScreen ? 20.h : 22.h,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor:
                                      AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                      : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)!.translate('sign_up'),
                                        style: TextStyle(
                                          fontSize: _buttonFontSize,
                                          fontWeight: FontWeight.w800,
                                          color: canSubmit ? Colors.white : Colors.grey.shade700,
                                          letterSpacing: 0.6,
                                          shadows: canSubmit
                                              ? [
                                            Shadow(
                                              color: Colors.black.withOpacity(0.2),
                                              blurRadius: 2.r,
                                              offset: const Offset(0, 1),
                                            ),
                                          ]
                                              : [],
                                        ),
                                      ),
                                      SizedBox(width: isSmallScreen ? 4.w : 6.w),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: isSmallScreen ? 14.sp : 16.sp,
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

            SizedBox(height: isSmallScreen ? _sectionSpacing * 0.8 : _sectionSpacing),

            // Divider with "or continue with"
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
                          thickness: 0.8,
                          endIndent: 5.w,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: Text(
                          AppLocalizations.of(context)!.translate('or_continue_with'),
                          style: TextStyle(
                            fontSize: _smallTextFontSize,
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
                          thickness: 0.8,
                          indent: 5.w,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            SizedBox(height: isSmallScreen ? _smallSectionSpacing : 14.h),

            // Google Sign-In Button
            SlideIn(
              delay: 500,
              child: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final loading = state is AuthLoading && state.type == 'google';
                  return Consumer<AppThemeProvider>(
                    builder: (context, themeProvider, child) {
                      return _buildGoogleSignInButton(context, themeProvider, loading, isSmallScreen);
                    },
                  );
                },
              ),
            ),

            SizedBox(height: isSmallScreen ? _sectionSpacing * 0.8 : _sectionSpacing),

            // Already have account? Login
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                final signUpValue = _signUpButtonAnimation.value;
                final safeSignUpValue = signUpValue.clamp(0.0, 1.0);

                return Transform.translate(
                  offset: Offset(0, 20.h * (1 - safeSignUpValue)),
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
                      spacing: 3.w,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.translate('already_have_account'),
                          style: TextStyle(
                            fontSize: _smallTextFontSize,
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
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: isSmallScreen ? 4.h : 5.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(isSmallScreen ? 14.r : 16.r),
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
                                    blurRadius: 6.r,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.translate('login'),
                                    style: TextStyle(
                                      fontSize: _smallTextFontSize,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: isSmallScreen ? 9.sp : 10.sp,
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
          ],
        ),
      ),
    );
  }

  Widget _buildGoogleSignInButton(BuildContext context, AppThemeProvider themeProvider, bool loading, bool isSmallScreen) {
    final buttonSize = isSmallScreen ? 40.w : 45.w;
    final loadingSize = isSmallScreen ? 20.w : 22.w;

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
            width: buttonSize,
            height: buttonSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.transparent,
            ),
            child: loading
                ? Center(
              child: SizedBox(
                width: loadingSize,
                height: loadingSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor,
                  ),
                ),
              ),
            )
                : Image.asset(
              "assets/images/google.png",
              width: buttonSize,
              height: buttonSize,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isVerySmallScreen = screenHeight < 600;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) async {
        if (state is AuthLoading) {
          if (!_isLoadingDialogShowing) {
            _isLoadingDialogShowing = true;
            await _dismissCurrentDialog();
          }
        } else if (state is AuthEmailVerificationSent) {
          _isLoadingDialogShowing = false;
          await _dismissCurrentDialog();
          await _showVerificationDialog(context, state.email);
        } else if (state is AuthError) {
          _isLoadingDialogShowing = false;
          await _dismissCurrentDialog();

          final userFriendlyMessage =
          _getUserFriendlyErrorMessage(context, state.message);

          if (state.message.toLowerCase().contains('email-already-in-use') ||
              state.message.toLowerCase().contains('the email address is already in use')) {
            await _showEmailAlreadyUsedDialog(context, userFriendlyMessage);
          } else {
            _showErrorDialog(context, userFriendlyMessage);
          }
        } else if (state is AuthAuthenticated) {
          _isLoadingDialogShowing = false;
          await _dismissCurrentDialog();
        } else if (state is AuthUnauthenticated) {
          _isLoadingDialogShowing = false;
          await _dismissCurrentDialog();
        }
      },
      child: PopScope(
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
                  )
                      : LinearGradient(
                    colors: [
                      AppColors.primaryColor,
                      Color(0xFF4A8FB9),
                      AppColors.secondaryColor,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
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
                          if (_nameFocusNode.hasFocus) {
                            _emailFocusNode.requestFocus();
                          } else if (_emailFocusNode.hasFocus) {
                            _passwordFocusNode.requestFocus();
                          } else if (_passwordFocusNode.hasFocus) {
                            _confirmPasswordFocusNode.requestFocus();
                          } else if (_confirmPasswordFocusNode.hasFocus) {
                            _confirmPasswordFocusNode.unfocus();
                            setState(() {
                              _hasSubmitted = true;
                            });

                            final bool isFormValid = _formValidNotifier.value;
                            if (isFormValid) {
                              HapticFeedback.lightImpact();
                              context.read<AuthCubit>().signUp(
                                _emailController.text.trim(),
                                _passwordController.text.trim(),
                                _nameController.text.trim(),
                              );
                            }
                          }
                        }
                      }
                    },
                    child: Column(
                      children: [
                        // Fixed header with dynamic height
                        _buildHeader(context),

                        // Form container with conditional scrolling
                        Expanded(
                          child: _keyboardVisible || isVerySmallScreen
                              ? SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: _buildRegisterForm(context),
                          )
                              : _buildRegisterForm(context),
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
      return appLocalizations.translate('invalid_credentials');
    } else if (errorLower.contains('network') ||
        errorLower.contains('socket') ||
        errorLower.contains('timeout') ||
        errorLower.contains('connection') ||
        errorLower.contains('network request failed')) {
      return appLocalizations.translate('network_error');
    } else if (errorLower.contains('too-many-requests') ||
        errorLower.contains('too many requests') ||
        errorLower.contains('we have blocked all requests')) {
      return appLocalizations.translate('too_many_attempts');
    } else if (errorLower.contains('email-already-in-use') ||
        errorLower.contains('the email address is already in use')) {
      return appLocalizations.translate('email_already_used');
    } else if (errorLower.contains('weak-password') ||
        errorLower.contains('password should be at least')) {
      return appLocalizations.translate('weak_password');
    } else if (errorLower.contains('user-disabled') ||
        errorLower.contains('the user account has been disabled')) {
      return appLocalizations.translate('account_disabled');
    } else if (errorLower.contains('verify your email') ||
        errorLower.contains('email not verified') ||
        errorLower.contains('requires verification') ||
        errorLower.contains('email-not-verified')) {
      return appLocalizations.translate('email_not_verified');
    } else if (errorLower.contains('invalid-email') ||
        errorLower.contains('the email address is badly formatted') ||
        errorLower.contains('malformed email address')) {
      return appLocalizations.translate('invalid_email_format');
    } else if (errorLower.contains('operation-not-allowed') ||
        errorLower.contains('this operation is not allowed')) {
      return appLocalizations.translate('register_error_generic');
    } else if (errorLower.contains('requires-recent-login') ||
        errorLower.contains('this operation is sensitive')) {
      return appLocalizations.translate('register_error_generic');
    } else if (errorLower.contains('provider-already-linked')) {
      return appLocalizations.translate('email_already_used');
    } else if (errorLower.contains('credential-already-in-use')) {
      return appLocalizations.translate('email_already_used');
    } else {
      return appLocalizations.translate('register_error_generic');
    }
  }

  Future<void> _showVerificationDialog(BuildContext context, String email) async {
    await _dismissCurrentDialog();
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('verification_sent'),
      desc: AppLocalizations.of(context)!.translate('verification_email_sent'),
      body: Column(
        children: [
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.email_outlined, color: Colors.green, size: 20.w),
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
      btnOkText: AppLocalizations.of(context)!.translate('go_to_login'),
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

  Future<void> _showEmailAlreadyUsedDialog(BuildContext context, String message) async {
    await _dismissCurrentDialog();
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final textColor = themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;

    _currentDialog = AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.scale,
      title: AppLocalizations.of(context)!.translate('email_already_registered'),
      desc: message,
      body: Column(
        children: [
          SizedBox(height: 16.h),
          Text(
            AppLocalizations.of(context)!.translate('try_login_instead'),
            style: TextStyle(
              color: textColor.withOpacity(0.8),
              fontSize: 14.sp,
              fontFamily: 'Tajawal',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      btnOkText: AppLocalizations.of(context)!.translate('go_to_login'),
      btnOkColor: AppColors.primaryColor,
      btnCancelText: AppLocalizations.of(context)!.translate('try_another_email'),
      btnCancelOnPress: () {},
      btnOkOnPress: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      },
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
}

// Premium Logo Container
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
    final displayLogoSize = logoSize;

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
              BoxShadow(
                color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                    .withOpacity(0.4),
                blurRadius: 30.r,
                spreadRadius: 3.r,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 15.r,
                spreadRadius: -6.r,
                offset: const Offset(5, 5),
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
                    blurRadius: 15.r,
                    offset: const Offset(0, 6),
                  ),
                ],
                border: Border.all(
                  color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                      .withOpacity(0.3),
                  width: 2.0.r,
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
                  child: Image.asset(
                    'assets/images/Logo_removeback.png',
                    color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
                    fit: BoxFit.contain,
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

// Helper Animation Widgets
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
          offset: Offset(40.w * (1 - value), 0),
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