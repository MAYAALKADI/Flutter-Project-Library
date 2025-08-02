import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'loginScreen.dart';
import 'otp_screen.dart';

class RegScreen extends StatefulWidget {
  const RegScreen({super.key});

  @override
  State<RegScreen> createState() => _RegScreenState();
}

class _RegScreenState extends State<RegScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false; // ✅ متغير تحميل
  File? _image;
  final ImagePicker _picker = ImagePicker();
  Map<String, String> _errors = {};

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _registerUser() async {
    setState(() {
      _errors.clear();
      _isLoading = true; // ✅ بدء التحميل
    });

    // التحقق من الحقول
    if (_firstNameController.text.isEmpty) {
      _errors['first_name'] = 'The first name is required'.tr();
    }
    if (_lastNameController.text.isEmpty) {
      _errors['last_name'] = 'The last name is required'.tr();
    }
    if (_phoneController.text.isEmpty) {
      _errors['phone'] = 'The phone is required'.tr();
    } else if (_phoneController.text.length != 10) {
      _errors['phone'] = 'The phone number must be 10 digits'.tr();
    }
    if (_emailController.text.isEmpty) {
      _errors['email'] = 'The email is required'.tr();
    }
    if (_passwordController.text.isEmpty) {
      _errors['password'] = 'The password is required'.tr();
    }
    if (_confirmPasswordController.text.isEmpty) {
      _errors['password_confirmation'] = 'The password confirmation is required'.tr();
    }
    if (_locationController.text.isEmpty) {
      _errors['location'] = 'The location is required'.tr();
    }

    if (_errors.isNotEmpty) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errors['password_confirmation'] = 'Password confirmation does not match'.tr();
        _isLoading = false;
      });
      return;
    }

    try {
      Dio dio = Dio();
      String apiUrl = 'http://10.127.226.88:8000/api/register';
      dio.options.headers = {'Accept': 'application/json'};

      FormData formData = FormData.fromMap({
        'first_name': _firstNameController.text,
        'last_name': _lastNameController.text,
        'phone': _phoneController.text,
        'email': _emailController.text,
        'location': _locationController.text,
        'password': _passwordController.text,
        'password_confirmation': _confirmPasswordController.text,
        'profile_image': _image != null ? await MultipartFile.fromFile(_image!.path) : null,
      });

      Response response = await dio.post(apiUrl, data: formData);
      if (response.statusCode == 200 && response.data['status'] == 1) {
        var user = response.data['data']['user'];
        String token = response.data['data']['token'];

        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);

        setState(() {
          _isLoading = false;
        });

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OTPScreen(phoneNumber: ''),
          ),
        );
      } else {
        if (response.data['errors'] != null) {
          final Map<String, dynamic> apiErrors = response.data['errors'];
          setState(() {
            _errors = apiErrors.map((key, value) => MapEntry(key, value[0]));
          });
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: ${response.data['message']}')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (e is DioException) {
        final responseData = e.response?.data;
        if (responseData != null && responseData['errors'] != null) {
          final Map<String, dynamic> apiErrors = responseData['errors'];
          setState(() {
            _errors = apiErrors.map((key, value) => MapEntry(key, value[0]));
          });
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: double.infinity,
            width: double.infinity,
            decoration: BoxDecoration(color: Color(0xff7B68EE)),
            child:  Padding(
              padding: EdgeInsets.only(top: 90.0, left: 45),
              child: Text(
                'Create Your Account'.tr(),
                style: TextStyle(fontSize: 30, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 200.0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
              height: double.infinity,
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: ListView(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundImage: _image != null ? FileImage(_image!) : null,
                              child: _image == null
                                  ? const Icon(Icons.person, size: 50, color: Colors.grey)
                                  : null,
                            ),
                            GestureDetector(
                              onTap: _pickImage,
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.white,
                                child: Icon(Icons.camera_alt, color: Theme.of(context).primaryColor, size: 20),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        buildField('First Name'.tr(), _firstNameController, 'first_name'.tr()),
                        buildField('Last Name'.tr(), _lastNameController, 'last_name'.tr()),
                        buildField('Phone'.tr(), _phoneController, 'phone'.tr(), keyboardType: TextInputType.phone),
                        buildField('Email'.tr(), _emailController, 'email'.tr(), keyboardType: TextInputType.emailAddress),
                        buildPasswordField('Password'.tr(), _passwordController, 'password'.tr(),
                            isVisible: _isPasswordVisible,
                            toggleVisibility: () {
                              setState(() => _isPasswordVisible = !_isPasswordVisible);
                            }),
                        buildPasswordField('Confirm Password'.tr(), _confirmPasswordController, 'password_confirmation'.tr(),
                            isVisible: _isConfirmPasswordVisible,
                            toggleVisibility: () {
                              setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible);
                            }),
                        buildField('Location'.tr(), _locationController, 'location'.tr()),

                        const SizedBox(height: 10),
                        const SizedBox(height: 70),
                        GestureDetector(
                          onTap: _isLoading ? null : _registerUser,
                          child: Container(
                            height: 55,
                            width: 300,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              color: _isLoading ? Color(0xff7B68EE) : Color(0xff7B68EE),
                            ),
                            child: Center(
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              )
                                  :  Text(
                                'Sign up'.tr(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 80),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text('Already have an account?'.tr(), style: TextStyle(color: Colors.grey[700])),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => LogInScreen()));
                                },
                                child:  Text('Sign In'.tr(), style: TextStyle(color: Color(0xff7B68EE))),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildField(String label, TextEditingController controller, String fieldKey,
      {TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            suffixIcon: const Icon(Icons.check, color: Colors.grey),
            label: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
          ),
        ),
        if (_errors[fieldKey] != null)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              _errors[fieldKey]!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget buildPasswordField(String label, TextEditingController controller, String fieldKey,
      {required bool isVisible, required VoidCallback toggleVisibility}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          obscureText: !isVisible,
          keyboardType: TextInputType.visiblePassword,
          decoration: InputDecoration(
            suffixIcon: IconButton(
              icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
              onPressed: toggleVisibility,
            ),
            label: Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
          ),
        ),
        if (_errors[fieldKey] != null)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              _errors[fieldKey]!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}




