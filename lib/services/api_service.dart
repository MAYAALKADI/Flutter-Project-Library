import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/category_model.dart';


class ApiService {
  final Dio _dio = Dio();
  final String baseUrl = 'http://10.127.226.88:8000/api';

  Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<List<Category>> getCategories() async {
    try {
      final token = await _getToken();
      final response = await _dio.get(
        '$baseUrl/categories/all-categories',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.statusCode == 200 && response.data['status'] == 1) {
        List data = response.data['data'];
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  Future<List<Author>> getAuthors() async {
    try {
      final token = await _getToken();
      final response = await _dio.get(
        '$baseUrl/authors/all-athors',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.statusCode == 200 && response.data['status'] == 1) {
        List data = response.data['data'];
        return data.map((json) => Author.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching authors: $e');
      return [];
    }
  }
}
