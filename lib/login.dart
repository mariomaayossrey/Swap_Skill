import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:swapskill/services/auth_services.dart';

class LoginPage extends StatefulWidget{
  const LoginPage({super.key});


  @override
  _LoginPageState createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage>{

  AuthService authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Row(
          children: [
            ClipRRect(
              child: Container(
                width: 80,
                height: 30,
                child: MaterialButton(
                  onPressed: authService.signInWithGoogle,
                child: Image.asset("assets/images.png"),),
              ),
            )
          ]
        ),
      ),
    );
  }
}
