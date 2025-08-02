import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'PdfViewerScreen.dart';
class YouMayAlsoLike {
  final int id;
  final String title;
  final String coverUrl;
  final double averageRating;
  YouMayAlsoLike({
    required this.id,
    required this.title,
    required this.coverUrl,
    required this.averageRating,
  });
  factory YouMayAlsoLike.fromJson(Map<String, dynamic> json) {
    return YouMayAlsoLike(
      id: json['id'],
      title: json['title'] ?? '',
      coverUrl: json['cover_url'] ?? '',
      averageRating: (json['average_rating'] != null) ? (json['average_rating'] as num).toDouble() : 0.0,
    );}}
class Books {
  final String title;final String author;final String category;final String coverUrl;double rating;final int reviewCount;final bool isAvailable;
  bool isFavorite;final String description;final String publisher;final String publishYear;final int pageCount;final String language;
  final String isbn;final String previewUrl;final List<Books> similarBooks;final String subject;final int id;double yourRating;
  Books(
      this.title, this.author, this.category, this.coverUrl, this.rating, this.reviewCount, this.isAvailable, this.isFavorite, this.description,
      this.publisher, this.publishYear, this.pageCount, this.language, this.isbn, this.previewUrl, this.similarBooks, this.subject, this.id, this.yourRating,
      );
  factory Books.fromJson(Map<String, dynamic> json) {
    String parsedSubject;
    if (json['subject'] == null) {
      parsedSubject = 'غير معروف';
    } else if (json['subject'] is String) {
      parsedSubject = json['subject'];
    } else if (json['subject'] is List) {
      parsedSubject = (json['subject'] as List).join(", ");
    } else {
      parsedSubject = json['subject'].toString();
    }
    return Books(
      json['title'] ?? '', json['author'] ?? '', json['category'] ?? 'غير معروف', json['cover_url'] ?? '', (json['average_rating'] ?? 0).toDouble(), 0, true,
      json['is_favorite'] ?? false, json['description'] ?? '', json['publisher'] ?? '', json['publish_year']?.toString() ?? '', json['pages_count'] ?? 0, json['language']?.toString().replaceAll("/languages/", "") ?? '', json['isbn'] ?? '', json['pdf_url'] ?? '', [], parsedSubject,
      json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0, (json['your_rating'] is num) ? (json['your_rating'] as num).toDouble() : double.tryParse(json['your_rating'].toString()) ?? 0.0,
    );}}
class BookDetailScreen extends StatefulWidget {
  final int bookId;
  const BookDetailScreen({super.key, required this.bookId});
  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}
class _BookDetailScreenState extends State<BookDetailScreen> {
  late Future<Books> bookFuture;
  @override
  void initState() {
    super.initState();
    bookFuture = fetchBookDetails(widget.bookId);
  }
  Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
  Future<Books> fetchBookDetails(int bookId) async {
    final dio = Dio();
    String? token = await getToken();
    final headers = <String, String>{};
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    final response = await dio.get(
      'http://10.127.226.88:8000/api/books/$bookId',
      options: Options(
        headers: headers,
      ),);
    if (response.statusCode == 200 && response.data['status'] == 1) {
      // افترض أن API ترسل is_favorite مع البيانات
      final data = response.data['data'];
      return Books.fromJson(data);
    } else {
      throw Exception('Failed to load data'.tr());
    }}
  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    return FutureBuilder<Books>(
      future: bookFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('خطأ: ${snapshot.error}')),
          );
        } else {
          final book = snapshot.data!;
          return BookDetailContent(book: book);
        }},);}}
class BookDetailContent extends StatefulWidget {
  final Books book;
  const BookDetailContent({super.key, required this.book});
  @override
  State<BookDetailContent> createState() => _BookDetailContentState();
}
class _BookDetailContentState extends State<BookDetailContent> {
  bool _isExpanded = false;
  bool hasRead = false;
  bool isInLibrary = false;
  List<YouMayAlsoLike> recommendedBooks = [];
  @override
  void initState() {
    super.initState();
    checkIfInLibrary(); // عند فتح الشاشة يتم التحقق إن كان مضاف مسبقًا
    fetchRecommendedBooks(widget.book.id);
  }
  Future<void> fetchRecommendedBooks(int bookId) async {
    final dio = Dio();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    final headers = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    try {
      final response = await dio.post(
        'http://10.127.226.88:8000/api/books/$bookId/similar',
        options: Options(headers: headers),
      );

      if (response.statusCode == 200 && response.data['status'] == 1) {
        final List<dynamic> data = response.data['data'];
        setState(() {
          recommendedBooks = data.map((item) => YouMayAlsoLike.fromJson(item)).toList();
        });
      } else {
        print('Failed to fetch similar books: ${response.data['message']}');
      }
    } catch (e) {
      print('Error fetching similar books: $e');
    }
  }

