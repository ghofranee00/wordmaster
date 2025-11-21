import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:word_master/main.dart'; // nécessaire pour HomeNav

class AuthUtils {
  // 🔹 LOGOUT
  static Future<void> logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      // 🔹 Redirection vers LoginPage
      Navigator.pushReplacementNamed(context, '/login');

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Logout failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // 🔹 SNACKBAR SUCCESS
  static void showSuccess(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green),
    );
  }

  // 🔹 SNACKBAR ERROR
  static void showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }
}
