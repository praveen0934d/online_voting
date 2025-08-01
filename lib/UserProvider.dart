import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  String? _userId;
  String? _role;

  String? get userId => _userId;
  String? get role => _role;
  bool get isLoggedIn => _userId != null;

  void login(String id, String role) {
    _userId = id;
    _role = role;
    notifyListeners();
  }

  void logout() {
    _userId = null;
    _role = null;
    notifyListeners();
  }
}
