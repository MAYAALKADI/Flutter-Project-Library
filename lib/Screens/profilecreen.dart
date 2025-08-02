import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _imageFile;
  String? firstName;
  String? lastName;
  String? phone;
  String? email;
  String? location;
  String? profile_image;
  bool isLoading = true;

  final Color primaryColor = const Color(0xffa15abd);
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchProfileData();
  }
  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }
  Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
  Future<void> fetchProfileData() async {
    try {
      setState(() {
        isLoading = true;
      });

      final dio = Dio();
      final token = await getToken();

      if (token != null) {
        final response = await dio.get(
          'http://10.127.226.88:8000/api/profile',
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );

        if (response.statusCode == 200 && response.data['status'] == 1) {
          final data = response.data['data'];
          setState(() {
            firstName = data['first_name'];
            lastName = data['last_name'];
            phone = data['phone'];
            email = data['email'];
            location = data['location'];
            profile_image = data['profile_image'];

            _firstNameController.text = firstName ?? '';
            _lastNameController.text = lastName ?? '';
            _phoneController.text = phone ?? '';
            _emailController.text = email ?? '';
            _locationController.text = location ?? '';
          });
        } else {
          print('فشل في جلب البيانات: ${response.statusMessage}');
        }
      } else {
        print('لم يتم العثور على التوكن');
      }
    } catch (e) {
      print('حدث خطأ أثناء جلب البيانات: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }
  Future<void> updateProfile() async {
    final dio = Dio();
    final token = await getToken();

    if (token == null) {
      print('التوكن مفقود');
      return;
    }

    try {
      FormData formData = FormData.fromMap({
        'first_name': _firstNameController.text,
        'last_name': _lastNameController.text,
        'phone': _phoneController.text,
        'email': _emailController.text,
        'location': _locationController.text,
        if (_imageFile != null)
          'profile_image': await MultipartFile.fromFile(_imageFile!.path, filename: 'profile.jpg'),
      });

      final response = await dio.post(
        'http://10.127.226.88:8000/api/profile/update',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data',
          },
          validateStatus: (status) {
            return status != null && status < 500;
          },
        ),
      );

      print('Status code: ${response.statusCode}');
      print('Response data: ${response.data}');

      if (response.statusCode == 200 && response.data['status'] == 1) {
        final message = response.data['message'] ?? 'تم التحديث بنجاح';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        // يمكنك تحديث الصورة الجديدة من السيرفر إذا رد مع رابط جديد
        fetchProfileData();
      } else {
        print('فشل التحديث: ${response.data}');
      }
    } catch (e) {
      print('حدث خطأ أثناء تحديث البيانات: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title:  Text(
          "Profile".tr(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
          ),
        ),
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xfff3e5f5), Color(0xffe1bee7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 100),
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    _imageFile != null
                        ? CircleAvatar(
                      radius: 60,
                      backgroundImage: FileImage(_imageFile!),
                    )
                        : (profile_image != null
                        ? CircleAvatar(
                      radius: 60,
                      backgroundImage: NetworkImage(profile_image!),
                    )
                        : CircleAvatar(
                      radius: 60,
                      backgroundColor: primaryColor.withOpacity(0.7),
                      child: const Icon(Icons.person, size: 40, color: Colors.white),
                    )),
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        child: Icon(
                          Icons.camera_alt,
                          size: 30,
                          color: Color(0xffa15abd),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    _buildTextFieldCard(
                      label: 'First Name'.tr(),
                      icon: Icons.person,
                      inputType: TextInputType.name,
                      controller: _firstNameController,
                    ),
                    const SizedBox(height: 10),
                    _buildTextFieldCard(
                      label: 'Last Name'.tr(),
                      icon: Icons.person,
                      inputType: TextInputType.name,
                      controller: _lastNameController,
                    ),
                    const SizedBox(height: 10),
                    _buildTextFieldCard(
                      label: 'Number'.tr(),
                      icon: Icons.phone,
                      inputType: TextInputType.phone,
                      controller: _phoneController,
                    ),
                    const SizedBox(height: 10),
                    _buildTextFieldCard(
                      label: 'Email'.tr(),
                      icon: Icons.email,
                      inputType: TextInputType.emailAddress,
                      controller: _emailController,
                    ),
                    const SizedBox(height: 10),
                    _buildTextFieldCard(
                      label: 'Location'.tr(),
                      icon: Icons.location_on,
                      inputType: TextInputType.text,
                      controller: _locationController,
                    ),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: updateProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text("Save".tr(), style: TextStyle(fontSize: 16, color: Colors.white)),
                        ),
                        const SizedBox(width: 20),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _firstNameController.text = firstName ?? '';
                              _lastNameController.text = lastName ?? '';
                              _phoneController.text = phone ?? '';
                              _emailController.text = email ?? '';
                              _locationController.text = location ?? '';
                              _imageFile = null; // إرجاع الصورة الأصلية من السيرفر
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text("Cancel".tr(), style: TextStyle(fontSize: 16)),
                        ),

                      ],
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFieldCard({
    required String label,
    required IconData icon,
    required TextInputType inputType,
    required TextEditingController controller,
  }) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      shadowColor: primaryColor.withOpacity(0.5),
      child: TextField(
        keyboardType: inputType,
        controller: controller,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(16),
          labelText: label,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600),
          prefixIcon: Icon(icon, color: primaryColor),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
