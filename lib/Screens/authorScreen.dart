import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'book_auther_screen.dart';

class Authors {
  final int id;
  final String name;

  Authors({
    required this.id,
    required this.name,
  });

  factory Authors.fromJson(Map<String, dynamic> json) {
    return Authors(
      id: json['id'],
      name: json['name'],
    );
  }
}

class AutherScreen extends StatefulWidget {
  @override
  _AutherScreenState createState() => _AutherScreenState();
}

class _AutherScreenState extends State<AutherScreen> {
  TextEditingController _searchController = TextEditingController();

  List<Authors> authors = [];
  List<Authors> filteredAuthors = [];

  bool _isSearching = false;
  bool _searchHasResult = true;

  @override
  void initState() {
    super.initState();
    fetchAuthors();
  }

  Future<void> fetchAuthors() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      Dio dio = Dio();
      if (token != null) {
        dio.options.headers['Authorization'] = 'Bearer $token';
      }

      var response = await dio.get(
        "http://10.127.226.88:8000/api/authors/all-athors?show_all=true",
      );

      if (response.statusCode == 200 && response.data['status'] == 1) {
        List data = response.data['data'];
        List<Authors> fetched = data.map((e) => Authors.fromJson(e)).toList();

        setState(() {
          authors = fetched;
          filteredAuthors = fetched;
          _searchHasResult = true;
        });
      } else {
        print("Unexpected response format: ${response.data}");
      }
    } catch (e) {
      print("Error fetching authors: $e");
    }
  }

  void _filterAuthors(String query) {
    if (query.trim().isEmpty) {
      // إعادة تعيين القائمة الأصلية عند حذف البحث
      setState(() {
        filteredAuthors = List.from(authors);  // نرجع المؤلفين الأصليين
        _isSearching = false;
        _searchHasResult = true;
      });
    } else {
      // البحث من الـ API
      searchAuthorsFromApi(query.trim());
    }
  }


  Future<void> searchAuthorsFromApi(String name) async {
    setState(() {
      _isSearching = true;
      _searchHasResult = true;
    });

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      Dio dio = Dio();
      if (token != null) {
        dio.options.headers['Authorization'] = 'Bearer $token';
      }

      var response = await dio.get(
        "http://10.127.226.88:8000/api/authors/search",
        queryParameters: {'name': name},
      );

      if (response.statusCode == 200) {
        if (response.data['status'] == 1 && response.data['data'] != null) {
          var authorJson = response.data['data'];
          Authors foundAuthor = Authors.fromJson(authorJson);

          setState(() {
            filteredAuthors = [foundAuthor];
            _searchHasResult = true;
          });
        } else {
          // لم يعثر على مؤلف
          setState(() {
            filteredAuthors = [];
            _searchHasResult = false;
          });
        }
      } else {
        setState(() {
          filteredAuthors = [];
          _searchHasResult = false;
        });
      }
    } on DioError catch (e) {
      if (e.response?.statusCode == 404) {
        setState(() {
          filteredAuthors = [];
          _searchHasResult = false;
        });
      } else {
        print("Search error: ${e.message}");
        setState(() {
          filteredAuthors = [];
          _searchHasResult = false;
        });
      }
    } catch (e) {
      print("Unexpected error: $e");
      setState(() {
        filteredAuthors = [];
        _searchHasResult = false;
      });
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  void _navigateToAuthorDetail(String authorName, int authorId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookAutherScreen(
          authorId: authorId,
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    final bool showNotFound = _searchController.text.trim().isNotEmpty &&
        !_searchHasResult &&
        !_isSearching;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Author Screen".tr(),
          style: GoogleFonts.dancingScript(
            fontSize: 25,
            color: Colors.black,
          ),
        ),
        backgroundColor: const Color(0xffa15abd),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _filterAuthors,
                decoration: InputDecoration(
                  hintText: 'Search by author name'.tr(),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.grey),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: showNotFound
                  ?  Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off, // يمكنك تغيير الأيقونة لأي أيقونة مناسبة
                      color: Colors.grey,
                      size: 35,
                    ),
                    SizedBox(width: 8), // مسافة بين الأيقونة والنص
                    Text(
                      "Not Found".tr(),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              )
                  : GridView.builder(
                itemCount: filteredAuthors.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.4,
                ),
                itemBuilder: (context, index) {
                  final authorName = filteredAuthors[index].name;

                  return InkWell(
                    onTap: () => _navigateToAuthorDetail(filteredAuthors[index].name, filteredAuthors[index].id),

                    // onTap: () => _navigateToAuthorDetail(authorName),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                        border: Border.all(
                            color: const Color(0xffa15abd), width: 1),
                      ),
                      child: Center(
                        child: Text(
                          authorName,
                          style: const TextStyle(
                            color: Color(0xffa15abd),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}


