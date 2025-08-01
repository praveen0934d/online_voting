import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:online_voting/global_variables.dart';
import 'package:online_voting/models/user.dart';
import 'package:online_voting/screens/home_screen.dart';
import 'package:online_voting/screens/login_screen.dart';
import 'package:online_voting/services/auth_storage.dart';
import 'package:online_voting/services/manage_http_response.dart';
import 'package:online_voting/providers/user_provider.dart';

class AuthController {
  Future<void> signupUsers({
    required context,
    required name,
    required email,
    required password,
  }) async {
    try {
      User user = User(
        id: "",
        name: name,
        email: email,
        password: password,
        isAdmin: false,
        votedElection: [],
        createdAt: "",
        token: "",
      );
      http.Response response = await http.post(
        Uri.parse('$uri/api/signup'),
        body: user.toJson(),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );
      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () {
          showSnackBar(context, "Account has been created for you");
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => LoginScreen()),
          );
        },
      );
    } catch (e) {
      print("Error : $e");
    }
  }

  Future<void> signInUser({
    required BuildContext context,
    required String email,
    required String password,
    required UserProvider userProvider,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$uri/api/signin'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final user = User.fromMap(data);
        await AuthStorage.saveUser(user);
        userProvider.setUser(user);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
        );
      } else {
        final error = json.decode(response.body)['message'];
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
    } catch (e) {
      print('Login Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}
