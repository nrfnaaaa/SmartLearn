// pdf_viewer_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

class PdfViewerScreen extends StatefulWidget {
  final String assetPath;
  final String title;

  const PdfViewerScreen({
    Key? key,
    required this.assetPath,
    required this.title,
  }) : super(key: key);

  @override
  _PdfViewerScreenState createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? localPath;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadPdfFromAssets();
  }

  Future<void> loadPdfFromAssets() async {
    try {
      // 1. Load the PDF data from the assets folder
      final byteData = await rootBundle.load(widget.assetPath);

      // 2. Get a temporary folder on the phone
      final dir = await getApplicationDocumentsDirectory();

      // 3. Create a temporary file
      final file = File('${dir.path}/temp_document.pdf');

      // 4. Write the asset data to the temporary file
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

      // 5. Open the viewer
      if (mounted) {
        setState(() {
          localPath = file.path;
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading PDF asset: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : localPath != null
          ? PDFView(
        filePath: localPath!,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: false,
        pageFling: false,
        pageSnap: false, // Smoother scrolling for documents
      )
          : const Center(child: Text("Failed to load PDF")),
    );
  }
}