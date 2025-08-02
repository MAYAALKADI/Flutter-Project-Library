import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/category_model.dart';

class ApiServiceRecentlyAddBook {
  final Dio _dio = Dio();
  final String baseUrl = 'http://10.127.226.88:8000/api';

  // دالة جلب التوكن من SharedPreferences
  Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<List<RecentlyAddBook>> getLatestBooks() async {
    final token = await _getToken(); // جلب التوكن ديناميكياً
    print("Token used: $token");

    final response = await _dio.get(
      '$baseUrl/books/latest',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode == 200 && response.data['status'] == 1) {
      List data = response.data['data'];
      return data.map((json) => RecentlyAddBook.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch latest books');
    }
  }
}
