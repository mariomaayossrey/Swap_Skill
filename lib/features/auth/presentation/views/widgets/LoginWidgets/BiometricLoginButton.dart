import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../cubit/AuthCubit.dart';

class BiometricLoginButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.fingerprint, size: 32),
      onPressed: () async {
        final cubit = context.read<AuthCubit>();
        final enabled = await cubit.getBiometricStatus();

        if (enabled) {
          await cubit.loginWithBiometric();
        } else {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Fingerprint Not Enabled'),
              content: Text('Please enable fingerprint login from settings first.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel'),
                ),
              ],
            ),
          );
        }
      },
    );
  }
}