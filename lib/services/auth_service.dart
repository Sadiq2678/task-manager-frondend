import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String baseUrl = "http://172.24.86.230:5000/api";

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

      return res.statusCode == 201;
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
        final res = await http
            .post(
              Uri.parse("$baseUrl/auth/logout"),
              headers: {
                "Authorization": "Bearer $token",
                "Content-Type": "application/json",
              },
            )
            .timeout(
              const Duration(seconds: 10),
              onTimeout: () {
                print("Logout request timed out!");
                throw Exception("Connection timeout");
              },
            );

        print("Logout Status Code: ${res.statusCode}");
        print("Logout Response: ${res.body}");
      }

      // Clear token from local storage regardless of API response
      await prefs.remove("token");
      print("Token cleared from local storage");

      return true;
    } catch (e) {
      print("Logout Error: $e");
      // Still clear local token even if API call fails
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove("token");
      return true;
    }
  }
}
