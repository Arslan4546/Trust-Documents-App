import 'package:flutter/material.dart';

/// Application-wide constants for the home module
class AppConstants {
  AppConstants._(); // Private constructor to prevent instantiation

  // Colors
  static const Color primaryColor = Color(0xFF1976D2);
  static const Color backgroundColor = Colors.white;
  static const Color lightBackgroundColor = Color(0xFFE3F2FD);
  static const Color lightGreyBackground = Color(0xFFF5F5F5);
  static const Color warningBackground = Color(0xFFFFF8E1);

  // Text Styles
  static const TextStyle appBarTitleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const TextStyle sectionTitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: primaryColor,
  );

  static const TextStyle placeholderTitleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.black87,
  );

  // Padding & Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingExtraLarge = 32.0;

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;

  // Icon Sizes
  static const double iconSizeSmall = 20.0;
  static const double iconSizeMedium = 28.0;
  static const double iconSizeLarge = 32.0;
  static const double iconSizeExtraLarge = 80.0;

  // Navigation
  static const int homeIndex = 0;
  static const int uploadIndex = 1;
  static const int profileIndex = 2;

  // Strings
  static const String myDocuments = 'My Documents';
  static const String profile = 'Profile';
  static const String home = 'Home';
  static const String upload = 'Upload';
  static const String yourDocuments = 'Your Documents';
  static const String noDocumentsTitle = 'No documents yet';
  static const String noDocumentsSubtitle = 'Tap the upload button to add documents';
  static const String deleteConfirmTitle = 'Delete Document?';
  static const String deleteConfirmAction = 'Delete';
  static const String cancel = 'Cancel';

  // Upload Screen Strings
  static const String uploadDocumentTitle = 'Upload Document';
  static const String uploadYourDocuments = 'Upload Your Documents';
  static const String uploadDescription = 'Choose PDF files or images to upload and store securely in the cloud';
  static const String chooseFile = 'Choose File';
  static const String uploading = 'Uploading...';
  static const String supportedFormats = 'Supported Formats';
  static const String pdf = 'PDF';
  static const String pdfFormat = 'Portable Document Format';
  static const String images = 'Images';
  static const String imagesFormat = 'JPG, PNG, GIF';
  static const String securityTip = 'Files are securely uploaded to the cloud and stored with encryption';
}
