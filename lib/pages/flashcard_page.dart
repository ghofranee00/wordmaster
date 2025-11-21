// lib/pages/flashcard_page.dart
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../services/language_api.dart';
import '../widgets/custom_appbar.dart';
import '../services/notification_service.dart'; // Android/iOS notifications
import 'dart:html' as html; // pour notifications Web

class FlashcardPage extends StatefulWidget {
  const FlashcardPage({super.key});

  @override
  State<FlashcardPage> createState() => _FlashcardPageState();
}

class _FlashcardPageState extends State<FlashcardPage> {
  List<dynamic> cards = [];
  bool isLoading = true;
  int index = 0;
  final FlutterTts tts = FlutterTts();
  String langCode = 'en';
  String uid = '';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) uid = user.uid;

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (userDoc.exists && userDoc.data()?['language'] != null) {
      langCode = userDoc.data()!['language'];
    }

    final fetched = await LanguageApi.getWords(langCode);
    setState(() {
      cards = fetched;
      isLoading = false;
      index = 0;
    });
  }

  Future<void> _speak(String text) async {
    await tts.setLanguage("en-US"); // changer selon langCode si besoin
    await tts.speak(text);
  }

  // 🔹 Marquer comme appris
  Future<void> _markLearned() async {
    if (uid.isEmpty) return;
    final card = cards[index];
    await FirebaseFirestore.instance.collection('users').doc(uid)
        .collection('learned').doc(card['word']).set({
      'word': card['word'],
      'translation': card['translation'],
      'learnedAt': FieldValue.serverTimestamp()
    });

    // Retirer de "à réviser" si existait
    await FirebaseFirestore.instance.collection('users').doc(uid)
        .collection('to_review').doc(card['word']).delete();

    _showNotification("Appris : ${card['word']}");
  }

  // 🔹 Marquer comme à réviser
  Future<void> _markToReview() async {
    if (uid.isEmpty) return;
    final card = cards[index];
    await FirebaseFirestore.instance.collection('users').doc(uid)
        .collection('to_review').doc(card['word']).set({
      'word': card['word'],
      'translation': card['translation'],
      'addedAt': FieldValue.serverTimestamp()
    });

    _showNotification("À réviser : ${card['word']}");
  }

  // 🔹 Notification Android/iOS + Web
  void _showNotification(String message) {
    if (kIsWeb) {
      if (html.Notification.supported) {
        html.Notification.requestPermission().then((perm) {
          if (perm == "granted") {
            html.Notification("WordMaster", body: message);
          }
        });
      }
    } else {
      NotificationService.showNotification("WordMaster", message);
    }
  }

  // 🔹 Génération automatique de cartes IA (basée sur erreurs)
 /* Future<void> generateAICards() async {
    final wrongSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('to_review')
        .get();

    for (var doc in wrongSnapshot.docs) {
      final word = doc['word'];
      final newCard = {
        'word': '$word variant',
        'translation': doc['translation'],
        'example': 'Exemple généré automatiquement pour $word',
        'image': '',
      };
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('ai_generated')
          .doc(newCard['word'])
          .set(newCard);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Cartes IA générées avec succès !")),
    );
  }
*/
  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (cards.isEmpty) return Scaffold(body: const Center(child: Text("No cards")));

    final c = cards[index];

    return Scaffold(
      appBar: const CustomAppBar(title: "Revision Cards"),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Card(
                child: Column(
                  children: [
                    if (c['image'] != null && c['image'].toString().isNotEmpty)
                      Image.network(c['image'], height: 220, width: double.infinity, fit: BoxFit.cover)
                    else
                      Container(height: 220, color: const Color(0xFFF1F5F9), child: const Center(child: Icon(Icons.image, size: 80))),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c['word'].toString(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(c['translation'].toString(), style: const TextStyle(fontSize: 18)),
                          const SizedBox(height: 12),
                          Text("Example: ${c['example'] ?? ''}"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: () => setState(() => index = (index - 1 + cards.length) % cards.length), child: const Text("Prev"))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () => _speak(c['word'].toString()), child: const Text("Play"))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () async {
                  await _markLearned();
                  setState(() => index = (index + 1) % cards.length);
                }, child: const Text("Mark Learned"))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () async {
                  await _markToReview();
                  setState(() => index = (index + 1) % cards.length);
                }, child: const Text("À réviser"))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () => setState(() => index = (index + 1) % cards.length), child: const Text("Next"))),
              ],
            ),
            const SizedBox(height: 10),
           // ElevatedButton(onPressed: generateAICards, child: const Text("Générer cartes IA")),
          ],
        ),
      ),
    );
  }
}
