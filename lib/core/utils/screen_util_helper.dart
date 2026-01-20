import 'package:flutter/services.dart';

class Helpers {

  static Future<bool> isConnectedToInternet() async {
    const channel = MethodChannel('app.network/utils');
    try {
      return await channel.invokeMethod<bool>('isConnected') ?? false;
    } on PlatformException catch (e) {
      print('Error checking internet connection: $e');
      return false;
    }
  }

}