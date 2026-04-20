import 'package:carousel_indicator/carousel_indicator.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:snorelytics/colors.dart';

import 'login.dart';

class Landingscreen extends StatefulWidget {
  const Landingscreen({super.key});

  @override
  State<Landingscreen> createState() => _LandingscreenState();
}

class _LandingscreenState extends State<Landingscreen> {
  int page_index = 0;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Container(
          height: 100.h,
          width: 100.w,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF2E4ED8),
                Color(0xFF4361EE),
                Color(0xFF6F86F5),
                Color(0xFFA5B4FC),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              Spacer(),
              Container(
                width: 80.w,
                height: 450,
                child: PageView(
                  onPageChanged: (int index) async {
                    setState(() {
                      page_index = index;
                    });
                  },
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text(
                          'Monitor Your Snoring in Real-Time',
                          style: GoogleFonts.lato(
                            fontSize: 25,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Container(
                          width: 390,
                          height: 237,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage('images/landing-image.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Text(
                          'Track your snoring patterns while you sleep using advanced audio detection technology',
                          style: GoogleFonts.lato(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),

                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text(
                          'Analyze Sleep & Snoring Patterns',
                          style: GoogleFonts.lato(
                            fontSize: 25,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Container(
                          width: 390,
                          height: 237,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage('images/landing-image2.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Text(
                          'Get detailed insights and reports to understand your sleep quality and snoring habits',
                          style: GoogleFonts.lato(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),

                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text(
                          'Improve Your Sleep Health',
                          style: GoogleFonts.lato(
                            fontSize: 25,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Container(
                          width: 390,
                          height: 237,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage('images/landing3.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Text(
                          'Receive smart tips and recommendations to reduce snoring and enjoy better sleep',
                          style: GoogleFonts.lato(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              CarouselIndicator(
                count: 3,
                color: Colors.white,
                activeColor: Colors.black,
                index: page_index,
              ),

              Spacer(),
              Container(
                height: 40,
                width: 277,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Login()),
                    );
                  },
                  child: Row(
                    children: [
                      Spacer(),
                      Text(
                        "Get Started",
                        style: GoogleFonts.lato(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Spacer(),
                    ],
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                  ),
                ),
              ),
              SizedBox(height: 39),
            ],
          ),
        ),
      ),
    );
  }
}
