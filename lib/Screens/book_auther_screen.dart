import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bookDetailScreen.dart';

class BookAutherScreen extends StatefulWidget {
  final int authorId;

  const BookAutherScreen({required this.authorId, Key? key}) : super(key: key);

  @override
  _BookAutherScreenState createState() => _BookAutherScreenState();
}

class _BookAutherScreenState extends State<BookAutherScreen> {
  TextEditingController _searchController = TextEditingController();

  List<Map<String, String>> books = [];
  List<Map<String, String>> filteredBooks = [];

  String? token;
  String authorName = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTokenAndFetchData();
  }

  Future<void> loadTokenAndFetchData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedToken = prefs.getString('token');

    if (storedToken != null) {
      setState(() {
        token = storedToken;
      });
      await fetchAuthorName();
      await fetchBooks();
    } else {
      print('No token found!');
    }
  }

  Future<void> fetchAuthorName() async {
    if (token == null) return;

    final url = 'http://10.127.226.88:8000/api/authors/${widget.authorId}/books';

    try {
      final dio = Dio();
      final response = await dio.get(
        url,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 && response.data['status'] == 1) {
        setState(() {
          authorName = response.data['data']['author']['name'] ?? 'Author';
        });
      } else {
        print('Error fetching author name: ${response.data['message']}');
      }
    } catch (e) {
      print('API Error fetching author name: $e');
    }
  }

  Future<void> fetchBooks() async {
    if (token == null) return;

    setState(() {
      isLoading = true;
    });

    final url = 'http://10.127.226.88:8000/api/authors/${widget.authorId}/books';

    try {
      final dio = Dio();
      final response = await dio.get(
        url,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 && response.data['status'] == 1) {
        final List data = response.data['data']['books'];
        setState(() {
          books = data.map<Map<String, String>>((book) => {
            'id': book['id'].toString(), // ✅ تم الإضافة
            'title': book['title']?.toString() ?? '',
            'image': book['cover_url']?.toString() ?? '',
          }).toList();
          filteredBooks = books;
          isLoading = false;
        });
      } else {
        print('Error: ${response.data['message']}');
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print('API Error: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  void _filterBooks(String query) async {
    if (query.isEmpty) {
      setState(() {
        filteredBooks = books;
      });
      return;
    }

    setState(() {
      isLoading = true;
    });

    final url = 'http://10.127.226.88:8000/api/authors/${widget.authorId}/books/search?query=$query';

    try {
      final dio = Dio();
      final response = await dio.get(
        url,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 && response.data['status'] == 1) {
        final List data = response.data['data'];
        setState(() {
          filteredBooks = data.map<Map<String, String>>((book) => {
            'id': book['id'].toString(), // ✅ تم الإضافة
            'title': book['title']?.toString() ?? '',
            'image': book['cover_url']?.toString() ?? '',
          }).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          filteredBooks = [];
          isLoading = false;
        });
      }
    } on DioError catch (e) {
      if (e.response != null && e.response!.statusCode == 404) {
        setState(() {
          filteredBooks = [];
          isLoading = false;
        });
      } else {
        print('Search API Error: $e');
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          authorName.isEmpty ? 'Books' : authorName,
          style: GoogleFonts.dancingScript(
            fontSize: 25,
            color: Colors.black,
          ),
        ),
        backgroundColor: const Color(0xffa15abd),
      ),
      body: token == null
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
                decoration:  InputDecoration(
                  hintText: 'Search by book title or publishing house'.tr(),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.grey),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13.0),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredBooks.isEmpty
                  ?  Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 60, color: Colors.grey),
                    SizedBox(height: 10),
                    Text(
                      'No books found'.tr(),
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
                  : GridView.builder(
                itemCount: filteredBooks.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.7,
                ),
                itemBuilder: (context, index) {
                  final book = filteredBooks[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookDetailScreen(
                            bookId: int.parse(book['id']!), // ✅ استخدام id بشكل صحيح
                          ),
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
                              imageUrl: book['image']!.isNotEmpty
                                  ? book['image']!
                                  : 'https://via.placeholder.com/150x200?text=No+Image',
                              fit: BoxFit.cover,
                              width: double.infinity,
                              placeholder: (context, url) =>
                              const Center(child: CircularProgressIndicator()),
                              errorWidget: (context, url, error) =>
                              const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        Text(
                          book['title']!,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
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


