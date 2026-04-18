import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _profileKey = "user_profile";

  static Future<void> saveProfile(Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile));
  }

  static Future<Map<String, dynamic>> fetchProfile(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_profileKey);
    if (data != null) {
      final Map<String, dynamic> profile = jsonDecode(data);
      // Ensure we're fetching the profile for the correct email if we support multiple users,
      // but for now, we just have one local profile.
      return profile;
    }
    return {};
  }
}
