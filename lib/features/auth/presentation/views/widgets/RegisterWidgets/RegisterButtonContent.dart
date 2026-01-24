import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/localization/app_localizations.dart';

class RegisterButtonContent extends StatelessWidget {
  final bool canSubmit;

  const RegisterButtonContent({
    Key? key,
    required this.canSubmit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppLocalizations.of(context)!.translate('sign_up') ?? 'Sign Up',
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
    );
  }
}