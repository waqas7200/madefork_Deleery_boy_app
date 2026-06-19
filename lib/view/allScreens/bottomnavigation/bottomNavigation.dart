import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:line_icons/line_icons.dart';

import '../../../controller/botomNavigtioncontroller/bottomNavigatincontrller.dart';
import '../../utils/appResponsive/appResponsive.dart';
import '../../utils/appcolors/appcolors.dart';


import '../homeScreen/homeScreen.dart';
import '../orderTrackingScreen/orderTrackingScreen.dart';
import '../earningsScreen/earningsScreen.dart';
import '../settingsScreen/settingsScreen.dart';

class MainNavigation extends StatelessWidget {
  final NavController navCtrl = Get.put(NavController());

  final List<Widget> screens = [
    HomeScreen(),
    OrderTrackingScreen(),
    EarningsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Initialize the responsive helper
    APPResponsive.init(context);

    return Scaffold(
      body: Obx(() => screens[navCtrl.selectedIndex.value]),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColor.backgroundBlue.withOpacity(0.12), // Beautiful soft green/teal
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: context.rW(3.5),
            right: context.rW(3.5),
            top: context.rH(1.5),
            bottom: context.rH(3.2), // Raised bottom padding to push icons up away from system navigation
          ),
          child: GNav(
            rippleColor: AppColor.backgroundBlue.withOpacity(0.2),
            hoverColor: AppColor.backgroundBlue.withOpacity(0.1),
            gap: context.rW(1.8), // Responsive gap to prevent overflows
            activeColor: AppColor.backgroundYellow, // Gold/yellow color
            iconSize: APPResponsive.fs(6, min: 20, max: 24), // Responsive icon size
            padding: EdgeInsets.symmetric(
              horizontal: context.rW(4), // Responsive inner tab padding
              vertical: context.rH(1.2),
            ),
            duration: Duration(milliseconds: 400),
            tabBackgroundColor: AppColor.backgroundYellow.withOpacity(0.15), // Soft gold background for active tab
            color: AppColor.backgroundBlue.withOpacity(0.7), // Soft teal color for unselected tabs
            tabs: [
              GButton(icon: LineIcons.home, text: 'Home'),
              GButton(icon: Icons.map_outlined, text: 'Map'),
              GButton(icon: LineIcons.wallet, text: 'Earnings'),
              GButton(icon: LineIcons.cog, text: 'Settings'),
            ],
            selectedIndex: navCtrl.selectedIndex.value,
            onTabChange: (index) {
              navCtrl.changeIndex(index);
            },
          ),
        ),
      ),
    );
  }
}