  Future<void> checkIfInLibrary() async {
    final prefs = await SharedPreferences.getInstance();
    final library = prefs.getStringList('myLibrary') ?? [];
    setState(() {
      isInLibrary = library.any((item) => item.contains('"id":${widget.book.id},'));
    });}
  Future<bool> addBookToLibraryOnServer(int bookId) async {
    final dio = Dio();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Please log in first.'.tr())),
      );
      return false;
    }
    try {
      final response = await dio.post(
        'http://10.127.226.88:8000/api/library/add',  // عدّل الرابط حسب الـ API الخاص بك
        data: {
          'book_id': bookId,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },),);
      if (response.statusCode == 200 && response.data['status'] == 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.data['message'] ?? 'Added to the library'.tr())),
        );
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.data['message'] ?? 'Failed to add book'.tr())),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Book is already in your library'.tr())),
      );
      return false;
    }}
  Future<void> rateBook(double rating) async {
    if (rating <= 0) {
      print("Rating must be greater than zero");
      return;
    }
    final dio = Dio();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Please log in to rate the book.'.tr())),
      );
      return;
    }
    try {
      final response = await dio.post(
        'http://10.127.226.88:8000/api/books/${widget.book.id}/rate',
        data: {
          'rating': rating,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },),);
      if (response.statusCode == 200 && response.data['status'] == 1) {
        final dynamic rawRating = response.data['data']['rating'];
        double parsedRating = 0.0;
        if (rawRating != null) {
          if (rawRating is num) {
            parsedRating = rawRating.toDouble();
          } else if (rawRating is String) {
            parsedRating = double.tryParse(rawRating) ?? 0.0;
          }}
        setState(() {
          widget.book.yourRating = rating; // تحديث تقييم المستخدم
          widget.book.rating = parsedRating;       // تحديث متوسط التقييم العام (اختياري)
        });
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Evaluation submitted successfully'.tr())),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل التقييم: ${response.data['message']}')),
        );}
    } catch (e) {
      print('Error while rating book: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء إرسال التقييم: $e')),
      );}}
  Future<bool> toggleFavorite(int bookId) async {
    final dio = Dio();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Please log in'.tr())),
      );
      return false;
    }
    try {
      final response = await dio.post(
        'http://10.127.226.88:8000/api/favorites/add',
        data: {'book_id': bookId},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },),);
      if (response.statusCode == 200) {
        final status = response.data['status'];
        final message = response.data['message'] ?? '';
        if (status == 1) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
          return true;
        } else if (status == 0 && message.toLowerCase().contains('already')) {
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text('The book is already in Favorites'.tr())),
          );
          return false;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل في تحديث المفضلة: $message')),
          );
          return false;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Failed to update favorites'.tr())),
        );
        return false;
      }
    } catch (e) {
      print("Error in favorite toggle: $e");
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Book is already in your favorites'.tr())),
      );
      return false;
    }}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text("Detail Screen".tr(),style: GoogleFonts.dancingScript(
          fontSize: 25,
          color: Colors.black,
        ),),
        backgroundColor: const Color(0xffa15abd),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: widget.book.coverUrl,
                  width: 120,
                  height: 200,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.error, size: 40),
                ),),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      infoRow('Category:'.tr(), widget.book.category ?? 'غير معروف'),
                      infoRow('ISBN:'.tr(), widget.book.isbn),
                      infoRow('Publish Year:'.tr(), widget.book.publishYear),
                      infoRow('Page Count:'.tr(), '${widget.book.pageCount} صفحة'),
                      infoRow('Publisher:'.tr(), widget.book.publisher),
                      infoRow('Language:'.tr(), widget.book.language),
                    ],),),),],),
          const SizedBox(height: 24),
          _buildHeaderAndFavorite(),
          const SizedBox(height: 8),
          Text(
            'By ${widget.book.author}'.tr(),
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildRatingStars(widget.book.rating),
              const SizedBox(width: 12),
            ],),
          const SizedBox(height: 24),
          _buildActionButtons(),
          const SizedBox(height: 24),
          _buildDescriptionSection(),
          const SizedBox(height: 24),
        ],),);}
  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 4),
          Expanded(child: Text(value)),
        ],),);}
  Widget _buildHeaderAndFavorite() {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.book.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),),),
        IconButton(
          icon: Icon(
            size: 30,
            widget.book.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: widget.book.isFavorite ? Colors.red : Colors.grey,
          ),
          onPressed: () async {
            final success = await toggleFavorite(widget.book.id);
            if (success) {
              setState(() {
                widget.book.isFavorite = !widget.book.isFavorite;
              });}},),],);}
  Widget _buildDescriptionSection() {
    final text = widget.book.description;
    final isLongText = text.length > 200;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description'.tr(),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),),
        const SizedBox(height: 8),
        Text(
          _isExpanded
              ? text
              : '${text.substring(0, text.length < 200 ? text.length : 200)}...',
          textAlign: TextAlign.justify,
        ),
        if (isLongText)
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Text(
              _isExpanded ? 'Show less'.tr() : 'Read more'.tr(),
              style: const TextStyle(
                color: Color(0xffa15abd),
                fontWeight: FontWeight.w500,
              ),),),
        const SizedBox(height: 16),
        Text(
          'Subject'.tr(),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),),
        const SizedBox(height: 8),
        Text(
          widget.book.subject,
        ),
        SizedBox(height: 30),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 0.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Similar Books Liked'.tr(),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),],),),
        const SizedBox(height: 10),
        Container(
          height: 230,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 0.0),
            itemCount: recommendedBooks.length > 5 ? 5 : recommendedBooks.length,
            itemBuilder: (context, index) {
              var book = recommendedBooks[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookDetailScreen(bookId: book.id),
                    ),);},
                child: Container(
                  width: 120,
                  margin: const EdgeInsets.only(right: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 130,
                        width: 100,
                        child: CachedNetworkImage(
                          imageUrl: book.coverUrl,
                          fit: BoxFit.fill,
                          placeholder: (context, url) =>
                          const Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                        ),),
                      const SizedBox(height: 10),
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      RatingBarIndicator(
                        rating: book.averageRating,
                        itemBuilder: (context, _) => const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        itemCount: 5,
                        itemSize: 18.0,
                        direction: Axis.horizontal,
                      ),],),),);},),),],);}
  Widget _buildRatingStars(double rating) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            RatingBarIndicator(
              rating: rating,
              itemBuilder: (context, _) => const Icon(
                Icons.star,
                color: Colors.amber,
              ),
              itemCount: 5,
              itemSize: 30,
              direction: Axis.horizontal,
            ),
            const SizedBox(width: 8),
             Text(
              'avg: '.tr(),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              rating.toStringAsFixed(1),
              style: const TextStyle(fontSize: 16),
            ),],),
        const SizedBox(height: 8),
        if (widget.book.yourRating > 0)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text(
                'Your Rating:'.tr(),
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              RatingBar.builder(
                initialRating: widget.book.yourRating,
                minRating: 0,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemSize: 30,
                itemPadding: const EdgeInsets.symmetric(horizontal: 2.0),
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                onRatingUpdate: (secondRating) {
                  if (secondRating > 0) {
                    rateBook(secondRating);
                  }},),],)
        else
          GestureDetector(
            onTap: () {
              if (!hasRead) {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title:  Text('Alert!'.tr()),
                    content:  Text('You Can not Rating This Book Before Reading It'.tr()),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child:  Text('Ok'.tr()),
                      ),],),);}},
            child: AbsorbPointer(
              absorbing: !hasRead,
              child: RatingBar.builder(
                initialRating: 0,
                minRating: 0,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemSize: 30,
                itemPadding: const EdgeInsets.symmetric(horizontal: 2.0),
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                onRatingUpdate: (secondRating) {
                  if (secondRating > 0) {
                    rateBook(secondRating);
                  }},),),),],);}
  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.menu_book,color: Colors.white,),
          label:  Text("Read Now".tr(),style: TextStyle(color: Colors.white),),
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xffa15abd)),
          onPressed: () async {
            if (widget.book.previewUrl.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content: Text("There is no PDF link for the book.".tr())),
              );
              return;
            }
            final fileName = "${widget.book.id}_${widget.book.title.replaceAll(" ", "_")}.pdf";
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PdfViewerScreen(
                  url: widget.book.previewUrl,
                  title: widget.book.title,
                ),
              ),
            );
            setState(() {
              hasRead = true; // ✅ السماح بالتقييم بعد القراءة
            });},),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white, // الزر دائمًا أبيض
            foregroundColor: isInLibrary ? Colors.grey : Color(0xffa15abd), // لون الأيقونة والنص
            disabledForegroundColor: Colors.grey, // عندما يكون الزر معطلًا
            side: BorderSide(color: Color(0xffa15abd)), // لإضافة حدود بنفس لون الأيقونة
          ),
          icon: Icon(isInLibrary ? Icons.check : Icons.library_add),
          label: Text(isInLibrary ? 'Added'.tr() : 'Add To My Library'.tr()),
          onPressed: isInLibrary
              ? null
              : () async {
            bool success = await addBookToLibraryOnServer(widget.book.id);
            if (success) {
              setState(() {
                isInLibrary = true;
              });}},),],);}}