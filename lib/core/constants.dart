class AppConstants {
  // API Base URL - Change this to your Laravel backend URL
  static const String baseUrl = 'http://localhost:8000/api';

  // Colors as per requirements
  static const int primaryColor = 0xFF00796B; // Teal
  static const int accentColor = 0xFF0288D1; // Blue
  static const int backgroundColor = 0xFFFFFFFF; // Clean White
  static const int surfaceColor = 0xFFF5F5F5; // Light Gray
  static const int textColor = 0xFF212121; // Dark Gray for text
  static const int textSecondaryColor = 0xFF757575; // Medium Gray for secondary text

  // Geofencing
  static const double officeLatitude = -6.2088; // Example: Jakarta coordinates
  static const double officeLongitude = 106.8456;
  static const double geofenceRadius = 100.0; // 100 meters

  // Face Recognition
  static const double faceSimilarityThreshold = 0.8;

  // Timeouts
  static const int apiTimeout = 30; // seconds
}