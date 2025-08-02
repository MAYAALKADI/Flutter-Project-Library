import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'PdfViewerScreen.dart';

class Books {
  final int id;
  final String title;
  final String coverUrl;

  Books({required this.id, required this.title, required this.coverUrl});

  factory Books.fromJson(Map<String, dynamic> json) {
    return Books(
      id: json['id'],
      title: json['title'],
      coverUrl: json['cover_url'],
    );
  }
}

class MylibraryScreen extends StatefulWidget {
  @override
  State<MylibraryScreen> createState() => _MylibraryScreenState();
}

class _MylibraryScreenState extends State<MylibraryScreen> {
  List<Books> library = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLibrary();
  }
  Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> fetchLibrary() async {
    print('بدء جلب الكتب...');
    try {
      final token = await getToken();
      print('Token المستخدم: $token');
      if (token == null) {
        print('Token غير موجود');
        setState(() => isLoading = false);
        return;
      }

      final dio = Dio();
      final response = await dio.get(
        'http://10.127.226.88:8000/api/library/all',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      if (response.statusCode == 200 && response.data['status'] == 1) {
        List data = response.data['data'];
        setState(() {
          library = data.map((item) => Books.fromJson(item)).toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        print('فشل في تحميل البيانات: ${response.data['message']}');
      }
    } catch (e) {
      setState(() => isLoading = false);
      print('حدث خطأ أثناء الجلب: $e');
    }
  }
  Future<bool> removeBookFromLibrary(int bookId) async {
    try {
      final token = await getToken();
      if (token == null) {
        print('التوكن غير موجود');
        return false;
      }

      final dio = Dio();

      final response = await dio.delete(
        'http://10.127.226.88:8000/api/library/remove',
        data: {'book_id': bookId},
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      print('Response status: ${response.statusCode}');
      print('Response data: ${response.data}');

      if (response.statusCode == 200 && response.data['status'] == 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.data['message'])),
        );
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.data['message'] ?? 'Deletion Failed'.tr())),
        );
        return false;
      }
    } catch (e) {
      print('حدث خطأ أثناء الحذف: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred while deleting.'.tr())),
      );
      return false;
    }
  }
  Future<void> openPdf(int bookId, String title) async {
    try {
      String? token = await getToken();

      if (token == null) {
        print('Token غير موجود');
        return;
      }

      final dio = Dio();
      final response = await dio.get(
        'http://10.127.226.88:8000/api/library/pdf',
        queryParameters: {'book_id': bookId},
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['status'] == 1) {
        final pdfUrl = response.data['data']['pdf_url'];

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PdfViewerScreen(url: pdfUrl, title: title),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.data['message'] ?? 'Failed to fetch PDF link'.tr())),
        );
      }
    } catch (e) {
      print('خطأ أثناء جلب PDF: $e');
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('An error occurred while fetching the PDF link.'.tr())),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Library'.tr(),
          style: GoogleFonts.dancingScript(
            fontSize: 25,
            color: Colors.black,
          ),
        ),
        backgroundColor: const Color(0xffa15abd),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : library.isEmpty
          ? Center(
        child: SizedBox(
          width: 200,
          height: 200,
          child: Image.asset('assets/emptyBox.png', fit: BoxFit.contain),
        ),
      )
          : ListView.builder(
        itemCount: library.length,
        itemBuilder: (context, index) {
          final book = library[index];
          return InkWell(
            onTap: () => openPdf(book.id, book.title),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12),
              child: Row(
                children: [
                  // صورة الغلاف
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: book.coverUrl,
                      width: 80,
                      height: 120,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      errorWidget: (context, url, error) => const Icon(
                        Icons.broken_image,
                        size: 80,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // العنوان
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

                  // زر الحذف
                  IconButton(
                    icon: const Icon(Icons.delete, color: Color(0xffa15abd), size: 30),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title:  Text('Confirm deletion'.tr()),
                          content: Text('Are you sure you want to delete this book from your library?'.tr()),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child:  Text('Cancel'.tr())),
                            TextButton(onPressed: () => Navigator.pop(context, true), child:  Text('Delete'.tr())),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        bool success = await removeBookFromLibrary(book.id);
                        if (success) {
                          setState(() {
                            library.removeAt(index);
                          });
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}









// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:dio/dio.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
//
// class Books {
//   final int id;
//   final String title;
//   final String coverUrl;
//
//   Books({required this.id, required this.title, required this.coverUrl});
//
//   factory Books.fromJson(Map<String, dynamic> json) {
//     return Books(
//       id: json['id'],
//       title: json['title'],
//       coverUrl: json['cover_url'],
//     );
//   }
// }
//
// class MylibraryScreen extends StatefulWidget {
//   @override
//   State<MylibraryScreen> createState() => _MylibraryScreenState();
// }
//
// class _MylibraryScreenState extends State<MylibraryScreen> {
//   List<Books> library = [];
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchLibrary();
//   }
//   Future<String?> getToken() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     return prefs.getString('token');
//   }
//
//   Future<void> fetchLibrary() async {
//     print('بدء جلب الكتب...');
//     try {
//       final token = await getToken();
//       print('Token المستخدم: $token');
//       if (token == null) {
//         print('Token غير موجود');
//         setState(() => isLoading = false);
//         return;
//       }
//
//       final dio = Dio();
//       final response = await dio.get(
//         'http://192.168.164.88:8000/api/library/all',
//         options: Options(
//           headers: {
//             'Accept': 'application/json',
//             'Authorization': 'Bearer $token',
//           },
//         ),
//       );
//
//       print('Response status: ${response.statusCode}');
//       print('Response data: ${response.data}');
//
//       if (response.statusCode == 200 && response.data['status'] == 1) {
//         List data = response.data['data'];
//         setState(() {
//           library = data.map((item) => Books.fromJson(item)).toList();
//           isLoading = false;
//         });
//       } else {
//         setState(() => isLoading = false);
//         print('فشل في تحميل البيانات: ${response.data['message']}');
//       }
//     } catch (e) {
//       setState(() => isLoading = false);
//       print('حدث خطأ أثناء الجلب: $e');
//     }
//   }
//   Future<bool> removeBookFromLibrary(int bookId) async {
//     try {
//       final token = await getToken();
//       if (token == null) {
//         print('التوكن غير موجود');
//         return false;
//       }
//
//       final dio = Dio();
//
//       final response = await dio.delete(
//         'http://192.168.164.88:8000/api/library/remove',
//         data: {'book_id': bookId},
//         options: Options(
//           headers: {
//             'Accept': 'application/json',
//             'Authorization': 'Bearer $token',
//           },
//         ),
//       );
//
//       print('Response status: ${response.statusCode}');
//       print('Response data: ${response.data}');
//
//       if (response.statusCode == 200 && response.data['status'] == 1) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(response.data['message'])),
//         );
//         return true;
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(response.data['message'] ?? 'فشل الحذف')),
//         );
//         return false;
//       }
//     } catch (e) {
//       print('حدث خطأ أثناء الحذف: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('حدث خطأ أثناء الحذف')),
//       );
//       return false;
//     }
//   }
//   Future<void> openPdf(int bookId) async {
//     try {
//       // الحصول على التوكن وتعريفه كمتغير
//       String? token = await getToken();
//
//       if (token != null) {
//         print('User Token: $token');
//       } else {
//         print('Token غير موجود');
//         return;
//       }
//       final dio = Dio();
//       final response = await dio.get(
//         'http://192.168.164.88:8000/api/library/pdf',
//         queryParameters: {'book_id': bookId},
//         options: Options(
//           headers: {
//             'Accept': 'application/json',
//             'Authorization': 'Bearer $token',
//           },
//         ),
//       );
//       print('Response: ${response.data}');
//
//       if (response.statusCode == 200 && response.data['status'] == 1) {
//         final pdfUrl = response.data['data']['pdf_url'];
//         try {
//           await launchUrl(Uri.parse(pdfUrl), mode: LaunchMode.externalApplication);
//         } catch (e) {
//           print('فشل فتح الرابط: $e');
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('فشل في فتح رابط PDF')),
//           );
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(response.data['message'] ?? 'فشل في جلب رابط PDF')),
//         );
//       }
//     } catch (e) {
//       print('خطأ أثناء جلب PDF: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('حدث خطأ أثناء جلب رابط PDF')),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'My Library',
//           style: TextStyle(fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
//         ),
//         backgroundColor: const Color(0xffa15abd),
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : library.isEmpty
//           ? Center(
//         child: SizedBox(
//           width: 200,
//           height: 200,
//           child: Image.asset('assets/emptyBox.png', fit: BoxFit.contain),
//         ),
//       )
//           : ListView.builder(
//         itemCount: library.length,
//         itemBuilder: (context, index) {
//           final book = library[index];
//           return InkWell(
//             onTap: () => openPdf(book.id),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12),
//               child: Row(
//                 children: [
//                   // صورة الغلاف
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(8),
//                     child: CachedNetworkImage(
//                       imageUrl: book.coverUrl,
//                       width: 80,
//                       height: 120,
//                       fit: BoxFit.cover,
//                       placeholder: (context, url) => const Center(
//                         child: CircularProgressIndicator(strokeWidth: 2),
//                       ),
//                       errorWidget: (context, url, error) => const Icon(
//                         Icons.broken_image,
//                         size: 80,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//
//                   // العنوان
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           book.title,
//                           style: const TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ],
//                     ),
//                   ),
//
//                   // زر الحذف
//                   IconButton(
//                     icon: const Icon(Icons.delete, color: Color(0xffa15abd), size: 30),
//                     onPressed: () async {
//                       final confirm = await showDialog<bool>(
//                         context: context,
//                         builder: (context) => AlertDialog(
//                           title: const Text('Confirm deletion'),
//                           content: const Text('Are you sure you want to delete this book from your favorites?'),
//                           actions: [
//                             TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
//                             TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
//                           ],
//                         ),
//                       );
//
//                       if (confirm == true) {
//                         bool success = await removeBookFromLibrary(book.id);
//                         if (success) {
//                           setState(() {
//                             library.removeAt(index);
//                           });
//                         }
//                       }
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           );
//
//         },
//       ),
//     );
//   }
// }
