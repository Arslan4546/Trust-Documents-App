import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trust_documents/admin/documaent/model/ducument_model.dart';
import 'package:trust_documents/utils/theme.dart';

class StatusBadge extends StatelessWidget {
  final DocStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _config(status);
    final color = config['color'] as Color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config['icon'] as IconData, size: 11, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            (config['label'] as String).toUpperCase(),
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _config(DocStatus s) {
    switch (s) {
      case DocStatus.approved:
        return {
          'label': 'Approved',
          'color': AppColors.green,
          'icon': Icons.check_circle_rounded,
        };
      case DocStatus.rejected:
        return {
          'label': 'Rejected',
          'color': AppColors.red,
          'icon': Icons.cancel_rounded,
        };
      default:
        return {
          'label': 'Pending',
          'color': AppColors.amber,
          'icon': Icons.hourglass_empty_rounded,
        };
    }
  }
}
