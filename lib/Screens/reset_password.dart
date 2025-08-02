import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';  // استيراد Dio لإجراء الطلبات
import '../Widgets/app_text_field.dart';
import 'congratulation.dart';

class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key});

  @override
  _ResetPasswordState createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  // الحالة لتحديد الرؤية
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  // المتغيرات لتخزين القيم المدخلة
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // الكائن Dio لإجراء الطلبات
  final Dio _dio = Dio();

  // دالة لإعادة تعيين كلمة المرور
  Future<void> _resetPassword() async {
    final code = _codeController.text;
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Passwords do not match'.tr())),
      );
      return;
    }

    try {
      final url = 'http://10.127.226.88:8000/api/user/password/reset'; // رابط الـ API الفعلي هنا
      final response = await _dio.post(
        url,
        data: {
          'code': code,
          'password': password,
          'password_confirmation': confirmPassword,
        },
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        // عرض رسالة النجاح
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(responseData['message']),
            backgroundColor: Colors.green,  // تحديد اللون الأخضر للنجاح
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => CongratulationScreen()));

      } else {
        final responseData = response.data;
        // عرض رسالة الخطأ
        String errorMessage = responseData['message'];
        if (responseData['errors'] != null && responseData['errors']['code'] != null) {
          errorMessage = responseData['errors']['code'][0];
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,  // تحديد اللون الأحمر للفشل
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // في حال حدوث خطأ في الاتصال
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
          content: Text('An error occurred. Please try again later.'.tr()),
          backgroundColor: Colors.red,
        ),
      );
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
      resizeToAvoidBottomInset: true,  // تأكد من هذه الخاصية
      body: SingleChildScrollView(  // اجعل المحتوى قابلًا للتمرير
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            bottom: MediaQuery.of(context).padding.bottom,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image(
                width: MediaQuery.of(context).size.width,
                height: 400,
                fit: BoxFit.contain,
                image: const AssetImage("assets/reset_password.png"),
              ),
              Text(
                "Reset".tr(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text(
                "Password".tr(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 30),

              // حقل Code جديد
              AppTextField(
                controller: _codeController,
                prefix: const Icon(Icons.code),
                hint: "Enter the Code".tr(),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 24),

              // حقل New Password مع خاصية الرؤية
              AppTextField(
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                prefix: const Icon(Icons.lock_outline_rounded),
                hint: "New Password".tr(),
                suffix: IconButton(
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.remove_red_eye_outlined,
                    color: Colors.black,
                  ),
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 24),

              // حقل Confirm Password مع خاصية الرؤية
              AppTextField(
                controller: _confirmPasswordController,
                obscureText: !_isConfirmPasswordVisible,
                prefix: const Icon(Icons.lock_outline_rounded),
                hint: "Confirm new Password".tr(),
                suffix: IconButton(
                  icon: Icon(
                    _isConfirmPasswordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.remove_red_eye_outlined,
                    color: Colors.black,
                  ),
                  onPressed: () {
                    setState(() {
                      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                    });
                  },
                ),
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 40),

              SizedBox(
                width: MediaQuery.of(context).size.width,
                height: 64,
                child: ElevatedButton(
                  onPressed: _resetPassword,  // استدعاء الدالة عند الضغط
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(Color(0xff7B68EE)),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  child: Text("Submit".tr(),style: TextStyle(color: Colors.white),),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}



