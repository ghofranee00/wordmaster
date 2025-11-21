import 'package:flutter/material.dart';
import 'package:word_master/pages/logout.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:word_master/pages/notifications_page.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const CustomAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return AppBar(
      title: Text(title),
      backgroundColor: Colors.green,
      centerTitle: true,
      actions: [
        // 🔔 Icône Notification
        IconButton(
          onPressed: () async {
            // Récupérer les notifications Firestore
            final snapshot = await FirebaseFirestore.instance
                .collection('notifications')
                .where('userId', isEqualTo: uid)
                .get();

            // Si aucune notification
            if (snapshot.docs.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Pas de notifications")),
              );
              return;
            }

            // 👉 Sinon ouvrir la page Notifications
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NotificationsPage(uid: uid),
              ),
            );
          },
          icon: const Icon(Icons.notifications, color: Colors.white),
        ),

        // 🔐 Icône Logout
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
