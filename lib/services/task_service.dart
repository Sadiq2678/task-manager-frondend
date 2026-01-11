import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class TaskService {
  static const String baseUrl = "https://task-manager-backend-l5k2.onrender.com/api";
  final AuthService _authService = AuthService();

  Future<List<dynamic>> getTasks() async {
    try {
      final token = await _authService.getToken();
      
      print("Token: $token"); // Debug log
      
      if (token == null || token.isEmpty) {
        throw Exception("No authentication token found");
      }

      final response = await http.get(
        Uri.parse("$baseUrl/tasks"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception("Connection timeout");
        },
      );

      print("Status code: ${response.statusCode}"); // Debug log
      print("Response body: ${response.body}"); // Debug log

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);
        if (decodedData is List) {
          return decodedData;
        } else if (decodedData is Map && decodedData.containsKey('tasks')) {
          return decodedData['tasks'] as List;
        }
        return [];
      } else if (response.statusCode == 401) {
        throw Exception("Unauthorized - Please login again");
      } else {
        throw Exception("Failed to load tasks: ${response.statusCode}");
      }
    } catch (e) {
      print("Error in getTasks: $e"); // Debug log
      rethrow;
    }
  }

  Future<void> createTask(String title, String description, String status) async {
    try {
      final token = await _authService.getToken();
      
      if (token == null || token.isEmpty) {
        throw Exception("No authentication token found");
      }

      final response = await http.post(
        Uri.parse("$baseUrl/tasks"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "title": title,
          "description": description,
          "status": status,
        }),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception("Connection timeout");
        },
      );

      print("Create task status: ${response.statusCode}");
      print("Create task response: ${response.body}");

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception("Failed to create task: ${response.statusCode}");
      }
    } catch (e) {
      print("Error creating task: $e");
      rethrow;
    }
  }
}
