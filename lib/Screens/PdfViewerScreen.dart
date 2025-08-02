import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:untitled1/main.dart';

class PdfViewerScreen extends StatefulWidget {
  final String url;
  final String title;

  const PdfViewerScreen({required this.url, required this.title});

  @override
  _PdfViewerScreenState createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? localPath;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadOrDownloadPdf();
  }
  Future<void> loadOrDownloadPdf() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final fileName = widget.title.replaceAll(' ', '_') + '.pdf';
      final filePath = '${dir.path}/$fileName';

      final file = File(filePath);

      if (await file.exists()) {

        print('الملف موجود مسبقًا في: $filePath');
        setState(() {
          localPath = filePath;
          isLoading = false;
        });
      } else {

        print('تحميل الملف من الإنترنت...');
        final response = await Dio().download(widget.url, filePath);

        if (response.statusCode == 200) {
          setState(() {
            localPath = filePath;
            isLoading = false;
          });
        } else {
          throw Exception('Failed to load PDF'.tr());
        }
      }
    } catch (e) {
      print('خطأ في تحميل أو فتح PDF: $e');
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Failed to load or open PDF file'.tr())),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xffa15abd),
          title: Text(widget.title)),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : PDFView(
        filePath: localPath!,
        autoSpacing: true,
        enableSwipe: true,
        swipeHorizontal: false,
        pageSnap: true,
        fitPolicy: FitPolicy.BOTH,
      ),
    );
  }
}
