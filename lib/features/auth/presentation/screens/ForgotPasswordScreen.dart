// // lib/features/auth/presentation/screens/ForgotPasswordScreen.dart
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:provider/provider.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import '../../../../core/constants/colors.dart';
// import '../../../../core/localization/app_localizations.dart';
// import '../../../../core/providers/theme_provider.dart';
// import '../../../../widgets/custom_text_field.dart';
// import '../views/widgets/ForgotPasswordWidgets.dart';
//
// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({super.key});
//
//   @override
//   State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
// }
//
// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
//     with SingleTickerProviderStateMixin, WidgetsBindingObserver {
//   final TextEditingController _emailController = TextEditingController();
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   bool _isLoading = false;
//   final FocusNode _emailFocusNode = FocusNode();
//   bool _keyboardVisible = false;
//   bool _hasSubmitted = false;
//   final ScrollController _scrollController = ScrollController();
//   double _keyboardPadding = 0.0;
//   bool _isScrollingToField = false;
//   late double _screenHeight;
//   late double _screenWidth;
//
//   // Animations
//   late AnimationController _animationController;
//   late Animation<double> _headerAnimation;
//   late Animation<double> _formSlideAnimation;
//   late Animation<double> _formOpacityAnimation;
//   late Animation<double> _backgroundFadeAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//
//     // Initialize animation controller
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 1500),
//       vsync: this,
//     );
//
//     // Initialize animations
//     _initializeAnimations();
//
//     // Start animation after a small delay
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _startEntryAnimation();
//     });
//
//     _emailFocusNode.addListener(() => _onFocusChange(_emailFocusNode));
//
//     // Auto-focus email field
//     Future.delayed(300.ms, () {
//       if (mounted && !_emailFocusNode.hasFocus) {
//         _emailFocusNode.requestFocus();
//       }
//     });
//   }
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     _screenHeight = 1.sh;
//     _screenWidth = 1.sw;
//   }
//
//   void _initializeAnimations() {
//     _backgroundFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
//       ),
//     );
//
//     _headerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.1, 0.5, curve: Curves.elasticOut),
//       ),
//     );
//
//     _formSlideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
//       ),
//     );
//
//     _formOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.3, 0.9, curve: Curves.easeIn),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _animationController.dispose();
//     _scrollController.dispose();
//     _emailFocusNode.removeListener(() => _onFocusChange(_emailFocusNode));
//     _emailController.dispose();
//     _emailFocusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   void didChangeMetrics() {
//     super.didChangeMetrics();
//     final bottomInset = WidgetsBinding.instance.window.viewInsets.bottom;
//     final keyboardVisible = bottomInset > 100;
//
//     if (_keyboardVisible != keyboardVisible) {
//       setState(() {
//         _keyboardVisible = keyboardVisible;
//         _keyboardPadding = _keyboardVisible ? bottomInset : 0.0;
//       });
//     }
//   }
//
//   void _onFocusChange(FocusNode focusNode) {
//     if (focusNode.hasFocus) {
//       _scrollToField(focusNode);
//     }
//   }
//
//   void _scrollToField(FocusNode focusNode) {
//     if (_isScrollingToField) return;
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted || !focusNode.hasFocus) return;
//
//       double requiredScroll = 0;
//
//       if (focusNode == _emailFocusNode) {
//         requiredScroll = _screenHeight * 0.15;
//       }
//
//       if (requiredScroll > 0 && requiredScroll > _scrollController.offset) {
//         _isScrollingToField = true;
//         _scrollController.animateTo(
//           requiredScroll,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeInOut,
//         ).then((_) {
//           _isScrollingToField = false;
//         });
//       }
//     });
//   }
//
//   Future<void> _startEntryAnimation() async {
//     await Future.delayed(const Duration(milliseconds: 300));
//     if (mounted) {
//       _animationController.forward();
//     }
//   }
//
//   Future<void> _resetPassword() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() {
//         _isLoading = true;
//       });
//
//       try {
//         // TODO: Implement password reset logic using repository/use case
//         // await context.read<AuthCubit>().resetPassword(_emailController.text.trim());
//
//         setState(() {
//           _isLoading = false;
//         });
//
//         // TODO: Show success dialog
//
//         // Navigate back after success
//         Future.delayed(const Duration(seconds: 2), () {
//           Navigator.pop(context);
//         });
//       } catch (e) {
//         setState(() {
//           _isLoading = false;
//         });
//
//         // TODO: Show error dialog
//       }
//     } else {
//       setState(() {
//         _hasSubmitted = true;
//       });
//     }
//   }
//
//   Widget _buildHeader(BuildContext context) {
//     return ForgotPasswordHeader(
//       animationController: _animationController,
//       headerAnimation: _headerAnimation,
//       backgroundFadeAnimation: _backgroundFadeAnimation,
//     );
//   }
//
//   Widget _buildForgotPasswordForm(BuildContext context) {
//     return AnimatedBuilder(
//       animation: _animationController,
//       builder: (context, child) {
//         final slideValue = _formSlideAnimation.value;
//         final opacityValue = _formOpacityAnimation.value;
//
//         final safeSlideValue = slideValue.clamp(0.0, 1.0);
//         final safeOpacityValue = opacityValue.clamp(0.0, 1.0);
//
//         final translateY = _screenHeight * safeSlideValue;
//
//         return Transform.translate(
//           offset: Offset(0, translateY),
//           child: Opacity(
//             opacity: safeOpacityValue,
//             child: child,
//           ),
//         );
//       },
//       child: Consumer<AppThemeProvider>(
//         builder: (context, themeProvider, child) {
//           return Container(
//             decoration: BoxDecoration(
//               color: themeProvider.isDarkMode
//                   ? AppColors.darkSurface
//                   : Colors.white,
//               borderRadius: BorderRadius.vertical(
//                 top: Radius.circular(40.r),
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: themeProvider.isDarkMode
//                       ? Colors.black.withOpacity(0.8)
//                       : Colors.black.withOpacity(0.2),
//                   blurRadius: 50.r,
//                   offset: const Offset(0, -20),
//                   spreadRadius: -15,
//                 ),
//                 BoxShadow(
//                   color: (themeProvider.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
//                       .withOpacity(themeProvider.isDarkMode ? 0.1 : 0.08),
//                   blurRadius: 30.r,
//                   spreadRadius: 2.r,
//                 ),
//               ],
//             ),
//             padding: EdgeInsets.only(
//               left: 24.w,
//               right: 24.w,
//               top: 28.h,
//               bottom: 28.h + (_keyboardVisible ? 20.h : 0),
//             ),
//             child: _buildFormContent(context, themeProvider),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildFormContent(BuildContext context, AppThemeProvider themeProvider) {
//     return Form(
//       key: _formKey,
//       autovalidateMode: _hasSubmitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           SlideInWidget(
//             delay: 100,
//             child: Focus(
//               focusNode: _emailFocusNode,
//               child: CustomTextField(
//                 label: AppLocalizations.of(context)!.translate('email'),
//                 prefixIcon: Icons.email_outlined,
//                 controller: _emailController,
//                 keyboardType: TextInputType.emailAddress,
//                 validator: (value) {
//                   if (!_hasSubmitted) return null;
//                   if (value == null || value.isEmpty) {
//                     return AppLocalizations.of(context)!.translate('email_required');
//                   }
//                   if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
//                     return AppLocalizations.of(context)!.translate('invalid_email_format');
//                   }
//                   return null;
//                 },
//                 onChanged: (value) {
//                   if (_hasSubmitted) {
//                     _formKey.currentState?.validate();
//                   }
//                 },
//                 textInputAction: TextInputAction.done,
//               ),
//             ),
//           ),
//
//           SizedBox(height: 40.h),
//
//           // RESET PASSWORD BUTTON
//           SlideInWidget(
//             delay: 200,
//             child: ResetPasswordButton(
//               isLoading: _isLoading,
//               themeProvider: themeProvider,
//               onPressed: _resetPassword,
//             ),
//           ),
//
//           SizedBox(height: 25.h),
//
//           FadeInWidget(
//             delay: 300,
//             child: BackToLoginButton(
//               onTap: () => Navigator.pop(context),
//               themeProvider: themeProvider,
//             ),
//           ),
//
//           SizedBox(height: _keyboardVisible ? 20.h : 25.h),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: false,
//       child: Scaffold(
//         resizeToAvoidBottomInset: true,
//         body: Consumer<AppThemeProvider>(
//           builder: (context, themeProvider, child) {
//             return Container(
//               width: double.infinity,
//               height: double.infinity,
//               decoration: BoxDecoration(
//                 gradient: themeProvider.isDarkMode
//                     ? LinearGradient(
//                   colors: [
//                     Color(0xFF0A0F1C),
//                     Color(0xFF1A1F2C),
//                     Color(0xFF2A2F3C),
//                   ],
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   stops: [0.0, 0.6, 1.0],
//                 )
//                     : LinearGradient(
//                   colors: [
//                     AppColors.primaryColor,
//                     Color(0xFF4A8FB9),
//                     AppColors.secondaryColor,
//                   ],
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   stops: [0.0, 0.7, 1.0],
//                 ),
//               ),
//               child: SafeArea(
//                 bottom: false,
//                 child: KeyboardListener(
//                   focusNode: FocusNode(),
//                   onKeyEvent: (KeyEvent event) {
//                     if (event is KeyDownEvent) {
//                       if (event.logicalKey == LogicalKeyboardKey.enter ||
//                           event.logicalKey == LogicalKeyboardKey.numpadEnter) {
//                         if (_emailFocusNode.hasFocus) {
//                           _emailFocusNode.unfocus();
//                           _resetPassword();
//                         }
//                       }
//                     }
//                   },
//                   child: LayoutBuilder(
//                     builder: (context, constraints) {
//                       return SingleChildScrollView(
//                         controller: _scrollController,
//                         physics: _keyboardVisible
//                             ? const ClampingScrollPhysics()
//                             : const NeverScrollableScrollPhysics(),
//                         child: ConstrainedBox(
//                           constraints: BoxConstraints(
//                             minHeight: constraints.maxHeight,
//                           ),
//                           child: IntrinsicHeight(
//                             child: Column(
//                               children: [
//                                 SizedBox(height: 20.h),
//                                 _buildHeader(context),
//
//                                 // Spacer to push form to bottom when no keyboard
//                                 if (!_keyboardVisible)
//                                   Expanded(
//                                     child: SizedBox(),
//                                   ),
//
//                                 // Form at the bottom
//                                 _buildForgotPasswordForm(context),
//                               ],
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }