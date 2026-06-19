
import 'package:flutter/material.dart';
import '../../utils/appResponsive/appResponsive.dart';
import '../../utils/appcolors/appcolors.dart';


class CustomTextFeildResturientSide extends StatefulWidget {
  final String hint;
  final bool isPassword;
  final TextEditingController controller;
  // final String? Function(String?) validator;
  final IconData prefixIcon;
  final String label;
  final IconData icon;
  final Function(String) onChanged;
  final TextInputType keyboardType;
  final bool readOnly;
  final int? maxLines; // Added maxLines property

  const CustomTextFeildResturientSide({super.key,
    required this.hint,
    required this.controller,
    required this.prefixIcon,
    this.isPassword = false,
    required this.label,
    required this.icon,
    required this.onChanged,
    this.keyboardType = TextInputType.text,
    this.readOnly = false,
    this.maxLines = 1,
  });

  @override
  State<CustomTextFeildResturientSide> createState() => _CustomTextFeildResturientSideState();
}

class _CustomTextFeildResturientSideState extends State<CustomTextFeildResturientSide> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          obscureText: widget.isPassword ? _obscure : false,
          maxLines: widget.isPassword ? 1 : widget.maxLines, // Support multi-line
          keyboardType: widget.keyboardType,
          readOnly: widget.readOnly,
          style: TextStyle(
            fontSize: context.rW(3.8),
            color: widget.readOnly ? Colors.grey.shade600 : Colors.black87,
          ),
          // validator: widget.validator,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(
              color: Colors.grey.shade600,
              fontSize: context.rW(3.8),
            ),
            prefixIcon: Icon(
              size: context.rW(5.5),
              widget.prefixIcon,
              color: AppColor.backgroundYellow,

            ),
            suffixIcon: widget.isPassword
                ? IconButton(
              icon: Icon(
                _obscure ? Icons.visibility_off : Icons.visibility,
                color: Colors.grey.shade400,
                size: context.rW(5),
              ),
              onPressed: () {
                setState(() {
                  _obscure = !_obscure;
                });
              },
            )
                : null,
            filled: true,
            fillColor: Colors.grey.shade100,
            // fillColor: Colors.white.withOpacity(0.1),
            contentPadding: EdgeInsets.symmetric(
              horizontal: context.rW(4),
              vertical: context.rH(2),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.rW(3)),
              borderSide: BorderSide(color: AppColor.backgroundYellow.withOpacity(0.2), width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.rW(3)),
              borderSide: BorderSide(color: AppColor.backgroundYellow.withOpacity(0.3), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.rW(3)),
              borderSide: BorderSide(color: AppColor.backgroundYellow, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.rW(3)),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.rW(3)),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}