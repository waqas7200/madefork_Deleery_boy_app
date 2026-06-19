
import 'package:flutter/material.dart';

import '../../utils/appResponsive/appResponsive.dart';
import '../../utils/appcolors/appcolors.dart';


class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool useGradient; // Kya gradient background use karna hai ya plain color?
  final Color? backgroundColor;
  final Color? loadingBackgroundColor;
  final Color? textColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.useGradient = true, // By default blue gradient chalega
    this.backgroundColor,
    this.loadingBackgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    // Make sure APPResponsive is initialized
    APPResponsive.init(context);

    // Agar loading ho rahi ho to background grey.shade200 ho jayega, warna user-defined ya grey.shade100
    final currentBgColor = isLoading
        ? (loadingBackgroundColor ?? Colors.grey.shade200)
        : (backgroundColor ?? Colors.grey.shade100);

    final double btnWidth = context.rW(88);
    final double btnHeight = context.rH(6.5);

    return Container(
      width: btnWidth,
      height: btnHeight,
      decoration: useGradient && !isLoading
          ? BoxDecoration(
        gradient: AppColor.yellowGradient, // Default Yellow/Amber Linear Gradient
        borderRadius: BorderRadius.circular(context.rW(3)),
      )
          : null, // Agar gradient nahi chahiye ya loading ho rahi ho to plain color chalega
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          // Agar useGradient true hai aur loading nahi hai to background transparent rahega taake container ka gradient dikhe
          backgroundColor: useGradient && !isLoading ? Colors.transparent : currentBgColor,
          shadowColor: Colors.transparent,
          elevation: 0,
          fixedSize: Size(btnWidth, btnHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.rW(3)),
          ),
        ),
        // Loading ke dauran onPressed ko null nahi kiya taake custom background color (grey.shade200) barkarar rahe
        onPressed: isLoading ? () {} : onPressed,
        child: isLoading
            ? SizedBox(
          height: context.rW(5),
          width: context.rW(5),
          child: CircularProgressIndicator(
            color: textColor ?? Colors.black54, // Loading indicator color
            strokeWidth: 2,
          ),
        )
            : Text(
          text,
          style: TextStyle(
            color: useGradient ? Colors.white : (textColor ?? Colors.black54),
            fontWeight: FontWeight.bold,
            fontSize: APPResponsive.fs(4.2, min: 14, max: 18),
          ),
        ),
      ),
    );
  }
}