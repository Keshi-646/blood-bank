import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

// Core

import 'core/repo.dart';
import 'core/theme.dart';

// Screens
import 'login.dart';
import 'register.dart';
import 'profile.dart';
import 'donate_grid.dart';
import 'schedule.dart';
import 'settings.dart';
import 'drawer.dart';
import 'request.dart'; // must contain: class BloodRequestPage extends StatelessWidget

void main() {
  runApp(const BloodBankApp());
}

class BloodBankApp extends StatelessWidget {
  const BloodBankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.I.mode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Blood Bank',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.red,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: mode, // controlled from SettingsPage
          initialRoute: '/login',
          routes: {
            '/login': (_) => LoginDemo(),
            '/register': (_) => const RegisterDemo(),
            '/home': (_) => const HomeScreen(),
            '/profile': (_) => ProfilePage(),
            '/donate': (_) => griddemo(),
            '/schedule': (_) => Scheduledemo(),
            '/settings': (_) => const SettingsPage(),
            '/request': (_) => const BloodRequestPage(),

          },
        );
      },
    );
  }
}

// ------------------ HOME SCREEN ------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  // local assets (ensure they exist & are listed in pubspec.yaml)
  final _assets = <String>[
    'assets/blood1.jpg',
    'assets/blood2.jpg',
    'assets/blood3.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    final user = AppRepo.I.currentUser;

    final pages = <Widget>[
      _buildHomeTab(user?.name ?? 'User'),
      griddemo(),                 // Donate page
      const BloodRequestPage(),   // Requests page
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Blood Bank'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      drawer: const Drawerdemo(),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.volunteer_activism), label: 'Donate'),
          BottomNavigationBarItem(
              icon: Icon(Icons.request_page), label: 'Requests'),
        ],
      ),
    );
  }

  Widget _buildHomeTab(String name) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Text(
              'Welcome, $name 👋',
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red),
            ),
            const SizedBox(height: 15),

            // Carousel with fixed aspect ratio
            CarouselSlider(
              items: _assets.map((path) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.asset(
                      path,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (c, e, s) => Container(
                        color: Colors.red.shade50,
                        alignment: Alignment.center,
                        child: const Text('Image missing',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ),
                  ),
                );
              }).toList(),
              options: CarouselOptions(
                height: 220,// responsive
                autoPlay: true,
                enlargeCenterPage: true,
                autoPlayInterval: const Duration(seconds: 3),
                viewportFraction: 0.9,
              ),
            ),

            const SizedBox(height: 25),
            const Text(
              'Donate Blood, Save Lives ❤️',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w600, color: Colors.red),
            ),
            const SizedBox(height: 10),
            const Text(
              'Every drop counts! Join our mission to make sure no life is lost due to blood shortage.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black87),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => setState(() => _index = 1),
              icon: const Icon(Icons.volunteer_activism),
              label: const Text('Become a Donor'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape:
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
