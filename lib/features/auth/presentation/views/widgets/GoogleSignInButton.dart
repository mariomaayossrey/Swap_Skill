import 'package:flutter/material.dart';

import '../../../../../core/constants/colors.dart';
import '../../../../../core/providers/theme_provider.dart';
import '../../cubit/AuthCubit.dart';
import '../../cubit/AuthState.dart';
import 'ForgotPasswordWidgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';


class GoogleSignInButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SlideInWidget(
      delay: 500,
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final loading = state is AuthLoading && state.type == 'google';
          return Consumer<AppThemeProvider>(
            builder: (context, themeProvider, child) {
              return _buildGoogleButton(context, themeProvider, loading);
            },
          );
        },
      ),
    );
  }

  Widget _buildGoogleButton(BuildContext context, AppThemeProvider themeProvider, bool loading) {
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
                    themeProvider.isDarkMode
                        ? AppColors.darkPrimaryColor
                        : AppColors.primaryColor,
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
}
