import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Widgets/otp_input.dart';
import '../Widgets/submit_button.dart';
import 'home.dart';

class OTPScreen extends StatefulWidget {
  final String phoneNumber;
  const OTPScreen({super.key, required this.phoneNumber});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  String otpCode = '';
  String errorMessage = '';

  // إنشاء كائن Dio
  Dio dio = Dio();
  // دالة لإرسال الكود إلى الـ API والتحقق منه
  Future<void> verifyOTP() async {
    if (otpCode.isEmpty || otpCode.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Please enter the OTP code'.tr())),
      );
      return;
    }

    try {
      final url = 'http://10.127.226.88:8000/api/verify';  // رابط الـ API الفعلي هنا
      final response = await dio.post(
        url,
        data: json.encode({'code': otpCode}),  // إرسال الكود كـ JSON
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      // إذا كانت الاستجابة ناجحة
      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success'] == true) {
          // عرض رسالة النجاح باللون الأخضر
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Verification successful'.tr()),
              backgroundColor: Colors.green,  // تحديد اللون الأخضر
              behavior: SnackBarBehavior.floating, // تغيير سلوك الرسالة
              shape: RoundedRectangleBorder( // إضافة شكل مميز للرسالة
                borderRadius: BorderRadius.circular(10),
              ),
              duration: const Duration(seconds: 2), // عرض الرسالة لمدة 2 ثانية
            ),
          );
          print('Verification successful');

          // الانتقال إلى صفحة الترحيب عند النجاح
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) =>  Home()),
          );
        } else {
          setState(() {
            errorMessage = responseData['message'];  // تخزين رسالة الخطأ
          });
          print('Verification failed: ${responseData['message']}');
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to verify OTP, try again later'.tr())),
        );
        print('Failed to verify OTP');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Verification code has expired or is invalid'.tr()),
          backgroundColor: Colors.red,  // تغيير اللون إلى الأحمر بدلاً من الأخضر
          behavior: SnackBarBehavior.floating, // تغيير سلوك الرسالة
          shape: RoundedRectangleBorder( // إضافة شكل مميز للرسالة
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 2), // عرض الرسالة لمدة 2 ثانية
        ),
      );
      print('Error: Verification code has expired or is invalid');
    }
  }
  //التوكن كمتغير////////////////////////////////////////
  Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
  /////////////////////////////////////////////
  // دالة لإعادة إرسال OTP
  Future<void> resendOTP() async {
    try {
      final url = 'http://10.127.226.88:8000/api/resend-otp'; // رابط API لإعادة إرسال OTP

      //النوكن كمتغير////////////////////////////////////////////
      String? token = await getToken();
      if (token != null) {
        print('User Token: $token');
      }
      //////////////////////////////////////////////////////
      final response = await dio.post(
        url,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',  // إضافة الـ Bearer token في الـ header
            'Accept': 'application/json',
            'Content-Type': 'application/json'
          },
          validateStatus: (status) {
            // إذا كانت الحالة أكبر من أو تساوي 500، يتم رمي الاستثناء
            return status! < 500;  // السماح بالحالات التي تكون أقل من 500
          },
        ),
      );

      // التحقق من الاستجابة
      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['message'] == 'Verification code sent successfully.'.tr()) {
          // عرض رسالة نجاح مع تأثير الأنيميشن
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:  Text('Verification code has been resent successfully!'.tr()),
              backgroundColor: Colors.blue,  // اللون الأزرق للرسالة
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              duration: const Duration(seconds: 3), // عرض الرسالة لمدة 3 ثوانٍ
            ),
          );
          print('OTP resend successful');
        } else {
          print('Failed to resend OTP');
        }
      } else {
        // في حال تم الحصول على خطأ 404 أو غيره
        print('Failed to resend OTP with status: ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to resend OTP. Status code: ${response.statusCode}'),
            backgroundColor: Colors.red,  // لون الرسالة الحمراء
          ),
        );
      }
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
          content: Text('An error occurred while sending OTP. Please try again later.'.tr()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: Image.asset("assets/otp.png"),
            ),
            Text(
              "OTP Verification".tr(),
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 10),
            Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                children: [
                   TextSpan(
                    text: "Enter the OTP sent to ".tr(),
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                  TextSpan(
                    text: widget.phoneNumber,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OtpInput(
              onChanged: (code) {
                setState(() {
                  otpCode += code;  // إضافة الكود المدخل إلى المتغير
                });
              },
            ),
            const SizedBox(height: 10),
            // عرض رسالة الخطأ باللون الأحمر إذا كانت موجودة
            if (errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  errorMessage,
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                 Text(
                  "Don't receive the OTP?".tr(),
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 5),
                TextButton(
                  onPressed: resendOTP, // استدعاء دالة إعادة إرسال OTP
                  style: ElevatedButton.styleFrom(
                    foregroundColor: const Color(0xff7B68EE),
                  ),
                  child:  Text(
                    "Resend OTP".tr(),
                    style: TextStyle(
                      color: Color(0xff7B68EE),
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding:  EdgeInsets.symmetric(
                vertical: 10,
                horizontal: 20,
              ),
              child: SubmitButton(
                text: "VERIFY & PROCEED".tr(),
                onpress: verifyOTP,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

