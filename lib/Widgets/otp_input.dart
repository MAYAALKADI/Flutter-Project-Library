import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpInput extends StatefulWidget {
  final Function(String) onChanged; // تعريف الدالة التي ستُمرر الكود المدخل

  const OtpInput({
    super.key, required this.onChanged,
  });

  @override
  _OtpInputState createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  // إنشاء FocusNode للتحكم في التنقل بين الحقول
  FocusNode focusNode1 = FocusNode();
  FocusNode focusNode2 = FocusNode();
  FocusNode focusNode3 = FocusNode();
  FocusNode focusNode4 = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.max,
        children: [
          _buildOtpField(focusNode1, focusNode2),
          _buildOtpField(focusNode2, focusNode3),
          _buildOtpField(focusNode3, focusNode4),
          _buildOtpField(focusNode4, null), // لا حاجة للانتقال بعد هذا الحقل
        ],
      ),
    );
  }

  // هذه الدالة تُرجع الـ TextFormField مع onChanged
  Widget _buildOtpField(FocusNode currentFocus, FocusNode? nextFocus) {
    return SizedBox(
      height: 68,
      width: 64,
      child: TextFormField(
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        focusNode: currentFocus, // تعيين الـ FocusNode
        onChanged: (value) {
          widget.onChanged(value); // يتم تمرير القيمة المدخلة إلى onChanged
          if (value.length == 1 && nextFocus != null) {
            // الانتقال إلى الخانة التالية بعد إدخال الرقم
            FocusScope.of(context).requestFocus(nextFocus);
          }
        },
        style: const TextStyle(
          color: Colors.black,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  void dispose() {
    // تنظيف الـ FocusNodes عند التخلص من الويجت
    focusNode1.dispose();
    focusNode2.dispose();
    focusNode3.dispose();
    focusNode4.dispose();
    super.dispose();
  }
}

