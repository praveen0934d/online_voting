import 'dart:convert';

class User {
  final String id;
  final String name;
  final String email;
  final String password;
  final bool isAdmin;
  final List<dynamic> votedElection;
  final String createdAt;
  final String token;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.isAdmin,
    required this.votedElection,
    required this.createdAt,
    required this.token,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "email": email,
      "password": password,
      "isAdmin": isAdmin,
      "votedElection": votedElection,
      "createdAt": createdAt,
      "token": token,
    };
  }

  String toJson() => json.encode(toMap());

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['_id']  ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      isAdmin: map['isAdmin'] == true || map['isAdmin'] == 'true',
      votedElection: List<dynamic>.from(map['votedElection']),
      createdAt: map['createdAt'] ?? '',
      token: map['token'] ?? '',
    );
  }

  factory User.fromJson(String source) =>
      User.fromMap(json.decode(source));
}
