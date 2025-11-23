/// User model class representing a user entity in the ColocFinder app.
/// Contains user information: id, name, email, and password.
/// Provides methods to convert between Dart object and Map for SQFLite operations.
class User {
  int? id;
  String name;
  String email;
  String password;

  /// Constructor for User model
  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
  });

  /// Convert User object to Map for database insertion/update
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
    };
  }

  /// Create User object from Map (database result)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
    );
  }

  /// Create a copy of User with updated fields
  User copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }

  @override
  String toString() {
    return 'User{id: $id, name: $name, email: $email}';
  }
}



