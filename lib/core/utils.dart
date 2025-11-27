import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart'; // Will be added with dependencies
import 'constants.dart';

class Utils {
  // Calculate distance between two points (Haversine formula)
  static double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371000; // meters
    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);
    double a = (sin(dLat / 2) * sin(dLat / 2)) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
        (sin(dLon / 2) * sin(dLon / 2));
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  // Check if user is within geofence
  static bool isWithinGeofence(double latitude, double longitude) {
    double distance = calculateDistance(
      latitude,
      longitude,
      AppConstants.officeLatitude,
      AppConstants.officeLongitude,
    );
    return distance <= AppConstants.geofenceRadius;
  }

  // Format date time
  static String formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  // Show snackbar
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
  }

  // Validate email
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Calculate working hours
  static double calculateWorkingHours(DateTime checkIn, DateTime checkOut) {
    return checkOut.difference(checkIn).inMinutes / 60.0;
  }

  // Encode image to base64
  static String imageToBase64(String imagePath) {
    // This would be implemented with image processing
    return '';
  }

  // Decode base64 to image
  static Image base64ToImage(String base64String) {
    return Image.memory(base64Decode(base64String));
  }
}