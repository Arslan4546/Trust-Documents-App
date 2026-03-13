import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:trust_documents/admin/documaent/model/ducument_model.dart';

class ImageScreen extends StatelessWidget {
  final DocumentModel doc;
  const ImageScreen({required this.doc});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Color(0xFF0073E6),
    appBar: AppBar(
      iconTheme: IconThemeData(
      color: Colors.white,
    ),
      backgroundColor: Color(0xFF0073E6),
      foregroundColor: Colors.white,
      title: Text(doc.title),
    ),
    body: PhotoView(imageProvider: NetworkImage(doc.file)),
  );
}
