import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trust_documents/admin/documaent/viewModel/document_controller.dart';
import 'package:trust_documents/utils/theme.dart';

class FilterChipRow extends StatelessWidget {
  const FilterChipRow({super.key});

  static const _filters = [
    ('All', Icons.grid_view_rounded),
    ('Pending', Icons.hourglass_empty_rounded),
    ('Approved', Icons.check_circle_outline_rounded),
    ('Rejected', Icons.cancel_outlined),
  ];

  Color _activeColor(String filter) {
    switch (filter) {
      case 'Approved':
        return AppColors.green;
      case 'Rejected':
        return AppColors.red;
      case 'Pending':
        return AppColors.amber;
      default:
        return AppColors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<DocumentController>();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Obx(
        () => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _filters.map((tuple) {
              final f = tuple.$1;
              final icon = tuple.$2;
              final selected = ctrl.selectedFilter.value == f;
              final activeColor = _activeColor(f);

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => ctrl.setFilter(f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? activeColor
                          : activeColor.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: selected
                            ? activeColor
                            : activeColor.withValues(alpha: 0.25),
                        width: 1.3,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          size: 13,
                          color: selected ? Colors.white : activeColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          f,
                          style: GoogleFonts.inter(
                            color: selected ? Colors.white : activeColor,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w600,
                            fontSize: 13,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
