import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:snorelytics/colors.dart';
import 'package:snorelytics/screens/home_screen.dart';
import 'package:snorelytics/screens/report_screen.dart';
import 'package:snorelytics/screens/settings.dart';
import 'package:snorelytics/screens/sleep_score.dart';
import 'package:snorelytics/services/audio_service.dart';

import '../login.dart';

class BottomNavbar extends StatefulWidget {
  BottomNavbar();

  @override
  State<BottomNavbar> createState() => _BottomNavbarState();
}

class _BottomNavbarState extends State<BottomNavbar> {
  List<SnoreDataPoint> chartData = [];
  @override
  Widget build(BuildContext context) {
    PersistentTabController _controller;
    _controller = PersistentTabController(initialIndex: 0);

    return StreamBuilder(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        User? user = snapshot.data;
        if (user != null) {
          return PersistentTabView(
            controller: _controller,

            backgroundColor: Colors.white,
            gestureNavigationEnabled: true,
            // Default is Colors.white.
            handleAndroidBackButtonPress: true,
            // Default is true.
            resizeToAvoidBottomInset: true,
            // This needs to be true if you want to move up the screen when keyboard appears. Default is true.
            stateManagement: true,

            // Default is true.
            popAllScreensOnTapOfSelectedTab: true,

            // Recommended to set 'resizeToAvoidBottomInset' as true while using this argument. Default is true.
            screenTransitionAnimation: ScreenTransitionAnimation(
              // Screen transition animation on change of selected tab.
              curve: Curves.ease,
              duration: Duration(milliseconds: 200),
            ),
            tabs:
                // type!=""?
                // type=='owner'?
                [
                  PersistentTabConfig(
                    screen: HomeScreen(),
                    item: ItemConfig(
                      icon: FaIcon(
                        FontAwesomeIcons.home, // Access icon from the library
                        color: AppColors.button,
                        size: 30,
                      ),
                      title: "Home",
                      activeForegroundColor: AppColors.button,
                    ),
                  ),
                  PersistentTabConfig(
                    screen: ReportScreen(data: chartData),
                    item: ItemConfig(
                      icon: FaIcon(
                        FontAwesomeIcons
                            .chartLine, // Access icon from the library
                        color: AppColors.button,
                        size: 30,
                      ),
                      title: "Report",
                      activeForegroundColor: AppColors.button,
                    ),
                  ),

                  PersistentTabConfig(
                    screen: SleepScoreScreen(),
                    item: ItemConfig(
                      icon: FaIcon(
                        FontAwesomeIcons.moon, // Access icon from the library
                        color: AppColors.button,
                        size: 30,
                      ),
                      title: "Score",
                      activeForegroundColor: AppColors.button,
                    ),
                  ),

                  PersistentTabConfig(
                    screen: SettingsScreen(),
                    item: ItemConfig(
                      icon: FaIcon(
                        FontAwesomeIcons.gear, // Access icon from the library
                        color: AppColors.button,
                        size: 30,
                      ),
                      title: "Settings",
                      activeForegroundColor: AppColors.button,
                    ),
                  ),
                ],
            navBarBuilder: (navBarConfig) =>
                Style2BottomNavBar(navBarConfig: navBarConfig),
          );
        } else {
          return Login();
        }
      },
    );
  }
}
