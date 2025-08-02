import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'book_section_screen.dart';

class Section {
  final int id;
  final String name;

  Section({required this.id, required this.name});

  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(
      id: json['id'],
      name: json['name'],
    );
  }
}

class SectionScreen extends StatefulWidget {
  @override
  _SectionScreenState createState() => _SectionScreenState();
}

class _SectionScreenState extends State<SectionScreen> {
  final FocusNode _searchFocusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

  List<Section> sections = [];
  List<Section> filteredSections = [];

  bool _isSearching = false;
  bool _searchHasResult = true;

  @override
  void initState() {
    super.initState();
    fetchSections();

    _searchFocusNode.addListener(() {
      setState(() {}); // لإعادة بناء الواجهة عند التركيز
    });
  }

  Future<void> fetchSections() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        print('No token found');
        return;
      }

      var dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $token';

      var response = await dio.get(
        "http://10.127.226.88:8000/api/categories/all-categories?show_all=true",
      );

      if (response.statusCode == 200 && response.data['status'] == 1) {
        List data = response.data['data'];
        List<Section> fetchedSections =
        data.map((e) => Section.fromJson(e)).toList();

        setState(() {
          sections = fetchedSections;
          filteredSections = fetchedSections;
        });
      } else {
        print("Unexpected response: ${response.data}");
      }
    } catch (e) {
      print("Error fetching sections: $e");
    }
  }

  void _filterSections(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        filteredSections = List.from(sections);
        _isSearching = false;
        _searchHasResult = true;
      });
    } else {
      searchSectionsFromApi(query.trim());
    }
  }

  Future<void> searchSectionsFromApi(String name) async {
    setState(() {
      _isSearching = true;
      _searchHasResult = true;
    });

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null) {
        print('No token found');
        return;
      }

      var dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $token';

      var response = await dio.get(
        "http://10.127.226.88:8000/api/categories/search",
        queryParameters: {'name': name},
      );

      if (response.statusCode == 200) {
        if (response.data['status'] == 1) {
          var sectionJson = response.data['data'];
          Section foundSection = Section.fromJson(sectionJson);

          setState(() {
            filteredSections = [foundSection];
            _searchHasResult = true;
          });
        } else {
          setState(() {
            filteredSections = [];
            _searchHasResult = false;
          });
        }
      }
    } on DioError catch (e) {
      if (e.response?.statusCode == 404) {
        setState(() {
          filteredSections = [];
          _searchHasResult = false;
        });
      } else {
        print("Search error: ${e.message}");
      }
    } catch (e) {
      print("Unexpected error: $e");
    }
  }


  void _navigateToSectionDetail(String sectionName, int categoryId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookScreen(categoryId: categoryId),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    final bool showNotFound = _searchController.text.trim().isNotEmpty &&
        _isSearching &&
        !_searchHasResult;

    return Scaffold(
      appBar: AppBar(
        title:  Text(
          "Section Screen".tr(),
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
                focusNode: _searchFocusNode,
                onChanged: _filterSections,
                decoration:  InputDecoration(
                  hintText: 'Search by section name'.tr(),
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
                itemCount: filteredSections.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.8,
                ),
                itemBuilder: (context, index) {
                  //final sectionName = filteredSections[index].name;
                  final section = filteredSections[index];
                  final sectionName = section.name;
                  final categoryId = section.id;

                  return InkWell(
                    onTap: () => _navigateToSectionDetail(sectionName,categoryId),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                        border: Border.all(
                            color: Color(0xffa15abd), width: 1),
                      ),
                      child: Center(
                        child: Text(
                          sectionName,
                          style:const TextStyle(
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





