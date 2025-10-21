import 'package:flutter/material.dart';

import 'Login.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _buttonController;
  late Animation<Offset> _logoSlideAnimation;
  late Animation<double> _logoFade;
  late Animation<double> _textFade;
  late Animation<double> _buttonFade;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Create curved animations and tweens for nicer transitions
    _logoSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOut));

    _logoFade = CurvedAnimation(parent: _logoController, curve: Curves.easeIn);
    _textFade = CurvedAnimation(parent: _textController, curve: Curves.easeIn);
    _buttonFade = CurvedAnimation(parent: _buttonController, curve: Curves.easeIn);

    // تشغيل الأنيميشن بالتتابع
    _startAnimations();
  }

  Future<void> _startAnimations() async {
    await _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    await _textController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    await _buttonController.forward();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color topColor = Color(0xFF6CA6CD); // Light Steel Blue
    const Color bottomColor = Color(0xFFB2EBE0); // Mint shade

    const mainColor = Color(0xFF5DADEC); 

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bottomColor, topColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Animation
              AnimatedSlide(
                offset: _logoController.isAnimating
                    ? const Offset(0, 0.2)
                    : Offset.zero,
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOut,
                child: FadeTransition(
                  opacity: _logoController,
                  child: Image.asset(
                    'assets/images/Logo_removeback.png', // ضع هنا مسار اللوجو بتاعك
                    width: 150,
                    height: 150,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Text Animation
              FadeTransition(
                opacity: _textController,
                child: const Text(
                  "Community Skills Exchange",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 1, 33, 59),
                  ),
                ),
              ),
              const SizedBox(height: 50),

              // Button Animation
              FadeTransition(
                opacity: _buttonController,
                child: ElevatedButton(
                  onPressed: () {

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Login(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: topColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 60,
                      vertical: 16,
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    "Get Started",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
          )
    );
  }
}
