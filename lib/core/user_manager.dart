// lib/core/user_manager.dart

class UserManager {
  static String? _loggedInEmail;

  /// Set logged-in email
  static void setEmail(String email) {
    _loggedInEmail = email;
  }

  /// Get logged-in email
  static String? getEmail() => _loggedInEmail;
}
