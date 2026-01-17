enum UserRole {
  admin,
  user,
}

class User {
  int? id;
  String username;
  UserRole role;

  User({
    this.id,
    required this.username,
    required this.role,
  });

  // Check if user is admin
  bool isAdmin() {
    return role == UserRole.admin;
  }

  // Factory method to create User from JSON
  factory User.fromJSON(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      role: json['role'] == 'admin' ? UserRole.admin : UserRole.user,
    );
  }

  // Convert User to JSON
  Map<String, dynamic> toJSON() {
    return {
      'id': id,
      'username': username,
      'role': role == UserRole.admin ? 'admin' : 'user',
    };
  }

  // Helper to get role as string
  String getRoleString() {
    return role == UserRole.admin ? 'admin' : 'user';
  }
}
