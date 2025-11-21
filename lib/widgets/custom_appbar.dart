import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:word_master/pages/logout.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String ? uid ; // ID de l'utilisateur

  const CustomAppBar({super.key, required this.title, required this.uid});

  @override
  Widget build(BuildContext context) {
    final userId = uid ?? FirebaseAuth.instance.currentUser?.uid ?? '';

    return AppBar(
      title: Text(title),
      backgroundColor: Colors.green,
      centerTitle: true,
      actions: [
        // Icône notification
        IconButton(
          onPressed: () {
            // Action quand on clique sur la notif
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Pas encore de notifications')),
            );
          },
          icon: const Icon(Icons.notifications, color: Colors.white),
        ),
        // Icône logout
        IconButton(
          onPressed: () => AuthUtils.logout(context),
          icon: const Icon(Icons.logout, color: Colors.white),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
