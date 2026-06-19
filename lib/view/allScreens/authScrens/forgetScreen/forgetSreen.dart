
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../controller/authController/authController.dart';

import '../../../components/customTexormFeld/customTexformfeld.dart';
import '../../../components/custombuton/custombutton.dart';
import '../../../utils/appResponsive/appResponsive.dart';
import '../../../utils/appcolors/appcolors.dart';

class ForgetPasswordScreen extends StatelessWidget {
  ForgetPasswordScreen({super.key});

  final controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColor.mainGradient,
        ),
        padding: EdgeInsets.symmetric(horizontal: APPResponsive.width(5.5)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: APPResponsive.height(15)),
              Image.asset(
                'assets/spalshScreenImage.png',
                width: APPResponsive.width(42),
                height: APPResponsive.width(42),
              ),
              SizedBox(height: APPResponsive.height(2.5)),
              Text(
                "Forget Password",
                style: TextStyle(
                  fontSize: APPResponsive.fs(6.5, min: 22, max: 32),
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              SizedBox(height: APPResponsive.height(3.5)),

              // EMAIL FIELD (login email reuse)
              CustomTextFeildResturientSide(
                hint: 'Enter email',
                controller: controller.loginEmailCont,
                prefixIcon: Icons.email,
                label: 'Email',
                icon: Icons.lock,
                onChanged: (v) {},
              ),

              SizedBox(height: APPResponsive.height(3.5)),

              // SEND BUTTON
              Obx(
                    () => CustomButton(
                  text: "Send Reset Email",
                  isLoading: controller.isLoading.value,
                  onPressed: () {
                    controller.forgetPassword(); // ✅ CONNECTED
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}