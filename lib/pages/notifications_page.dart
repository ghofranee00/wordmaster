import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:word_master/widgets/custom_appbar.dart';

class NotificationsPage extends StatelessWidget {
  final String uid;
  const NotificationsPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Utilisation de CustomAppBar
      appBar: CustomAppBar(title: 'Notifications', uid: uid),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where('userId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final notifications = snapshot.data!.docs;

          if (notifications.isEmpty) {
            return const Center(child: Text('Pas de notifications'));
          }

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notif = notifications[index];
              return ListTile(
                title: Text(notif['title'] ?? ''),
                subtitle: Text(notif['message'] ?? ''),
              );
            },
          );
        },
      ),
    );
  }
}
