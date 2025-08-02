import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bookDetailScreen.dart';

class Book {
  final int id;
  final String title;
  final String coverUrl;

  Book({
    required this.id,
    required this.title,
    required this.coverUrl,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      coverUrl: json['cover_url'],
    );
  }
}

class Favouritescreen extends StatefulWidget {
  const Favouritescreen({Key? key}) : super(key: key);

  @override
  State<Favouritescreen> createState() => _FavouritescreenState();
}

class _FavouritescreenState extends State<Favouritescreen> {
  late Future<List<Book>> _favoritesFuture;
  String? _token;

  @override
  void initState() {
    super.initState();
    _initializeTokenAndFetchFavorites();
  }

  Future<void> _initializeTokenAndFetchFavorites() async {
    _token = await getToken();

    if (_token != null) {
      setState(() {
        _favoritesFuture = getFavorites(_token!);
      });
    } else {
      print("Token غير موجود في SharedPreferences");
    }
  }

  Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<List<Book>> getFavorites(String token) async {
    final Dio dio = Dio();
    final String url = 'http://10.127.226.88:8000/api/favorites/all_favorites';

    try {
      final response = await dio.get(
        url,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['status'] == 1) {
        List<Book> books = (response.data['data'] as List)
            .map((json) => Book.fromJson(json))
            .toList();
        return books;
      } else {
        throw Exception("فشل في جلب الكتب المفضلة");
      }
    } catch (e) {
      print('خطأ في جلب المفضلة: $e');
      rethrow;
    }
  }

  Future<void> deleteFavorite(int bookId) async {
    if (_token == null) return;

    final Dio dio = Dio();
    final String url = 'http://10.127.226.88:8000/api/favorites/remove';

    try {
      final response = await dio.delete(
        url,
        data: {
          'book_id': bookId,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $_token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['status'] == 1) {
        setState(() {
          _favoritesFuture = getFavorites(_token!);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.data['message'] ?? 'تم الحذف بنجاح')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فشل في حذف الكتاب')),
        );
      }
    } catch (e) {
      print('خطأ في حذف الكتاب: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حدث خطأ أثناء حذف الكتاب')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    if (_token == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title:  Text(
          'Favourite'.tr(),
          style: GoogleFonts.dancingScript(
            fontSize: 25,
            color: Colors.black,
          ),
        ),
        backgroundColor: const Color(0xffa15abd),
      ),
      body: FutureBuilder<List<Book>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('An error occurred while loading the favorites.'.tr()));
          } else if (snapshot.hasData && snapshot.data!.isEmpty) {
            return Center(
              child: SizedBox(
                width: 200,
                height: 200,
                child: Image.asset('assets/emptyFavourite.png', fit: BoxFit.contain),
              ),
            );
          } else {
            final favourites = snapshot.data!;
            return ListView.builder(
              itemCount: favourites.length,
              itemBuilder: (context, index) {
                final book = favourites[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>  BookDetailScreen(bookId: book.id),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: book.coverUrl,
                            width: 80,
                            height: 120,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            errorWidget: (context, url, error) => const Icon(Icons.broken_image),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Color(0xffa15abd)),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text('Confirm deletion'.tr()),
                                content:  Text('Are you sure you want to delete this book from your favorites?'.tr()),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child:  Text('Cancel'.tr()),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(ctx).pop();
                                      deleteFavorite(book.id);
                                    },
                                    child:  Text('Delete'.tr()),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}




