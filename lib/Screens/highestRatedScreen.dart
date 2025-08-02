import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bookDetailScreen.dart';

class HighestRatedBooks {
  final int id;
  final String title;
  final String coverUrl;
  final double? averageRating;

  HighestRatedBooks({
    required this.id,
    required this.title,
    required this.coverUrl,
    this.averageRating,
  });

  factory HighestRatedBooks.fromJson(Map<String, dynamic> json) {
    return HighestRatedBooks(
      id: json['id'],
      title: json['title'],
      coverUrl: json['cover_url'],
      averageRating: json.containsKey('average_rating') ? (json['average_rating'] ?? 0).toDouble() : null,
    );
  }
}


class HighestRatedScreen extends StatefulWidget {
  @override
  _HighestRatedScreenState createState() => _HighestRatedScreenState();
}

class _HighestRatedScreenState extends State<HighestRatedScreen> {
  TextEditingController _searchController = TextEditingController();
  List<HighestRatedBooks> allBooks = [];
  List<HighestRatedBooks> filteredBooks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTopRatedBooks();
  }
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  void _filterBooks(String query) async {
    if (query.isEmpty) {
      setState(() {
        filteredBooks = allBooks;
      });
      return;
    }

    try {
      final token = await getToken();
      if (token == null) {
        print('Token is null');
        return;
      }

      final dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $token';

      final response = await dio.post(
        'http://10.127.226.88:8000/api/books/search-top-rated',
        data: {
          'query': query,
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.data}');

      if (response.statusCode == 200 && response.data['status'] == 1) {
        final List data = response.data['data'];

        if (data.isEmpty) {
          print('No results found for: $query');
          setState(() {
            filteredBooks = [];
          });
          return;
        }

        setState(() {
          filteredBooks = data.map((book) => HighestRatedBooks.fromJson(book)).toList();
        });
      } else {
        print('Search failed: ${response.data['message']}');
        setState(() {
          filteredBooks = [];
        });
      }
    } catch (e) {
      print('Error during search: $e');
      setState(() {
        filteredBooks = [];
      });
    }
  }

  Future<void> fetchTopRatedBooks() async {
    try {
      final token = await getToken();
      if (token == null) {
        print('Token is null');
        setState(() => isLoading = false);
        return;
      }
      final dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $token';

      final response = await dio.get(
        'http://10.127.226.88:8000/api/books/top-rated?show_all=true',
      );

      if (response.statusCode == 200 && response.data['status'] == 1) {
        final List data = response.data['data'];
        allBooks = data.map((book) => HighestRatedBooks.fromJson(book)).toList();
        filteredBooks = allBooks;
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching books: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text(
          "Highest Rated".tr(),
          style: GoogleFonts.dancingScript(
            fontSize: 25,
            color: Colors.black,
          ),
        ),
        backgroundColor: const Color(0xffa15abd),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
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
                onChanged: _filterBooks,
                decoration: InputDecoration(
                  hintText: 'Search by book title or author or publishing house'.tr(),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.grey),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filteredBooks.isEmpty
                ?  Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 60, color: Colors.grey),
                  SizedBox(height: 10),
                  Text(
                    "No Books Found".tr(),
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
                : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13.0),
              child: GridView.builder(
                  itemCount: filteredBooks.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.65,
                  ),
                  itemBuilder: (context, index) {
                    final book = filteredBooks[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookDetailScreen(bookId: book.id), // تحتاج إنشاء الشاشة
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
                              boxShadow: const [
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
                                imageUrl: book.coverUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                placeholder: (context, url) =>
                                const Center(child: CircularProgressIndicator()),
                                errorWidget: (context, url, error) => const Icon(Icons.error),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  book.title,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 5),
                                if (book.averageRating != null)
                                  RatingBarIndicator(
                                    rating: book.averageRating!,
                                    itemBuilder: (context, _) => const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                    ),
                                    itemCount: 5,
                                    itemSize: 20.0,
                                    direction: Axis.horizontal,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }
              ),
            ),
          ),
        ],
      ),
    );
  }
}
