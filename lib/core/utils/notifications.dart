import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

class FCMServices {

  static const String _serviceAccountPath =
      'assets/notification/swapskill-aae85-e10204300092.json';


  Future<void> sendTopicNotification({
    required String topic,
    required String title,
    required String body,
  }) async {

    final jsonString = await rootBundle.loadString(_serviceAccountPath);

    final serviceAccount = jsonDecode(jsonString);
    final projectId = serviceAccount['project_id'];

    final credentials = ServiceAccountCredentials.fromJson(serviceAccount);
    final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];
    final client = await clientViaServiceAccount(credentials, scopes);
    final accessToken = client.credentials.accessToken.data;

    final url = Uri.parse(
      'https://fcm.googleapis.com/v1/projects/$projectId/messages:send',
    );

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "message": {
          "topic": topic,
          "notification": {
            "title": title,
            "body": body,
          },
          "android": {"priority": "high"},
          "apns": {
            "headers": {"apns-priority": "10"},
          },
        },
      }),
    );

    print('FCM Topic Response (${response.statusCode}): ${response.body}');
  }

  /// Send notification to a DEVICE TOKEN
  Future<void> sendTokenNotification({
    required String token,
    required String title,
    required String body,
  }) async {

    final jsonString = await rootBundle.loadString(_serviceAccountPath);

    final serviceAccount = jsonDecode(jsonString);
    final projectId = serviceAccount['project_id'];

    final credentials = ServiceAccountCredentials.fromJson(serviceAccount);
    final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];
    final client = await clientViaServiceAccount(credentials, scopes);
    final accessToken = client.credentials.accessToken.data;

    final url = Uri.parse(
      'https://fcm.googleapis.com/v1/projects/$projectId/messages:send',
    );

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "message": {
          "token": token,
          "notification": {
            "title": title,
            "body": body,
          },
          "android": {"priority": "high"},
          "apns": {
            "headers": {"apns-priority": "10"},
          },
        },
      }),
    );

    print('FCM Token Response (${response.statusCode}): ${response.body}');
  }

}