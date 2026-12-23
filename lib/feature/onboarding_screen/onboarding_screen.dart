import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shopping_app/core/routes/app_routes.dart';
import 'package:shopping_app/feature/onboarding_screen/widget/custom_slider_image.dart';
import '../../core/widget/button_1.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.15,
            vertical: 12,
          ),
          // Keeps the bar as tall as the button instead of the whole screen.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Button1(
                text: 'Get Started',
                onTab: () {
                  Navigator.pushReplacementNamed(context, AppRoutes.login);
                },
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: screenHeight * 0.03),
              SizedBox(
                height: screenHeight * 0.45,
                child: const CustomSliderImage(),
              ),

              SizedBox(height: screenHeight * 0.04),

              Column(
                children: [
                  Text(
                    'Find Your',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.bodoniModa(
                      fontSize: screenWidth * 0.1,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      height: 1,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    'Best Style',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.bodoniModa(
                      fontSize: screenWidth * 0.1,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),

              SizedBox(height: screenHeight * 0.015),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
                child: Text(
                  'Join and discover the best style\naccording to your passion',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: screenWidth * 0.050,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey,
                    height: 1.5,
                    letterSpacing: -0.7,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}
