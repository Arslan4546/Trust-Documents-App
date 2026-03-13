import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FileTypeIcon extends StatelessWidget {
  final String fileType;
  final double size;

  const FileTypeIcon({super.key, required this.fileType, this.size = 46});

  @override
  Widget build(BuildContext context) {
    final config = _config(fileType.toUpperCase());

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: config['gradient'] as List<Color>,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (config['shadowColor'] as Color).withValues(alpha: 0.3),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            config['icon'] as IconData,
            color: Colors.white,
            size: size * 0.38,
          ),
          const SizedBox(height: 2),
          Text(
            config['label'] as String,
            style: GoogleFonts.inter(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: size * 0.18,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _config(String type) {
    switch (type) {
      case 'PDF':
        return {
          'label': 'PDF',
          'icon': Icons.picture_as_pdf_rounded,
          'gradient': const [Color(0xFFE53E3E), Color(0xFFFC8181)],
          'shadowColor': const Color(0xFFE53E3E),
        };
      case 'DOCX':
      case 'DOC':
        return {
          'label': 'DOC',
          'icon': Icons.description_rounded,
          'gradient': const [Color(0xFF1A56DB), Color(0xFF4D9EFF)],
          'shadowColor': const Color(0xFF1A56DB),
        };
      case 'XLSX':
      case 'XLS':
        return {
          'label': 'XLS',
          'icon': Icons.table_chart_rounded,
          'gradient': const [Color(0xFF16A34A), Color(0xFF4ADE80)],
          'shadowColor': const Color(0xFF16A34A),
        };
      case 'IMG':
      case 'PNG':
      case 'JPG':
      case 'JPEG':
        return {
          'label': 'IMG',
          'icon': Icons.image_rounded,
          'gradient': const [Color(0xFF7C3AED), Color(0xFFA78BFA)],
          'shadowColor': const Color(0xFF7C3AED),
        };
      default:
        return {
          'label': type.length > 3 ? type.substring(0, 3) : type,
          'icon': Icons.insert_drive_file_rounded,
          'gradient': const [Color(0xFFD97706), Color(0xFFFBBF24)],
          'shadowColor': const Color(0xFFD97706),
        };
    }
  }
}
