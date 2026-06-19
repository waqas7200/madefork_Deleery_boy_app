import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:madefork_delevery_boy/view/allScreens/authScrens/forgetScreen/forgetSreen.dart';
import 'package:madefork_delevery_boy/view/allScreens/authScrens/loginScreen/loginScreen.dart';
import 'package:madefork_delevery_boy/view/allScreens/authScrens/otpScreen/otpScreen.dart';
import 'package:madefork_delevery_boy/view/allScreens/authScrens/registerScreen/registerScreen.dart';
import 'package:madefork_delevery_boy/view/allScreens/authScrens/splashScreen/splashScreen.dart';
import 'package:madefork_delevery_boy/view/allScreens/authScrens/profilescreen/profilesreen.dart';
import 'package:madefork_delevery_boy/view/allScreens/bottomnavigation/bottomNavigation.dart';
import 'package:madefork_delevery_boy/view/utils/appcolors/appcolors.dart';
import 'package:madefork_delevery_boy/view/allScreens/orderTrackingScreen/orderTrackingScreen.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'controller/authController/authController.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://omwgprcqjxyostiauhfm.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9td2dwcmNxanh5b3N0aWF1aGZtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg5ODgyODksImV4cCI6MjA5NDU2NDI4OX0.DitT6zikMHeTlJBJzw15Sl6ren6AN_NkK8_rlETPGZ0',
  );
  Get.put(AuthController()); // ✅ ADD THIS
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        primaryColor: Color(0xFF0D47A1), // Shade 900 ko primary banayein
        //scaffoldBackgroundColor: AppColor.scaffoldBackgroundgColor,
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF0D47A1),
          elevation: 0,
        ),
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: Color(0xFF0D47A1),
          secondary: AppColor.backgroundYellow, // Accent color
        ),
      ),
      home: const SplashScreen(),
// 2. Tamam screens ki list (GetX Routes)
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(name: '/login', page: () =>  loginpage()),
        GetPage(name: '/register', page: () =>  RegisterPage()),
        GetPage(name: '/forgetPassword', page: () =>  ForgetPasswordScreen()),
        GetPage(name: '/otp', page: () => const OTPScreen()),
        GetPage(name: '/mainNavigation', page: () =>  MainNavigation()),
        GetPage(name: '/profilePage', page: () =>  ProfilePage()),
        GetPage(name: '/orderTracking', page: ()=> OrderTrackingScreen()),
      ],
      //profilepage()
    );
  }
}