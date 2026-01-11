import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String baseUrl = "https://task-manager-backend-l5k2.onrender.com/api";

class AuthService {
  Future<bool> register(String name, String email, String password) async {
    print("=== REGISTER ATTEMPT ===");
    print("Name: $name");
    print("Email: $email");
    print("URL: $baseUrl/auth/register");

    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/auth/register"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "name": name,
              "email": email,
              "password": password,
            }),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              print("Register request timed out!");
              throw Exception("Connection timeout");
            },
          );

      print("Register Status Code: ${res.statusCode}");
      print("Register Response: ${res.body}");

      if (res.statusCode == 201) {
        return true;
      } else if (res.statusCode == 400 || res.statusCode == 409) {
        print("Registration failed: Email already exists or invalid data");
        return false;
      } else {
        print("Registration failed: Server error");
        return false;
      }
    } catch (e) {
      print("Register Error: $e");
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    print("=== LOGIN ATTEMPT ===");
    print("Email: $email");
    print("URL: $baseUrl/auth/login");

    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/auth/login"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "email": email,
              "password": password,
            }),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              print("Login request timed out!");
              throw Exception("Connection timeout");
            },
          );

      print("Login Status Code: ${res.statusCode}");
      print("Login Response: ${res.body}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", data["token"]);

        print("=== TOKEN STORED ===");
        print("Token: ${data["token"]}");
        print("====================");

        return true;
      }
      return false;
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  Future<bool> logout() async {
    print("=== LOGOUT ATTEMPT ===");

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      if (token != null) {
        try {
          final res = await http
              .post(
                Uri.parse("$baseUrl/auth/logout"),
                headers: {
                  "Authorization": "Bearer $token",
                  "Content-Type": "application/json",
                },
              )
              .timeout(
                const Duration(seconds: 5),
                onTimeout: () {
                  print("Logout request timed out - clearing local token anyway");
                  throw Exception("Connection timeout");
                },
              );

          print("Logout Status Code: ${res.statusCode}");
          print("Logout Response: ${res.body}");
        } catch (e) {
          print("Logout API Error: $e - clearing local token anyway");
        }
      }

      // Always clear token from local storage
      await prefs.remove("token");
      await prefs.clear(); // Clear all stored data
      print("Token cleared from local storage");

      return true;
    } catch (e) {
      print("Logout Error: $e");
      // Still clear local token even if everything fails
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove("token");
        await prefs.clear();
      } catch (e) {
        print("Failed to clear token: $e");
      }
      return true;
    }
  }
}
