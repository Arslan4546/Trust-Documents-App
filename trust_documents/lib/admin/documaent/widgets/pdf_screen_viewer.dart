import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:trust_documents/admin/documaent/model/ducument_model.dart';

class PdfScreen extends StatefulWidget {
  final DocumentModel doc;
  const PdfScreen({required this.doc});
  @override
  State<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends State<PdfScreen> {
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      iconTheme: IconThemeData(
      color: Colors.white, // 👈 Back button color
    ),
      backgroundColor: const Color(0xFF0073E6),
      foregroundColor: Colors.white,
      title: Text(widget.doc.title),
    ),
    body: SfPdfViewer.network(
      widget.doc.file,
      onDocumentLoadFailed: (details) => log(details.description),
    ),
  );
}
