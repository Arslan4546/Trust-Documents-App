import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Reusable UI widgets for the home module
class HomeWidgets {
  HomeWidgets._(); // Private constructor

  /// Builds a custom bottom navigation bar with three sections
  static Widget buildCustomBottomNav({
    required int selectedIndex,
    required VoidCallback onHomePressed,
    required VoidCallback onUploadPressed,
    required VoidCallback onProfilePressed,
  }) {
    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: AppConstants.primaryColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Home Button
          _buildNavButton(
            icon: Icons.home,
            label: AppConstants.home,
            isSelected: selectedIndex == AppConstants.homeIndex,
            onPressed: onHomePressed,
          ),
          // Upload Button (Center - Floating)
          _buildUploadButton(onPressed: onUploadPressed),
          // Profile Button
          _buildNavButton(
            icon: Icons.person,
            label: AppConstants.profile,
            isSelected: selectedIndex == AppConstants.profileIndex,
            onPressed: onProfilePressed,
          ),
        ],
      ),
    );
  }

  /// Builds a standard navigation tab button
  static Widget _buildNavButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? Colors.white
                    : Colors.white.withOpacity(0.6),
                size: AppConstants.iconSizeMedium,
              ),
              const SizedBox(height: AppConstants.paddingSmall),
              Text(
                label,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withOpacity(0.6),
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the floating upload button in the center of bottom nav
  static Widget _buildUploadButton({required VoidCallback onPressed}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: AppConstants.backgroundColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.cloud_upload_outlined,
              color: AppConstants.primaryColor,
              size: AppConstants.iconSizeLarge,
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the empty state when no documents exist
  static Widget buildNoDocumentsPlaceholder() {
    return Container(
      margin: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          Icon(
            Icons.folder_open,
            size: AppConstants.iconSizeExtraLarge,
            color: Colors.grey[400],
          ),
          const SizedBox(height: AppConstants.paddingLarge),
          Text(
            AppConstants.noDocumentsTitle,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: AppConstants.paddingSmall),
          Text(
            AppConstants.noDocumentsSubtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds section title with documents heading
  static Widget buildSectionTitle(String title) {
    return Text(
      title,
      style: AppConstants.sectionTitleStyle,
    );
  }

  /// Builds a delete confirmation dialog
  static void showDeleteConfirmationDialog({
    required BuildContext context,
    required String fileName,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppConstants.deleteConfirmTitle),
        content: Text(
          'Are you sure you want to delete "$fileName"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppConstants.cancel),
          ),
          TextButton(
            onPressed: () {
              onConfirm();
              Navigator.pop(context);
            },
            child: const Text(
              AppConstants.deleteConfirmAction,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
