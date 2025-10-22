import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/strings.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/auth/screens/register_screen.dart';

import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../cubit/auth_state.dart';

class LoginScreen extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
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

                    // Login Card
                    Container(
                      padding: const EdgeInsets.all(25),
                      decoration: AppStyles.cardDecoration,
                      child: Column(
                        children: [
                          CustomTextField(
                            label: AppStrings.email,
                            prefixIcon: Icons.email_outlined,
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                          ).animate().slideX(begin: -0.3, duration: 400.ms).fadeIn(),

                          const SizedBox(height: 20),

                          CustomTextField(
                            label: AppStrings.password,
                            prefixIcon: Icons.lock_outline,
                            obscureText: true,
                            controller: passwordController,
                          ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(),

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
                                text: AppStrings.login, onPressed: () { },
                                // onPressed: state is AuthLoading
                                //     ? null
                                //     : () {
                                //   if (formKey.currentState!.validate()) {
                                //     context.read<AuthCubit>().signIn(
                                //       emailController.text.trim(),
                                //       passwordController.text.trim(),
                                //     );
                                //   }
                                // },
                                // isLoading: state is AuthLoading,
                              ).animate().scale(duration: 400.ms).fadeIn();
                            },
                          ),

                          const SizedBox(height: 20),

                          CustomButton(
                            text: AppStrings.signUp,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) =>  RegisterScreen()),
                              );
                            },
                            isOutlined: true,
                            backgroundColor: AppColors.primaryColor,
                          ).animate().scale(duration: 400.ms).fadeIn(),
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