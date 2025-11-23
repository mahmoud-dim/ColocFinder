import '../models/user.dart';
import '../database/database_helper.dart';

/// User Controller class containing business logic (métier) for user operations.
/// Handles validation, authentication, and user management operations.
class UserController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Validate email format
  /// Returns error message if invalid, null if valid
  String? validateEmail(String email) {
    if (email.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return 'Invalid email format';
    }

    return null;
  }

  /// Validate password
  /// Returns error message if invalid, null if valid
  String? validatePassword(String password) {
    if (password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  /// Validate name
  /// Returns error message if invalid, null if valid
  String? validateName(String name) {
    if (name.isEmpty) {
      return 'Name is required';
    }

    if (name.length < 2) {
      return 'Name must be at least 2 characters';
    }

    return null;
  }

  /// Check if email is unique in database
  /// Returns true if email is unique, false if already exists
  Future<bool> isEmailUnique(String email) async {
    final exists = await _dbHelper.emailExists(email);
    return !exists;
  }

  /// Create a new user with validation
  /// Returns a map with 'success' boolean and 'message' string
  Future<Map<String, dynamic>> createUser({
    required String name,
    required String email,
    required String password,
  }) async {
    // Validate name
    final nameError = validateName(name);
    if (nameError != null) {
      return {'success': false, 'message': nameError};
    }

    // Validate email format
    final emailError = validateEmail(email);
    if (emailError != null) {
      return {'success': false, 'message': emailError};
    }

    // Check if email is unique
    final isUnique = await isEmailUnique(email);
    if (!isUnique) {
      return {'success': false, 'message': 'Email already exists'};
    }

    // Validate password
    final passwordError = validatePassword(password);
    if (passwordError != null) {
      return {'success': false, 'message': passwordError};
    }

    // Create user
    try {
      final user = User(
        name: name,
        email: email,
        password: password,
      );

      final id = await _dbHelper.insertUser(user);
      return {
        'success': true,
        'message': 'User created successfully',
        'userId': id,
      };
    } catch (e) {
      return {'success': false, 'message': 'Error creating user: $e'};
    }
  }

  /// Authenticate user (login)
  /// Returns a map with 'success' boolean, 'message' string, and 'user' if successful
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    // Validate email format
    final emailError = validateEmail(email);
    if (emailError != null) {
      return {'success': false, 'message': emailError};
    }

    // Validate password
    final passwordError = validatePassword(password);
    if (passwordError != null) {
      return {'success': false, 'message': passwordError};
    }

    // Check credentials
    try {
      final user = await _dbHelper.getUserByEmailAndPassword(email, password);
      if (user != null) {
        return {
          'success': true,
          'message': 'Login successful',
          'user': user,
        };
      } else {
        return {'success': false, 'message': 'Password didn\'t match!'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error during login: $e'};
    }
  }

  /// Update user information
  /// Returns a map with 'success' boolean and 'message' string
  Future<Map<String, dynamic>> updateUser(User user) async {
    // Validate name
    final nameError = validateName(user.name);
    if (nameError != null) {
      return {'success': false, 'message': nameError};
    }

    // Validate email format
    final emailError = validateEmail(user.email);
    if (emailError != null) {
      return {'success': false, 'message': emailError};
    }

    // Check if email is unique (excluding current user)
    final existingUser = await _dbHelper.getUserById(user.id!);
    if (existingUser != null && existingUser.email != user.email) {
      final isUnique = await isEmailUnique(user.email);
      if (!isUnique) {
        return {'success': false, 'message': 'Email already exists'};
      }
    }

    // Validate password
    final passwordError = validatePassword(user.password);
    if (passwordError != null) {
      return {'success': false, 'message': passwordError};
    }

    // Update user
    try {
      await _dbHelper.updateUser(user);
      return {'success': true, 'message': 'User updated successfully'};
    } catch (e) {
      return {'success': false, 'message': 'Error updating user: $e'};
    }
  }

  /// Delete user by ID
  /// Returns a map with 'success' boolean and 'message' string
  Future<Map<String, dynamic>> deleteUser(int id) async {
    try {
      await _dbHelper.deleteUser(id);
      return {'success': true, 'message': 'User deleted successfully'};
    } catch (e) {
      return {'success': false, 'message': 'Error deleting user: $e'};
    }
  }

  /// Get all users
  /// Returns a list of User objects
  Future<List<User>> getAllUsers() async {
    return await _dbHelper.getAllUsers();
  }

  /// Simple AI feature: Suggest username based on user's name
  /// Generates a unique username by combining name with timestamp
  String suggestUsername(String name) {
    final cleanName = name.toLowerCase().replaceAll(' ', '_');
    final timestamp = DateTime.now().millisecondsSinceEpoch % 1000;
    return '${cleanName}_$timestamp';
  }
}



