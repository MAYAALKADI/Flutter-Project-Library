import 'package:flutter/material.dart';

class WelcomeButton extends StatelessWidget {
  const WelcomeButton(
      {super.key, this.buttonText, this.onTap, this.color, this.textColor});
  final String? buttonText;
  final Widget? onTap;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onTap != null) { // تحقق إذا كانت onTap ليست null
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (e) => onTap!,
            ),
          );
        } else {
          // إضافة إجراء في حال كانت onTap فارغة (مثال: طباعة رسالة خطأ)
          print("onTap is null!");
        }
      },
      child: Container(
        padding: const EdgeInsets.all(30.0),
        decoration: BoxDecoration(
          color: color ?? Colors.blue, // قيمة افتراضية للون في حال كانت null
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(50),
          ),
        ),
        child: Text(
          buttonText ?? "Button", // قيمة افتراضية للنص في حال كانت null
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
            color: textColor ?? Colors.white, // قيمة افتراضية للون النص
          ),
        ),
      ),
    );
  }
}



