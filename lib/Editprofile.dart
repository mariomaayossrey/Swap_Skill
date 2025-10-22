import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class EditProfile extends StatelessWidget {
  const EditProfile({super.key});

  @override
  Widget build(BuildContext context) {
    const Color topColor = Color(0xFF6CA6CD); // Light Steel Blue
    const Color bottomColor = Color(0xFFB2EBE0); // Mint shade
    const Color buttonColor = Color(0xFF6CA6CD);
    const Color accentColor = Color(0xFF4A90A4);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [bottomColor, topColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              child: Column(
                children: [
                  // Title with animation
                  const Text(
                    'Edit Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: -0.5, curve: Curves.easeOutCubic),

                  const SizedBox(height: 30),

                  // Profile Picture with enhanced styling
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.8),
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 56,
                            backgroundImage: AssetImage('assets/images/profile.png'),
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Icon(Icons.edit_rounded, color: buttonColor, size: 22),
                      ),
                    ],
                  )
                      .animate()
                      .scale(duration: 600.ms, curve: Curves.easeOutBack)
                      .fadeIn(duration: 500.ms),

                  const SizedBox(height: 40),

                  // Enhanced Card container
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Username with enhanced styling - FIXED
                        _buildEnhancedTextField(
                          icon: Icons.person_outline_rounded,
                          label: 'Username',
                          hint: 'Enter your username',
                          color: topColor,
                        ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(duration: 400.ms),

                        const SizedBox(height: 20),

                        // Email with enhanced styling - FIXED
                        _buildEnhancedTextField(
                          icon: Icons.email_rounded,
                          label: 'Email',
                          hint: 'Enter your email',
                          color: topColor,
                        ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(duration: 400.ms),

                        const SizedBox(height: 20),

                        // Skills with enhanced styling - FIXED
                        _buildEnhancedTextField(
                          icon: Icons.lightbulb_outline_rounded,
                          label: 'Skills',
                          hint: 'Add your skills',
                          color: topColor,
                        ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(duration: 400.ms),

                        const SizedBox(height: 20),

                        // Bio with enhanced styling - FIXED
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.grey[300]!,
                            ),
                          ),
                          child: const TextField(
                            maxLines: 4,
                            decoration: InputDecoration(
                              labelText: 'Bio',
                              labelStyle: TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                              hintText: 'Tell us about yourself...',
                              hintStyle: TextStyle(
                                color: Colors.grey,
                              ),
                              prefixIcon: Icon(Icons.description_rounded),
                              filled: true,
                              fillColor: Colors.transparent,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 18,
                              ),
                            ),
                          ),
                        ).animate().slideX(begin: -0.3, duration: 500.ms).fadeIn(duration: 400.ms),
                      ],
                    ),
                  ).animate().slideY(begin: 0.5, duration: 700.ms, curve: Curves.easeOutCubic).fadeIn(duration: 600.ms),

                  const SizedBox(height: 35),

                  // Enhanced Save Button - FIXED
                  Container(
                    width: double.infinity,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [topColor, accentColor],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: topColor.withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        // Show success snackbar
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'Profile updated successfully!',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            backgroundColor: topColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );

                        // Navigate back after a short delay
                        Future.delayed(const Duration(milliseconds: 1500), () {
                          Navigator.pop(context);
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.save_rounded, color: Colors.white, size: 22),
                          SizedBox(width: 10),
                          Text(
                            'Save Changes',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack).fadeIn(duration: 400.ms),

                  const SizedBox(height: 20),

                  // Cancel Button - FIXED
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        side: BorderSide(
                          color: Colors.white.withOpacity(0.5),
                          width: 1.5,
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ).animate().fadeIn(duration: 400.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Enhanced TextField widget - FIXED
  Widget _buildEnhancedTextField({
    required IconData icon,
    required String label,
    required String hint,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey[300]!,
        ),
      ),
      child: TextField(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
          hintText: hint,
          hintStyle: const TextStyle(
            color: Colors.grey,
          ),
          prefixIcon: Icon(icon, color: color),
          filled: true,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
        ),
      ),
    );
  }
}