// lib/core/utils/validators.dart
class Validators {
  static String? mobile(String? v) {
    if (v == null || v.isEmpty) return 'Mobile number is required';
    if (!RegExp(r'^\d{10,15}$').hasMatch(v)) return 'Enter a valid 10-15 digit mobile number';
    return null;
  }
  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    return null;
  }
  static String? required(String? v, [String field = 'This field']) {
    if (v == null || v.trim().isEmpty) return '$field is required';
    return null;
  }
  static String? email(String? v) {
    if (v == null || v.isEmpty) return null; // optional
    if (!RegExp(r'^[\w\-.]+@[\w\-]+\.[a-z]{2,}$').hasMatch(v)) return 'Enter a valid email';
    return null;
  }
}
