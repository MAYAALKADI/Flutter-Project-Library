import 'dart:io';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled1/Screens/book_auther_screen.dart';
import 'package:untitled1/Screens/profilecreen.dart';
import 'package:untitled1/Screens/recentlyAddedScreen.dart';
import 'package:untitled1/Screens/sectionScreen.dart';
import '../model/category_model.dart';
import '../services/api_service.dart';
import '../services/hightest_rated_services.dart';
import '../services/resently_add_book_services.dart';
import 'aboutUsScreen.dart';
import 'authorScreen.dart';
import 'bookDetailScreen.dart';
import 'book_section_screen.dart';
import 'bookmodel.dart';
import 'darkModeLightMode.dart';
import 'favouriteScreen.dart';
import 'highestRatedScreen.dart';
import 'myLibrary.dart';

class RecommendedBook {
  final int id;
  final String title;
  final String coverUrl;
  RecommendedBook({
    required this.id,
    required this.title,
    required this.coverUrl,
  });
  factory RecommendedBook.fromJson(Map<String, dynamic> json) {
    return RecommendedBook(
      id: json['id'],
      title: json['title'],
      coverUrl: json['cover_url'],
    );}}
class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}
class _HomeState extends State<Home> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<Category> sections = [];
  List<Author> authors = [];
  List<RecentlyAddBook> latestBooks = [];
  bool isLoadingLatestBooks = true;
  List<HighestRatedBook> highestRatedBooks = [];
  bool isLoadingHighestRated = true;
  bool isLoadingRecommended = true;
  List<RecommendedBook> recommendedBooks = [];
  @override
  void initState() {
    super.initState();
    fetchSections();
    fetchAuthors();
    fetchLatestBooks();
    fetchHighestRatedBooks();
    fetchRecommendedBooks();
  }
  void fetchRecommendedBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await Dio().post(
        'http://10.127.226.88:8000/api/books/recommend',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },),);
      print("Response status: ${response.statusCode}");
      print("Response data: ${response.data}");
      if (response.statusCode == 200 && response.data['status'] == 1) {
        List<dynamic> data = response.data['data'];
        setState(() {
          recommendedBooks = data.map((bookJson) => RecommendedBook.fromJson(bookJson)).toList();
          isLoadingRecommended = false;  // ← تم تحميل البيانات بنجاح
        });
      } else {
        print("Failed to load recommended books: ${response.data}");
        setState(() {
          isLoadingRecommended = false;  // ← حتى لو فشل
        });}
    } catch (e) {
      print("Error fetching recommended books: $e");
      setState(() {
        isLoadingRecommended = false;  // ← حتى لو حدث خطأ
      });}}
  void fetchHighestRatedBooks() async {
    setState(() {
      isLoadingHighestRated = true;
    });
    try {
      List<HighestRatedBook> fetchedBooks = await ApiServiceHighestRated().getHighestRatedBooks();
      setState(() {
        highestRatedBooks = fetchedBooks;
        isLoadingHighestRated = false;
      });
    } catch (e) {
      print("Error fetching highest rated books: $e");
      setState(() {
        isLoadingHighestRated = false;
      });}}
  void fetchLatestBooks() async {
    setState(() {
      isLoadingLatestBooks = true;
    });
    try {
      List<RecentlyAddBook> fetchedBooks = await ApiServiceRecentlyAddBook().getLatestBooks();
      setState(() {
        latestBooks = fetchedBooks;
        isLoadingLatestBooks = false;
      });
    } catch (e) {
      print("Error fetching latest books: $e");
      setState(() {
        isLoadingLatestBooks = false;
      });}}
  void fetchSections() async {
    List<Category> fetchedSections = await ApiService().getCategories();
    setState(() {
      sections = fetchedSections;
    });}
  void fetchAuthors() async {
    List<Author> fetchedAuthors = await ApiService().getAuthors();
    setState(() {
      authors = fetchedAuthors;
    });}
  void logoutUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      final response = await Dio().post(
        'http://10.127.226.88:8000/api/logout',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },),);
      if (response.statusCode == 200 && response.data['status'] == 1) {
        print("Logout successful");
        await prefs.remove('token');
        if (Platform.isAndroid) {
          SystemNavigator.pop();
        } else if (Platform.isIOS) {
          exit(0);
        }
      } else {
        print("Logout failed: ${response.data}");
      }
    } catch (e) {
      print("Logout error: $e");
    }}
  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    int recentlyAddedCount = min(latestBooks.length, 5);
    int highestRatedStartIndex = 2;
    int highestRatedCount = book.length > highestRatedStartIndex
        ? min(book.length - highestRatedStartIndex, 5)
        : 0;
    return Scaffold(
      key: _scaffoldKey,
      endDrawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            Container(
              height: 250,
              child: DrawerHeader(
                decoration:const BoxDecoration(
                  color: Color(0xffa15abd),
                ),
                child: Center(
                  child: Image.asset(
                    'assets/logo.png',
                    width: 250,
                    height: 250,
                    fit: BoxFit.contain,
                  ),),),),
            ListTile(
              leading: const Icon(Icons.person),
              title: Text('Profile'.tr()),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(),
                  ),);},),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text('language'.tr()),
              onTap: () {
                _showLanguageDialog(context);
              },),
            ListTile(
              leading: const Icon(Icons.help_rounded),
              title: Text('About Us'.tr()),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => AboutUsScreen()));
              },),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text('LogOut'.tr()),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: Text('Confirm Logout!'.tr()),
                      content: Text('Are you sure you want to logout?'.tr()),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop(); // إغلاق مربع الحوار فقط
                          },
                          child: Text('Cancel'.tr()),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop(); // إغلاق مربع الحوار
                            logoutUser(); // تنفيذ تسجيل الخروج
                          },
                          child: Text('Yes'.tr()),
                        ),],);},);},),],),),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 520,
                child: Stack(
                  children: [
                    Container(
                      height: 250,
                      decoration: const BoxDecoration(
                        color: Color(0xffa15abd),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.elliptical(500, 500),
                          bottomRight: Radius.elliptical(500, 500),
                        ),),),
                    Positioned(
                      top: 40,
                      right: 20,
                      child: IconButton(
                        icon: const Icon(Icons.menu, size: 30, color: Colors.white),
                        onPressed: () {
                          _scaffoldKey.currentState?.openEndDrawer();
                        },),),
                    Positioned(
                      top: 40,
                      left: 20,
                      child: ValueListenableBuilder(
                        valueListenable: themeNotifier,
                        builder: (context, currentMode, _) {
                          return IconButton(
                            onPressed: () {
                              if (themeNotifier.value == ThemeMode.light) {
                                themeNotifier.value = ThemeMode.dark;
                                saveThemeMode(ThemeMode.dark);
                              } else {
                                themeNotifier.value = ThemeMode.light;
                                saveThemeMode(ThemeMode.light);
                              }
                            },
                            icon: Icon(
                              currentMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode,
                              size: 30.0,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.only(top: 100.0),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                   Padding(
                                    padding: EdgeInsets.only(right: 50),
                                    child: Text(
                                      '   Recently Added'.tr(),
                                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                    ),),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => RecentlyAddedScreen()));
                                    },
                                    child: Text('View All ->'.tr(), style: TextStyle(fontSize: 15, color: Colors.purple)),
                                  ),],),),
                            const SizedBox(height: 20),
                            isLoadingLatestBooks
                                ?const Center(child: CircularProgressIndicator())
                                : recentlyAddedCount == 0
                                ? Center(child: Text('No books available'.tr()))
                                : CarouselSlider.builder(
                              itemCount: recentlyAddedCount,
                              itemBuilder: (BuildContext context, int index, int realIndex) {
                                var book = latestBooks[index]; // غيّرت اسم المتغير ليكون أوضح
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BookDetailScreen(bookId: book.id), // أو bookId: book.id حسب تعريفك
                                      ),);},
                                  child: Container(
                                    width: 150,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          height: 200,
                                          width: 150,
                                          child: CachedNetworkImage(
                                            imageUrl: book.imageUrl,
                                            fit: BoxFit.fill,
                                            placeholder: (context, url) => Center(child: CircularProgressIndicator()),
                                            errorWidget: (context, url, error) => Icon(Icons.error),
                                          ),),
                                        const SizedBox(height: 15),
                                        Text(
                                          book.title,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style:const TextStyle(fontWeight: FontWeight.bold),
                                        ),],),),);},
                              options: CarouselOptions(
                                height: 330,
                                viewportFraction: 0.48,
                                enlargeCenterPage: true,
                              ),),],),),),],),),
              Padding(
                padding: const EdgeInsets.only(left: 19.0, right: 15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     Text(
                      'Highest Rated'.tr(),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => HighestRatedScreen()));
                      },
                      child: Text('View All ->'.tr(), style: TextStyle(fontSize: 15, color: Colors.purple)),
                    ),],),),
              const SizedBox(height: 10),
              isLoadingHighestRated
                  ? const Center(child: CircularProgressIndicator())
                  : highestRatedBooks.isEmpty
                  ? Center(child: Text('No highly rated books available'.tr()))
                  : Container(
                height: 210,
                child: ListView.builder(
                  padding: const EdgeInsets.only(left: 15),
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: highestRatedBooks.length > 5 ? 5 : highestRatedBooks.length,
                  itemBuilder: (BuildContext context, int index) {
                    var book = highestRatedBooks[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookDetailScreen(bookId: book.id),
                          ),);},
                      child: Container(
                        width: 150,
                        height: 180,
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
                                placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                errorWidget: (context, url, error) => const Icon(Icons.error),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              book.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 5),
                            RatingBarIndicator(
                              rating: book.averageRating,
                              itemBuilder: (context, index) => const Icon(
                                Icons.star,
                                color: Colors.amber,
                              ),
                              itemCount: 5,
                              itemSize: 20.0,
                              direction: Axis.horizontal,),],),),);},),),
              const SizedBox(height: 20),
              const SizedBox(height: 30),
               Padding(
                padding:  EdgeInsets.symmetric(horizontal: 18.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                     Text(
                      'Recommended Books'.tr(),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),],),),
              const SizedBox(height: 10),
              Container(
                height: 200,
                child: isLoadingRecommended
                    ? const Center(child: CircularProgressIndicator())
                    : recommendedBooks.isEmpty
                    ? Center(child: Text('No recommended books available'.tr()))
                    : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 15),
                  itemCount: recommendedBooks.length > 7 ? 7 : recommendedBooks.length,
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
                                placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                errorWidget: (context, url, error) => const Icon(Icons.error),
                              ),),
                            const SizedBox(height: 10),
                            Text(
                              book.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),],),),);},),),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                      Text(
                      'Sections'.tr(),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => SectionScreen()));
                      },
                      child: Text('View All ->'.tr(), style: TextStyle(fontSize: 15, color: Colors.purple)),
                    ),],),),
              const SizedBox(height: 10),
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: sections.isEmpty
                    ?const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: sections.length > 10 ? 10 : sections.length,
                  itemBuilder: (context, index) {
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookScreen(categoryId: sections[index].id),
                          ),);
                        print("Tapped on section: ${sections[index].name}");
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xffa15abd),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            sections[index].name,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),),),);},),),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                      Text(
                      'Authors'.tr(),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => AutherScreen()));
                      },
                      child: Text('View All ->'.tr(), style: TextStyle(fontSize: 15, color: Colors.purple)),
                    ),],),),
              const SizedBox(height: 10),
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: authors.isEmpty
                    ?const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: authors.length > 10 ? 10 : authors.length,
                  itemBuilder: (context, index) {
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookAutherScreen(authorId: authors[index].id),
                          ),);
                        print("Tapped on author: ${authors[index].name}");
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xffa15abd),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            authors[index].name,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),),),);},),),
              const SizedBox(height: 20),
            ],),),),
      bottomNavigationBar: BottomAppBar(
        child: Container(
          padding: const EdgeInsets.only(top: 10),
          height: 60,
          color: const Color(0xffa15abd),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => Home()));
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.home_filled, color: Colors.white),
                    Text('Home'.tr(), style: TextStyle(color: Colors.white)),
                  ],),),
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => Favouritescreen()));
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite, color: Colors.white),
                    Text('Favourite'.tr(), style: TextStyle(color: Colors.white)),
                  ],),),
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => MylibraryScreen()));
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_library, color: Colors.white),
                    Text('My Library'.tr(), style: TextStyle(color: Colors.white)),
                  ],),),],),),),);}
  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('language'.tr()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('English'),
                onTap: () {
                  context.setLocale(Locale('en'));
                  Navigator.pop(context);
                },),
              ListTile(
                title: Text('العربية'),
                onTap: () {
                  context.setLocale(Locale('ar'));
                  Navigator.pop(context);
                },),],),);},);}}




