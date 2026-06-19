
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';


import '../../../../controller/authcontroller/authController.dart';
import '../../../components/customSnackbar/customSnackbar.dart';
import '../../../components/custombuton/custombutton.dart';
import '../../../utils/appResponsive/appResponsive.dart';
import '../../../utils/appcolors/appcolors.dart';

class OTPScreen extends StatefulWidget {
  // ❌ Constructor se 'required this.email' hata diya taake main.dart me error na aaye
  const OTPScreen({super.key});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final AuthController controller = Get.find<AuthController>();

  final List<TextEditingController> _controllers =
  List.generate(4, (_) => TextEditingController());

  final List<FocusNode> _focusNodes =
  List.generate(4, (_) => FocusNode());

  // 👇 Yahan variable bana diya jo hum initState me populate karenge
  String email = '';

  @override
  void initState() {
    super.initState();
    // 🧠 GetX pichli screen se bheja hua email yahan automatically catch kar lega
    if (Get.arguments != null) {
      email = Get.arguments as String;
    } else if (controller.loginEmailCont.text.trim().isNotEmpty) {
      email = controller.loginEmailCont.text.trim();
    }
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    super.dispose();
  }

  void _updateOtp(int index, String value) {
    if (value.isNotEmpty && index < 3) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    controller.otpCont.text =
        _controllers.map((e) => e.text).join();
  }

  @override
  Widget build(BuildContext context) {
    APPResponsive.init(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Get.back(),
          child: const Icon(CupertinoIcons.back, color: Colors.white),
        ),
        title: const Text('OTP Verification',
            style: TextStyle(color: Colors.white)),
      ),

      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColor.mainGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: APPResponsive.width(6),
            ),
            child: Column(
              children: [
                SizedBox(height: APPResponsive.height(4)),
                Image.asset(
                  'assets/spalshScreenImage.png',
                  width: APPResponsive.width(42),
                  height: APPResponsive.width(42),
                ),
                SizedBox(height: APPResponsive.height(2)),

                // 💡 Ab aap yahan bhejey gaye email ko show bhi karwa sakte hain agar chahein
                Text.rich(
                  TextSpan(
                    text: 'Enter Your OTP Sent To:\n',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                      fontSize: APPResponsive.width(3.8),
                    ),
                    children: [
                      TextSpan(
                        text: email.isNotEmpty ? email : 'your email',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColor.backgroundYellow,
                          fontSize: APPResponsive.width(4.2),
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: APPResponsive.height(5)),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) {
                    return Container(
                      width: APPResponsive.width(14),
                      height: APPResponsive.width(14),
                      margin: EdgeInsets.symmetric(
                          horizontal: APPResponsive.width(2)),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(APPResponsive.width(3)),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: TextFormField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          counterText: '',
                        ),
                        onChanged: (v) => _updateOtp(index, v),
                      ),
                    );
                  }),
                ),

                SizedBox(height: APPResponsive.height(5)),

                // VERIFY BUTTON
                Obx(
                      () => CustomButton(
                    text: "Verify",
                    isLoading: controller.isLoading.value,
                    onPressed: () {
                      String otp = controller.otpCont.text;

                      if (otp.length != 4) {
                        CustomSnackbar.showWarning(
                          title: "Error",
                          message: "Complete OTP enter karo",
                        );
                        return;
                      }

                      controller.verifyOtp();
                    },
                  ),
                ),

                SizedBox(height: APPResponsive.height(3)),

                // RESEND
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Didn't receive OTP? ",
                      style: TextStyle(color: Colors.white70),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        controller.forgetPassword();
                      },
                      child: Text(
                        "Resend",
                        style: TextStyle(
                          color: AppColor.backgroundYellow,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}