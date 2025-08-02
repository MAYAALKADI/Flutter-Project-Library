import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../Widgets/app_text_field.dart';
import 'otp2_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  String _message = '';
  bool _isLoading = false;
  final Dio _dio = Dio();

  Future<void> _sendRequest() async {
    setState(() {
      _isLoading = true;
    });

    final email = _emailController.text;

    // التحقق من البريد الإلكتروني
    if (email.isEmpty) {
      setState(() {
        _message = "Please enter an email address.";
        _isLoading = false;
      });
      return;
    }

    try {
      final response = await _dio.post(
        'http://10.127.226.88:8000/api/user/password/email',
        data: {'email': email},
        options: Options(
          headers: {
            'Accept': 'application/json',
          },
        ),
      );

      print('Response Data: ${response.data}');

      if (response.statusCode == 200) {
        if (response.data is Map) {
          final data = response.data as Map<String, dynamic>;

          // التحقق من رسالة النجاح
          if (data['message'] == 'code sent successfully') {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('code sent successfully'),
                backgroundColor: Colors.green,  // اللون الأزرق للرسالة
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                duration: const Duration(seconds: 3), // عرض الرسالة لمدة 3 ثوانٍ
              ),
            );
            print('code sent successfully');
            setState(() {
              _message = data['message']; // رسالة النجاح
              _isLoading = false; // إيقاف التحميل
            });

            // بعد النجاح، انتقل إلى شاشة OTP
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>  OTPScreen(email: email),
              ),
            );
          } else {
            // إذا كانت الرسالة "The selected email is invalid"
            if (data['message'] == "The selected email is invalid.") {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('The selected email is invalid'.tr()),
                  backgroundColor: Colors.red,  // اللون الأزرق للرسالة
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  duration: const Duration(seconds: 3), // عرض الرسالة لمدة 3 ثوانٍ
                ),
              );
              print('The selected email is invalid');
              setState(() {
                _message = data['message']; // الرسالة من الاستجابة
                _isLoading = false; // إيقاف التحميل
              });
            } else {
              setState(() {
                _message = "An unknown error occurred."; // رسالة خطأ عامة
                _isLoading = false; // إيقاف التحميل
              });
            }
          }
        } else {
          print("Unexpected response format");
          setState(() {
            _message = "Unexpected response format"; // رسالة في حال كان التنسيق غير متوقع
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _message = "Error: ${response.statusCode}"; // عرض كود الخطأ
          _isLoading = false;
        });
      }
    }  on DioError catch (e) {
      print("Error response data: ${e.response?.data}");
      setState(() {
        _isLoading = false;

        if (e.response != null) {
          final errorData = e.response?.data;

          if (errorData is Map<String, dynamic>) {
            if (errorData.containsKey('message')) {
              _message = errorData['message'];
            } else if (errorData.containsKey('errors')) {
              // في حال Laravel يرجع validation errors
              final errors = errorData['errors'];
              if (errors is Map && errors.containsKey('email')) {
                _message = errors['email'][0]; // أول رسالة من أخطاء الإيميل
              } else {
                _message = 'Something went wrong'.tr();
              }
            } else {
              _message = 'Something went wrong'.tr();
            }
          } else if (errorData is String) {
            _message = errorData;
          } else {
            _message = 'An unexpected error occurred.'.tr();
          }
        } else {
          _message = 'Failed to connect to the server.'.tr();
        }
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
      resizeToAvoidBottomInset: true, // لضبط واجهتك مع لوحة المفاتيح
      body: SingleChildScrollView(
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
                height: 450,
                fit: BoxFit.contain,
                image: const AssetImage("assets/forget_password_2.jpg"),
              ),
              Text(
                "Forgot".tr(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text(
                "Password".tr(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                "Don't worry! It happens. Please enter the email that associated with your Account.".tr(),
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 30),
              AppTextField(
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
                prefix: Icon(Icons.alternate_email_rounded),
                hint: "Email Address".tr(),
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: MediaQuery.of(context).size.width,
                height: 64,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _sendRequest, // تعطيل الزر أثناء التحميل
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(Color(0xff7B68EE)),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      :  Text("Submit".tr(),style: TextStyle(color: Colors.white),),
                ),
              ),
              const SizedBox(height: 20),
              if (_message.isNotEmpty)
                Text(
                  _message,
                  style: TextStyle(
                    color: _message == "code sent successfully".tr()
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
































