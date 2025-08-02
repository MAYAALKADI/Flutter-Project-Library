import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bookDetailScreen.dart';

class RecentlyAddedScreen extends StatefulWidget {
  @override
  _RecentlyAddedScreenState createState() => _RecentlyAddedScreenState();
}

class _RecentlyAddedScreenState extends State<RecentlyAddedScreen> {
  TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> books = [];
  List<Map<String, dynamic>> filteredBooks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBooks();
  }

  // ✅ جلب التوكن من SharedPreferences
  Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> fetchBooks() async {
    try {
      String? token = await getToken();
      if (token == null) {
        print("No token found");
        return;
      }

      final response = await Dio().get(
        "http://10.127.226.88:8000/api/books/latest?show_all=true",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Accept": "application/json",
          },
        ),
      );

      if (response.data['status'] == 1) {
        List<Map<String, dynamic>> fetchedBooks =
        List<Map<String, dynamic>>.from(response.data['data']);

        setState(() {
          books = fetchedBooks;
          filteredBooks = fetchedBooks;
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching books: $e");
      setState(() => isLoading = false);
    }
  }

  void _filterBooks(String query) async {
    if (query.isEmpty) {
      setState(() {
        filteredBooks = books;
      });
      return;
    }

    try {
      String? token = await getToken();
      if (token == null) {
        print("No token found");
        return;
      }

      final response = await Dio().post(
        "http://10.127.226.88:8000/api/books/search?query=$query",
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Accept": "application/json",
          },
        ),
      );

      if (response.data['status'] == 1) {
        List<Map<String, dynamic>> searchResults =
        List<Map<String, dynamic>>.from(response.data['data']);

        setState(() {
          filteredBooks = searchResults;
        });
      } else {
        setState(() {
          filteredBooks = [];
        });
      }
    } catch (e) {
      print("Error during search: $e");
      setState(() {
        filteredBooks = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Recently Added".tr(),
          style: GoogleFonts.dancingScript(
            fontSize: 25,
            color: Colors.black,
          ),
        ),
        backgroundColor: const Color(0xffa15abd),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _filterBooks,
                decoration: InputDecoration(
                  hintText: 'Search by book title or author or publishing house'.tr(),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.grey),
                ),
              ),
            ),
          ),
          SizedBox(height: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13.0),
              child: filteredBooks.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 80, color: Colors.grey),
                    SizedBox(height: 10),
                    Text(
                      'No Books Found'.tr(),
                      style: TextStyle(fontSize: 20, color: Colors.grey),
                    ),
                  ],
                ),
              )
                  : GridView.builder(
                itemCount: filteredBooks.length,
                gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.7,
                ),
                itemBuilder: (context, index) {
                  final book = filteredBooks[index];
                  final bookId = book['id'];

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              BookDetailScreen(bookId: bookId),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 150,
                          height: 200,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow:const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: book['cover_url'] ?? '',
                              fit: BoxFit.cover,
                              width: double.infinity,
                              placeholder: (context, url) =>
                                  Center(child: CircularProgressIndicator()),
                              errorWidget: (context, url, error) =>
                                  Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                        SizedBox(height: 13),
                        Text(
                          book['title'] ?? 'No Title'.tr(),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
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




