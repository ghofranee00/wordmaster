import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:word_master/widgets/quizzes_widget.dart';
import 'package:word_master/widgets/tools_widget.dart';
import 'firebase_options.dart';
import 'pages/profile_page.dart';
import 'pages/quiz_page.dart';
import 'pages/flashcard_page.dart';
import 'pages/leaderboard_page.dart';
import 'widgets/custom_appbar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomeNav(),
      routes: {
        '/quiz': (context) => const QuizPage(difficulty: "easy"),
        '/flashcards': (context) => const FlashcardPage(),
        '/leaderboard': (context) => const LeaderboardPage(),
      },
    );
  }
}

class HomeNav extends StatefulWidget {
  const HomeNav({super.key});

  @override
  State<HomeNav> createState() => _HomeNavState();
}

class _HomeNavState extends State<HomeNav> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    ProfilePage(),
    QuizzesWidget(),
    ToolsWidget(),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'Quizzes'),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: 'Tools'),
        ],
      ),
    );
  }
}
