import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/strings.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/helpers/validators.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';

import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../cubit/auth_state.dart';

class RegisterScreen extends StatelessWidget {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.secondaryColor, AppColors.primaryColor],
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
                    // Logo
                    Image.asset(
                      'assets/images/Logo_removeback.png',
                      width: 120,
                      height: 120,
                    ).animate().scale(duration: 500.ms).fadeIn(),

                    const SizedBox(height: 10),

                    Text(
                      AppStrings.tagline,
                      style: AppStyles.bodySmall.copyWith(color: AppColors.darkBlue),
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
                            label: AppStrings.fullName,
                            prefixIcon: Icons.person,
                            controller: nameController,
                            validator: Validators.validateName,
                          ).animate().slideX(begin: -0.3, duration: 400.ms).fadeIn(),

                          const SizedBox(height: 20),

                          CustomTextField(
                            label: AppStrings.email,
                            prefixIcon: Icons.email,
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: Validators.validateEmail,
                          ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(),

                          const SizedBox(height: 20),

                          CustomTextField(
                            label: AppStrings.password,
                            prefixIcon: Icons.lock,
                            obscureText: true,
                            controller: passwordController,
                            validator: Validators.validatePassword,
                          ).animate().slideX(begin: -0.3, duration: 600.ms).fadeIn(),

                          const SizedBox(height: 20),

                          CustomTextField(
                            label: AppStrings.confirmPassword,
                            prefixIcon: Icons.lock_outline,
                            obscureText: true,
                            controller: confirmPasswordController,
                            validator: (value) => Validators.validateConfirmPassword(
                              value,
                              passwordController.text,
                            ),
                          ).animate().slideX(begin: -0.3, duration: 700.ms).fadeIn(),

                          const SizedBox(height: 30),

                          BlocConsumer<AuthCubit, AuthState>(
                            listener: (context, state) {
                              if (state is AuthError) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(state.message)),
                                );
                              }
                            },
                            builder: (context, state) {
                              return CustomButton(
                                text: AppStrings.register,
                                // onPressed: state is AuthLoading
                                //     ? null
                                //     : () {
                                //   if (formKey.currentState!.validate()) {
                                //     context.read<AuthCubit>().signUp(
                                //       emailController.text.trim(),
                                //       passwordController.text.trim(),
                                //       nameController.text.trim(),
                                //     );
                                //   }
                                // },
                                isLoading: state is AuthLoading, onPressed: () {  },
                              ).animate().scale(duration: 400.ms).fadeIn();
                            },
                          ),

                          const SizedBox(height: 20),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppStrings.alreadyHaveAccount,
                                style: AppStyles.bodySmall.copyWith(color: AppColors.white),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Text(
                                  AppStrings.login,
                                  style: AppStyles.bodySmall.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.bold,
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
    );
  }
}