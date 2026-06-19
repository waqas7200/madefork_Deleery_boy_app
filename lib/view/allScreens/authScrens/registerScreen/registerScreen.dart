
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../controller/authController/authController.dart';

import '../../../components/customTexormFeld/customTexformfeld.dart';
import '../../../components/custombuton/custombutton.dart';
import '../../../utils/appResponsive/appResponsive.dart';
import '../../../utils/appcolors/appcolors.dart';

import '../loginScreen/loginScreen.dart';

class RegisterPage extends StatelessWidget {
  final controller = Get.find<AuthController>();

  RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColor.mainGradient,
        ),
        padding: EdgeInsets.symmetric(horizontal: APPResponsive.width(5.5)),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(height: APPResponsive.height(13)), // spacer for transparent app bar
                Image.asset(
                  'assets/spalshScreenImage.png',
                  width: APPResponsive.width(42),
                  height: APPResponsive.width(42),
                ),
                SizedBox(height: APPResponsive.height(2)),
                Text(
                  "Create Account",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: APPResponsive.fs(6.5, min: 22, max: 32),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: APPResponsive.height(3.5)),

                // Email
                CustomTextFeildResturientSide(
                  hint: 'Enter email',
                  controller: controller.signupEmailCont,
                  prefixIcon: Icons.email,
                  label: 'Email',
                  icon: Icons.lock,
                  onChanged: (v) {},
                ),

                SizedBox(height: APPResponsive.height(2.5)),

                // Password
                CustomTextFeildResturientSide(
                  hint: 'Enter Password',
                  controller: controller.signupPassCont,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  label: 'Password',
                  icon: Icons.lock,
                  onChanged: (v) => controller.password.value = v,
                ),

                SizedBox(height: APPResponsive.height(4)),

                // Register Button
                Obx(() => CustomButton(
                  text: 'Register',
                  isLoading: controller.isLoading.value,
                  onPressed: () {
                    // simple extracted name
                    String extractedName =
                    controller.signupEmailCont.text.isNotEmpty
                        ? controller.signupEmailCont.text.split('@')[0]
                        : "New User";

                    // ✅ FIX: only 1 parameter pass
                    controller.signupUser(extractedName);
                  },
                )),

                SizedBox(height: APPResponsive.height(2.5)),

                TextButton(
                  onPressed: () => Get.toNamed('/login'),
                  child: const Text(
                    "Already have an account? Login",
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