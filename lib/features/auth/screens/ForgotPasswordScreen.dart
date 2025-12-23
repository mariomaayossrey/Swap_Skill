import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/widgets/custom_button.dart';
import 'package:swapskill/widgets/custom_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Color _getTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue;
  }

  Color _getCardColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode ? AppColors.darkCard : Colors.white;
  }

  Color _getHintTextColor(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    return themeProvider.isDarkMode
        ? AppColors.darkText.withOpacity(0.6)
        : Colors.grey.shade600;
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

        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.scale,
          title: AppLocalizations.of(context)!.translate('success'),
          desc: AppLocalizations.of(context)!.translate('reset_link_sent'),
          btnOkOnPress: () {},
          btnOkColor: Colors.green,
          dismissOnTouchOutside: true,
        ).show();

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
          message = AppLocalizations.of(context)!.translate('email_not_found_description');
        } else if (e.code == 'invalid-email') {
          title = AppLocalizations.of(context)!.translate('email_invalid');
          message = AppLocalizations.of(context)!.translate('email_invalid_description');
        } else if (e.code == 'network-request-failed') {
          title = AppLocalizations.of(context)!.translate('network_error');
          message = AppLocalizations.of(context)!.translate('network_error_description');
        } else if (e.code == 'too-many-requests') {
          title = AppLocalizations.of(context)!.translate('too_many_requests');
          message = AppLocalizations.of(context)!.translate('too_many_requests_description');
        } else {
          title = AppLocalizations.of(context)!.translate('error');
          message = e.message ?? AppLocalizations.of(context)!.translate('something_went_wrong');
        }

        // Show AwesomeDialog for error
        AwesomeDialog(
          context: context,
          dialogType: dialogType,
          animType: AnimType.scale,
          title: title,
          desc: message,
          btnOkOnPress: () {},
          btnOkColor: Colors.red,
          dismissOnTouchOutside: true,
        ).show();
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        // Show generic error dialog
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.scale,
          title: AppLocalizations.of(context)!.translate('error'),
          desc: AppLocalizations.of(context)!.translate('something_went_wrong'),
          btnOkOnPress: () {},
          btnOkColor: Colors.red,
          dismissOnTouchOutside: true,
        ).show();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height = media.size.height;
    final width = media.size.width;
    final isTablet = width > 600;
    final themeProvider = Provider.of<AppThemeProvider>(context);

    double basePadding = isTablet ? 40 : 20;

    return Scaffold(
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
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Back Button
                        Row(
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
                          ],
                        ),
                        SizedBox(height: height * 0.02),

                        // Lock Icon
                        Container(
                          width: isTablet ? 120 : 80,
                          height: isTablet ? 120 : 80,
                          decoration: BoxDecoration(
                            color: _getCardColor(context).withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _getTextColor(context).withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.lock_reset_rounded,
                            color: _getTextColor(context),
                            size: isTablet ? 50 : 35,
                          ),
                        ).animate().scale(duration: 500.ms).fadeIn(),
                        SizedBox(height: height * 0.03),

                        // Title
                        Text(
                          AppLocalizations.of(context)!.translate('forgot_password'),
                          style: TextStyle(
                            color: _getTextColor(context),
                            fontSize: isTablet ? 32 : 24,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Tajawal',
                          ),
                          textAlign: TextAlign.center,
                        ).animate().fadeIn(duration: 400.ms),
                        SizedBox(height: height * 0.02),

                        // Description
                        Text(
                          AppLocalizations.of(context)!.translate('reset_password_description'),
                          style: AppStyles.bodySmall.copyWith(
                            color: _getTextColor(context).withOpacity(0.8),
                            fontSize: isTablet ? 16 : 14,
                            fontFamily: 'Tajawal',
                          ),
                          textAlign: TextAlign.center,
                        ).animate().fadeIn(duration: 500.ms),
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
                              SizedBox(height: basePadding * 1.5),

                              // Reset Password Button
                              CustomButton(
                                text: AppLocalizations.of(context)!.translate('reset_password'),
                                onPressed: _isLoading ? () {} : _resetPassword,
                                isLoading: _isLoading,
                              ).animate().scale(duration: 400.ms).fadeIn(),

                              SizedBox(height: basePadding),

                              // Back to Login
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.translate('remember_password'),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: _getTextColor(context).withOpacity(0.7),
                                      fontFamily: 'Tajawal',
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Text(
                                      AppLocalizations.of(context)!.translate('back_to_login'),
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
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }
}