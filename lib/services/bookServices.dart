import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/category_model.dart';


Future<String?> getToken() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString('token');
}

Future<Map<String, dynamic>> fetchBooksByCategory(int categoryId) async {
  try {
    final String? token = await getToken();

    if (token == null) {
      throw Exception('Authentication token not found.');
    }

    final response = await Dio().get(
      'http://10.127.226.88:8000/api/categories/category-books/$categoryId',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ),
    );

    if (response.statusCode == 200 && response.data['status'] == 1) {
      final data = response.data['data'];
      final categoryName = data['category']['name'];
      final booksJson = data['books'] as List;

      final books = booksJson.map((json) => Book.fromJson(json)).toList();

      return {
        'categoryName': categoryName,
        'books': books,
      };
    } else {
      throw Exception('Failed to load books');
    }
  } catch (e) {
    throw Exception('Error: $e');
  }
}



Future<List<Book>> searchBooksByTitle(int categoryId, String query) async {
  try {
    final String? token = await getToken();

    if (token == null) {
      throw Exception('Authentication token not found.');
    }

    final response = await Dio().get(
      'http://10.127.226.88:8000/api/categories/$categoryId/search',
      queryParameters: {'query': query},
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ),
    );

    if (response.data['status'] == 1) {
      List<dynamic> jsonList = response.data['data'];
      return jsonList.map((json) => Book.fromJson(json)).toList();
    } else {
      return [];
    }
  } catch (e) {
    print('Error during search: $e');
    return [];
  }
}


