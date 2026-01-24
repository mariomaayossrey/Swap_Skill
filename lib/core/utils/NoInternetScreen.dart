import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:swapskill/core/utils/screen_util_helper.dart';

import '../../features/auth/presentation/screens/SplashScreen.dart';


class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('No Internet Connection'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final connected = await Helpers.isConnectedToInternet();
                if (connected && context.mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => SplashScreen()),
                  );
                }
              },
              child: const Text('Retry'),
            )
          ],
        ),
      ),
    );
  }
}
