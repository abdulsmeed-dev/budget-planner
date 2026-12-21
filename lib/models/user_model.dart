/// Represents a registered local user stored in SQLite.
class UserModel {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email.toLowerCase().trim(),
      'password_hash': passwordHash,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      passwordHash: map['password_hash'] as String,
    );
  }
}

