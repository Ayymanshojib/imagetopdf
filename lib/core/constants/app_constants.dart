/// Application-wide constants
class AppConstants {
  // App Information
  static const String appName = 'PictoPDF';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String recentPdfsKey = 'recent_pdfs';
  static const String settingsKey = 'app_settings';
  
  // PDF Settings
  static const List<String> pageSizes = ['A4', 'Letter', 'Legal'];
  static const List<String> orientations = ['Portrait', 'Landscape'];
  static const String defaultPageSize = 'A4';
  static const String defaultOrientation = 'Portrait';
  
  // Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);
  
  // UI Constants
  static const double borderRadius = 16.0;
  static const double cardElevation = 2.0;
  static const double spacing = 16.0;
  static const double smallSpacing = 8.0;
  
  // Grid Settings
  static const int gridCrossAxisCount = 3;
  static const double gridChildAspectRatio = 1.0;
  static const double gridSpacing = 4.0;
}
