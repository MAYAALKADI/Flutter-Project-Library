import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/category_model.dart';

class ApiServiceHighestRated {
  Future<List<HighestRatedBook>> getHighestRatedBooks() async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    final response = await Dio().get(
      'http://10.127.226.88:8000/api/books/top-rated',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode == 200 && response.data['status'] == 1) {
      List data = response.data['data'];
      return data.map((json) => HighestRatedBook.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load highest rated books');
    }
  }
}
