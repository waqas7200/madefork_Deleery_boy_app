

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controller/authController/authController.dart';
import '../../../components/customTexormFeld/customTexformfeld.dart';
import '../../../components/custombuton/custombutton.dart';
import '../../../utils/appResponsive/appResponsive.dart';
import '../../../utils/appcolors/appcolors.dart';
import '../forgetScreen/forgetSreen.dart';
import '../registerScreen/registerScreen.dart';

class loginpage extends StatelessWidget {
  loginpage({super.key});

  final controller = Get.find<AuthController>(); // ✅ FIXED (no duplicate controller)

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColor.mainGradient,
        ),
        padding: EdgeInsets.all(APPResponsive.width(5.5)),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Image.asset(
                  'assets/spalshScreenImage.png',
                  width: APPResponsive.width(42),
                  height: APPResponsive.width(42),
                ),
                SizedBox(height: APPResponsive.height(2.5)),
                Text(
                  "Welcome Back",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: APPResponsive.fs(6.5, min: 22, max: 32),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: APPResponsive.height(3.5)),

                // EMAIL
                CustomTextFeildResturientSide(
                  hint: 'Enter email',
                  controller: controller.loginEmailCont,
                  prefixIcon: Icons.email,
                  label: 'Email',
                  icon: Icons.lock,
                  onChanged: (v) {},
                ),

                SizedBox(height: APPResponsive.height(2.5)),

                // PASSWORD
                CustomTextFeildResturientSide(
                  hint: 'Enter Password',
                  controller: controller.loginPassCont,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  label: 'Password',
                  icon: Icons.lock,
                  onChanged: (v) => controller.password.value = v,
                ),

                SizedBox(height: APPResponsive.height(2.5)),

                // FORGOT PASSWORD
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Get.toNamed('/forgetPassword'),
                    child: const Text(
                      "Forgot Password?",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),

                SizedBox(height: APPResponsive.height(2.5)),

                // LOGIN BUTTON
                Obx(
                      () => CustomButton(
                    text: 'Login',
                    isLoading: controller.isLoading.value,
                    onPressed: () {
                      controller.login(); // ✅ FULLY CONNECTED
                    },
                  ),
                ),

                SizedBox(height: APPResponsive.height(2.5)),

                // REGISTER NAVIGATION
                TextButton(
                  onPressed: () => Get.toNamed('/register'),
                  child: const Text(
                    "Don't have an account? Sign Up",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}