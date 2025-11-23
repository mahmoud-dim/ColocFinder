# ColocFinder - Flutter Mobile App

A Flutter mobile application for finding roommates and managing user accounts. This project demonstrates CRUD operations, business logic, AI features, web service consumption, and local storage using SQFLite.

## 📱 Features

- **User Authentication**: Login and Signup with validation
- **CRUD Operations**: Create, Read, Update, Delete users
- **Business Logic**: Email validation, password strength, unique email checking
- **AI Feature**: Automatic username suggestion based on user's name
- **Web Service Integration**: Fetch users from external API (JSONPlaceholder)
- **Local Storage**: SQFLite database for offline data management
- **Modern UI**: Material Design with Google Fonts (Poppins)

## 🛠️ Tech Stack

- **Framework**: Flutter
- **Database**: SQFLite (local SQLite)
- **HTTP Client**: http package
- **Fonts**: Google Fonts (Poppins)
- **UI Components**: Material Design 3

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.3.0
  path_provider: ^2.1.1
  http: ^1.1.0
  google_fonts: ^6.1.0
  form_field_validator: ^1.1.0
  flutter_signin_button: ^2.0.0
```

## 🚀 Setup Instructions

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio / VS Code with Flutter extensions
- Android Emulator or physical device

### Installation Steps

1. **Clone or extract the project**
   ```bash
   cd ColocFinder
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 📁 Project Structure

```
lib/
├── models/
│   └── user.dart                 # User model class
├── database/
│   └── database_helper.dart      # SQFLite database operations
├── services/
│   └── api_service.dart          # External API integration
├── controllers/
│   └── user_controller.dart      # Business logic and validation
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart     # Login UI
│   │   ├── signup_screen.dart    # Registration UI
│   │   └── reset_password_screen.dart  # Password reset UI
│   ├── home_screen.dart          # Main dashboard
│   ├── users_list_screen.dart    # CRUD operations screen
│   ├── api_users_screen.dart     # External API users display
│   └── edit_profile_screen.dart  # Profile editing
├── widgets/
│   └── custom_text_field.dart    # Reusable text field component
└── main.dart                     # App entry point
```

## 🎯 Key Components

### 1. User Model (`models/user.dart`)
- Represents user entity with id, name, email, password
- Includes `toMap()` and `fromMap()` for database operations

### 2. Database Helper (`database/database_helper.dart`)
- Manages SQFLite database initialization
- CRUD operations: insert, read, update, delete
- Email uniqueness checking

### 3. User Controller (`controllers/user_controller.dart`)
- Business logic validation (email format, password length)
- User authentication
- AI username suggestion feature

### 4. API Service (`services/api_service.dart`)
- Fetches users from JSONPlaceholder API
- Handles HTTP requests and error handling

### 5. Screens
- **Login Screen**: User authentication
- **Signup Screen**: New user registration with AI username suggestion
- **Home Screen**: Dashboard with navigation to all features
- **Users List Screen**: View and manage all users (CRUD)
- **API Users Screen**: Display users from external API
- **Edit Profile Screen**: Update user information

## 🧪 Testing the App

### 1. Create a User
- Navigate to Signup screen
- Fill in name, email, and password
- Observe AI username suggestion
- Submit to create account

### 2. Login
- Use created credentials to login
- Test error handling with wrong password

### 3. View Users
- Access "Manage Users" from home screen
- View all registered users

### 4. Update User
- Click edit icon on any user
- Modify information and save

### 5. Delete User
- Click delete icon on any user
- Confirm deletion

### 6. External API
- Access "External Users" from home screen
- View users fetched from JSONPlaceholder API

### 7. AI Feature
- Access "AI Username Generator" from home screen
- Enter a name and generate username

## 📝 Business Logic Rules

1. **Email Validation**: Must be valid email format
2. **Email Uniqueness**: Each email can only be used once
3. **Password Length**: Minimum 6 characters
4. **Name Validation**: Minimum 2 characters

## 🎨 UI/UX Features

- Modern Material Design 3
- Google Fonts (Poppins) for consistent typography
- Deep purple color scheme
- Rounded corners and smooth animations
- Error and success message displays
- Loading indicators
- Pull-to-refresh functionality

## 🔐 Security Notes

- Passwords are stored in plain text (for demo purposes only)
- In production, use password hashing (bcrypt, etc.)
- Implement proper authentication tokens
- Add network security configurations

## 📱 Platform Support

- ✅ Android
- ✅ iOS (with additional setup)

## 🐛 Troubleshooting

### Database Issues
- Clear app data: `flutter clean` then `flutter pub get`
- Uninstall and reinstall the app

### API Issues
- Check internet connection
- Verify JSONPlaceholder API is accessible
- Check error messages in console

### Build Issues
- Ensure Flutter SDK is up to date: `flutter upgrade`
- Run `flutter doctor` to check for issues
- Clear build cache: `flutter clean`

## 📄 License

This project is created for educational purposes as part of a university assignment.

## 👨‍💻 Author

University Student - ColocFinder Project

---

**Note**: This is a demonstration project. For production use, implement proper security measures, error handling, and testing.




