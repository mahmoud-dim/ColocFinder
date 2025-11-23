import '../models/user.dart';
import '../database/database_helper.dart';
import 'api_service.dart';

/// Sync Service for managing data synchronization between backend API and SQFLite.
/// Handles offline-first approach: store locally, sync when online.
class SyncService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final ApiService _apiService = ApiService();

  /// Create user: Save to local DB first, then sync to backend if online
  Future<Map<String, dynamic>> createUser({
    required String name,
    required String email,
    required String password,
  }) async {
    // 1. Save to local database first (offline support)
    final user = User(
      name: name,
      email: email,
      password: password,
    );
    
    final localId = await _dbHelper.insertUser(user);
    user.id = localId;

    // 2. Try to sync with backend (if online)
    try {
      final backendData = await _apiService.createUser(user);
      // Update local user with backend ID if different
      if (backendData.containsKey('id') && backendData['id'] != localId) {
        final updatedUser = user.copyWith(id: backendData['id'] as int);
        await _dbHelper.updateUser(updatedUser);
        return {'success': true, 'message': 'User created and synced', 'user': updatedUser};
      }
      return {'success': true, 'message': 'User created and synced', 'user': user};
    } catch (e) {
      // Backend sync failed, but local save succeeded
      return {
        'success': true,
        'message': 'User created locally (will sync when online)',
        'user': user,
        'syncPending': true,
      };
    }
  }

  /// Login: Try backend first, fallback to local if offline
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    // 1. Try backend login first
    try {
      final backendData = await _apiService.login(email, password);
      if (backendData.containsKey('user')) {
        final userData = backendData['user'] as Map<String, dynamic>;
        final user = User.fromMap(userData);
        
        // Save/update in local DB
        final existingUser = await _dbHelper.getUserByEmailAndPassword(email, password);
        if (existingUser != null) {
          await _dbHelper.updateUser(user);
        } else {
          await _dbHelper.insertUser(user);
        }
        
        return {
          'success': true,
          'message': 'Login successful',
          'user': user,
          'token': backendData['token'],
        };
      }
    } catch (e) {
      // Backend failed, try local database
      final localUser = await _dbHelper.getUserByEmailAndPassword(email, password);
      if (localUser != null) {
        return {
          'success': true,
          'message': 'Login successful (offline mode)',
          'user': localUser,
        };
      }
      return {'success': false, 'message': 'Invalid credentials'};
    }
    
    return {'success': false, 'message': 'Login failed'};
  }

  /// Update user: Update local first, then sync to backend
  Future<Map<String, dynamic>> updateUser(User user) async {
    // 1. Update local database
    await _dbHelper.updateUser(user);

    // 2. Try to sync with backend
    try {
      await _apiService.updateUser(user);
      return {'success': true, 'message': 'User updated and synced'};
    } catch (e) {
      return {
        'success': true,
        'message': 'User updated locally (will sync when online)',
        'syncPending': true,
      };
    }
  }

  /// Delete user: Delete from local and backend
  Future<Map<String, dynamic>> deleteUser(int id) async {
    // 1. Delete from local database
    await _dbHelper.deleteUser(id);

    // 2. Try to delete from backend
    try {
      await _apiService.deleteUser(id);
      return {'success': true, 'message': 'User deleted and synced'};
    } catch (e) {
      return {
        'success': true,
        'message': 'User deleted locally (will sync when online)',
        'syncPending': true,
      };
    }
  }

  /// Get all users: Try backend first, fallback to local
  Future<List<User>> getAllUsers() async {
    try {
      // Try to fetch from backend and sync to local
      final backendUsers = await _apiService.syncUsersFromBackend();
      
      // Update local database with backend data
      for (var user in backendUsers) {
        final existing = await _dbHelper.getUserById(user.id!);
        if (existing != null) {
          await _dbHelper.updateUser(user);
        } else {
          await _dbHelper.insertUser(user);
        }
      }
      
      return backendUsers;
    } catch (e) {
      // Backend failed, return local data
      return await _dbHelper.getAllUsers();
    }
  }

  /// Sync all pending local changes to backend
  /// Call this when device comes back online
  Future<void> syncPendingChanges() async {
    try {
      final localUsers = await _dbHelper.getAllUsers();
      await _apiService.syncUsersToBackend(localUsers);
    } catch (e) {
      print('Error syncing pending changes: $e');
    }
  }

  /// Pull latest data from backend and update local database
  Future<void> pullFromBackend() async {
    try {
      final backendUsers = await _apiService.syncUsersFromBackend();
      
      // Clear and update local database
      final localUsers = await _dbHelper.getAllUsers();
      
      // Update or insert users from backend
      for (var backendUser in backendUsers) {
        final existing = localUsers.firstWhere(
          (u) => u.id == backendUser.id,
          orElse: () => User(id: -1, name: '', email: '', password: ''),
        );
        
        if (existing.id != null && existing.id! > 0) {
          await _dbHelper.updateUser(backendUser);
        } else {
          await _dbHelper.insertUser(backendUser);
        }
      }
    } catch (e) {
      print('Error pulling from backend: $e');
    }
  }
}


