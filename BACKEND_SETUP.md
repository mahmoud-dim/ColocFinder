# Backend API Integration Guide

This document explains how to configure and use your backend API with ColocFinder.

## 📋 Configuration

### 1. Update API Base URL

Edit `lib/services/api_service.dart` and replace the base URL:

```dart
static const String baseUrl = 'https://your-backend-api.com/api';
```

Replace `https://your-backend-api.com/api` with your actual backend URL.

### 2. Backend API Endpoints Required

Your backend should provide these endpoints:

#### Authentication
- `POST /auth/login` - User login
  - Request: `{ "email": "user@example.com", "password": "password123" }`
  - Response: `{ "user": {...}, "token": "jwt_token_here" }`

#### Users
- `GET /users` - Get all users
  - Response: `[{ "id": 1, "name": "...", "email": "...", "password": "..." }, ...]`

- `GET /users/:id` - Get user by ID
  - Response: `{ "id": 1, "name": "...", "email": "...", "password": "..." }`

- `POST /users` - Create new user
  - Request: `{ "name": "...", "email": "...", "password": "..." }`
  - Response: `{ "id": 1, "name": "...", "email": "...", "password": "..." }`

- `PUT /users/:id` - Update user
  - Request: `{ "name": "...", "email": "...", "password": "..." }`
  - Response: `{ "id": 1, "name": "...", "email": "...", "password": "..." }`

- `DELETE /users/:id` - Delete user
  - Response: `204 No Content` or `200 OK`

## 🔐 Authentication

If your API uses JWT tokens:

1. The token is automatically stored after login
2. It's sent in the `Authorization` header: `Bearer <token>`
3. Set token manually if needed:
   ```dart
   final apiService = ApiService();
   apiService.setAuthToken('your_jwt_token');
   ```

## 🔄 How Sync Works

### Offline-First Architecture

1. **Create User**: 
   - Saves to SQFLite first (works offline)
   - Tries to sync to backend (if online)
   - If offline, syncs later when online

2. **Update User**:
   - Updates local database immediately
   - Syncs to backend when online

3. **Delete User**:
   - Deletes from local database
   - Syncs deletion to backend when online

4. **Get Users**:
   - Tries backend first (if online)
   - Falls back to local database (if offline)
   - Syncs backend data to local when successful

### Manual Sync

```dart
final syncService = SyncService();

// Sync pending local changes to backend
await syncService.syncPendingChanges();

// Pull latest data from backend
await syncService.pullFromBackend();
```

## 📱 Usage Example

### Using SyncService (Recommended)

```dart
import 'package:colocfinder/services/sync_service.dart';

final syncService = SyncService();

// Create user (works offline)
final result = await syncService.createUser(
  name: 'John Doe',
  email: 'john@example.com',
  password: 'password123',
);

// Login (tries backend, falls back to local)
final loginResult = await syncService.login(
  email: 'john@example.com',
  password: 'password123',
);

// Get all users (tries backend, falls back to local)
final users = await syncService.getAllUsers();
```

### Using ApiService Directly

```dart
import 'package:colocfinder/services/api_service.dart';

final apiService = ApiService();

// Direct backend calls (requires internet)
final users = await apiService.fetchUsers();
final user = await apiService.fetchUserById(1);
```

## 🗄️ Database Schema

The local SQFLite database uses this schema:

```sql
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL
)
```

## 🔧 Customization

### Change API Response Format

If your backend returns data in a different format, update the parsing in:
- `lib/services/api_service.dart` - API response parsing
- `lib/services/sync_service.dart` - Data transformation

### Add More Endpoints

Add new methods to `ApiService`:

```dart
Future<Map<String, dynamic>> yourCustomEndpoint() async {
  final response = await http.get(
    Uri.parse('$baseUrl/your-endpoint'),
    headers: _headers,
  );
  return json.decode(response.body);
}
```

## 🚨 Error Handling

The sync service handles errors gracefully:
- Network errors: Falls back to local database
- Backend errors: Logs error, continues with local data
- Sync failures: Marks as pending, retries later

## 📝 Notes

- **Offline Support**: All operations work offline using SQFLite
- **Auto-Sync**: Data syncs automatically when online
- **Manual Sync**: Use `syncPendingChanges()` to force sync
- **Token Management**: JWT tokens are handled automatically


