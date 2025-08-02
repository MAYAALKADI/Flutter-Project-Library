import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';  // استيراد Dio
import 'package:untitled1/Screens/reset_password.dart';

class OTPScreen extends StatefulWidget {
  final String email;

  const OTPScreen({super.key, required this.email});

  @override
  _OTPScreenState createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final TextEditingController _controller1 = TextEditingController();
  final TextEditingController _controller2 = TextEditingController();
  final TextEditingController _controller3 = TextEditingController();
  final TextEditingController _controller4 = TextEditingController();
  String _message = '';
  Color _messageColor = Colors.black;
  String otpCode = '';
  String errorMessage = '';

  final Dio _dio = Dio();

  Future<void> _verifyOTP() async {
    otpCode = _controller1.text + _controller2.text + _controller3.text + _controller4.text;

    if (otpCode.isEmpty || otpCode.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Please enter the OTP code'.tr())),
      );
      return;
    }

    try {
      final url = 'http://10.127.226.88:8000/api/user/password/code/check';
      final response = await _dio.post(
        url,
        data: json.encode({'code': otpCode, 'email': widget.email}),
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:  Text('Verification successful'.tr()),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              duration: const Duration(seconds: 2),
            ),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ResetPassword()),
          );
        } else {
          setState(() {
            errorMessage = responseData['message'];
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.green,  // تحديد اللون الأحمر للفشل
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              duration: const Duration(seconds: 2),
            ),

          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ResetPassword()),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Failed to verify OTP, try again later'.tr())),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Verification code has expired or is invalid'.tr()),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // دالة لإرسال الرمز مرة أخرى
  Future<void> _resendOTP() async {
    try {
      final url = 'http://10.127.226.88:8000/api/user/password/resend';  // رابط الـ API لإعادة إرسال الرمز
      final response = await _dio.post(
        url,
        data: json.encode({'email': widget.email}),
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        // عرض الرسالة من الخادم عند النجاح
        setState(() {
          _message = responseData['message'];
          _messageColor = Colors.green;  // تحديد اللون الأخضر
        });
      } else {
        setState(() {
          _message = 'Failed to resend OTP, Please try again later.'.tr();
          _messageColor = Colors.red;
        });
      }
    } catch (e) {
      setState(() {
        _message = 'An error occurred, Please try again later.'.tr();
        _messageColor = Colors.red;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            bottom: MediaQuery.of(context).padding.bottom,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 50,),
              Image(
                width: MediaQuery.of(context).size.width,
                height: 250,
                fit: BoxFit.contain,
                image: const AssetImage("assets/otp2.png"),
              ),
              SizedBox(height: 30,),
              Text(
                "Enter OTP".tr(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text(
                "A 4 Digit code has been sent to".tr(),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.grey),
              ),
              Text(
                " ${widget.email}",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 60),
              SizedBox(
                height: 96,
                child: Form(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildOTPField(_controller1),
                      _buildOTPField(_controller2),
                      _buildOTPField(_controller3),
                      _buildOTPField(_controller4),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "Don't receive code ? ".tr(),
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: Colors.grey),
                    ),
                    TextSpan(
                      text: "Send again!".tr(),
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: Color(0xff7B68EE)),
                      recognizer: TapGestureRecognizer()
                        ..onTap = _resendOTP,  // تنفيذ الدالة عند الضغط على Send again
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _message,  // عرض الرسالة الناتجة
                style: TextStyle(color: _messageColor, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: MediaQuery.of(context).size.width,
                height: 64,
                child: ElevatedButton(
                  onPressed: _verifyOTP,
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(Color(0xff7B68EE)),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  child:  Text("Submit".tr(),style: TextStyle(color:Colors.white),),
                ),
              ),
              const SizedBox(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOTPField(TextEditingController controller) {
    return Container(
      height: 86,
      width: 72,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.grey,
      ),
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: Theme.of(context).textTheme.headlineMedium,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.all(0),
          border: InputBorder.none,
        ),
        textAlign: TextAlign.center,
        inputFormatters: [
          LengthLimitingTextInputFormatter(1),
          FilteringTextInputFormatter.digitsOnly,
        ],
        onChanged: (value) {
          if (value.isNotEmpty) {
            FocusScope.of(context).nextFocus();
          }
        },
      ),
    );
  }
}






