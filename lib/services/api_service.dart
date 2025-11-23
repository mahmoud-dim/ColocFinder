import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

/// API Service class for consuming web services.
/// Handles communication with your backend API and syncs with SQFLite.
class ApiService {
  // TODO: Replace with your backend base URL
  static const String baseUrl = 'https://your-backend-api.com/api';
  
  // Optional: Add authentication token if your API requires it
  String? _authToken;

  /// Set authentication token for API requests
  void setAuthToken(String? token) {
    _authToken = token;
  }

  /// Get headers for API requests
  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  // ==================== USER ENDPOINTS ====================

  /// Register/Create a new user on the backend
  /// Returns the created user data
  Future<Map<String, dynamic>> createUser(User user) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users'),
        headers: _headers,
        body: json.encode({
          'name': user.name,
          'email': user.email,
          'password': user.password,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to create user: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error creating user: $e');
    }
  }

  /// Login user and get authentication token
  /// Returns user data and token
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers,
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        // Store token if provided
        if (data.containsKey('token')) {
          _authToken = data['token'] as String;
        }
        return data;
      } else {
        throw Exception('Login failed: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error during login: $e');
    }
  }

  /// Fetch all users from the backend API
  /// Returns a list of maps containing user data
  Future<List<Map<String, dynamic>>> fetchUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching users: $e');
    }
  }

  /// Fetch a single user by ID from the backend API
  /// Returns a map containing user data or null if not found
  Future<Map<String, dynamic>?> fetchUserById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/$id'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }

  /// Update user on the backend
  /// Returns updated user data
  Future<Map<String, dynamic>> updateUser(User user) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/${user.id}'),
        headers: _headers,
        body: json.encode({
          'name': user.name,
          'email': user.email,
          'password': user.password,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to update user: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error updating user: $e');
    }
  }

  /// Delete user from the backend
  /// Returns true if successful
  Future<bool> deleteUser(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/users/$id'),
        headers: _headers,
      );

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }

  // ==================== SYNC METHODS ====================

  /// Sync local users to backend (for offline support)
  /// Call this when device comes back online
  Future<void> syncUsersToBackend(List<User> localUsers) async {
    for (var user in localUsers) {
      try {
        if (user.id != null && user.id! > 0) {
          // User exists, try to update
          await updateUser(user);
        } else {
          // New user, create on backend
          await createUser(user);
        }
      } catch (e) {
        print('Error syncing user ${user.email}: $e');
        // Continue with other users
      }
    }
  }

  /// Sync backend users to local database
  /// Call this to refresh local data from backend
  Future<List<User>> syncUsersFromBackend() async {
    try {
      final usersData = await fetchUsers();
      return usersData.map((data) => User(
        id: data['id'] as int?,
        name: data['name'] as String,
        email: data['email'] as String,
        password: data['password'] as String? ?? '',
      )).toList();
    } catch (e) {
      throw Exception('Error syncing from backend: $e');
    }
  }
}



