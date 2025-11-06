// lib/main.dart

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

// صفحات موجود
import 'statelesswidgets.dart';
import 'statefulwidgets.dart';
import 'navigation_examples.dart';
import 'video_gallery_windows.dart';
import 'video_gallery_url.dart';
import 'converted_video_gallery_url.dart';
import 'big_video_gallery.dart';

// صفحات جدید (HLS استریم)
import 'movie_gallery.dart'; // ← گالری ویدیوهای بزرگ با HLS

void main() {
  // فقط برای ویندوز (media_kit)
  if (!kIsWeb && Platform.isWindows) {
    debugPrint('Initializing MediaKit for Windows');
    MediaKit.ensureInitialized();
  } else {
    debugPrint('Running on ${kIsWeb ? "Web" : Platform.operatingSystem}');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'اپ ویدیو - استریم HLS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.deepPurple,
          accentColor: Colors.deepPurpleAccent,
        ),
        fontFamily: 'Vazir',
        useMaterial3: true,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.deepPurple,
          accentColor: Colors.deepPurpleAccent,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Vazir',
        brightness: Brightness.dark,
        useMaterial3: true,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      themeMode: ThemeMode.system,
      routes: {
        '/': (context) => const HomeScreen(),
        '/stateless': (context) => const StatelessPage(),
        '/stateful': (context) => const StatefulPage(),
        '/profile': (context) => const ProfilePage(),
        '/settings': (context) => const SettingsPage(),
        '/products': (context) => const ProductsPage(),
        '/productDetail': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return ProductDetailPage(
            productName: args?['productName'] ?? 'نامشخص',
            productPrice: args?['productPrice'] ?? 0,
          );
        },
        '/videoGallery': (context) {
          debugPrint('Navigating to /videoGallery');
          try {
            if (!kIsWeb && Platform.isWindows) {
              return const VideoGalleryWindowsPage();
            } else {
              return Scaffold(
                appBar: AppBar(
                  title: const Text('خطا'),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                body: const Center(
                  child: Text('این گالری فقط در ویندوز کار می‌کنه!'),
                ),
              );
            }
          } catch (e) {
            return Scaffold(
              appBar: AppBar(title: const Text('خطا')),
              body: Center(child: Text('خطا: $e')),
            );
          }
        },
        '/videoGalleryUrl': (context) => const VideoGalleryUrlPage(),
        '/convertedVideoGalleryUrl': (context) => const ConvertedVideoGalleryUrlPage(),
        '/bigVideoGallery': (context) => const BigVideoGalleryPage(),
        // روت جدید برای گالری HLS
        '/movieGallery': (context) => const MovieGalleryPage(),
      },
      initialRoute: '/',
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Widget> buttons = [
      _buildButton(context, 'ویجت‌های Stateless', const StatelessPage(), Colors.purple),
      _buildButton(context, 'ویجت‌های Stateful', const StatefulPage(), Colors.blue),
      _buildButton(context, 'پروفایل', const ProfilePage(), Colors.green),
      _buildRouteButton(context, 'تنظیمات', '/settings', Colors.orange),
      _buildRouteButton(context, 'محصولات', '/products', Colors.red),
      _buildRouteButton(context, 'گالری ویندوز', '/videoGallery', Colors.teal),
      _buildRouteButton(context, 'گالری آنلاین', '/videoGalleryUrl', Colors.indigo),
      _buildRouteButton(context, 'گالری 1080p', '/convertedVideoGalleryUrl', Colors.pink),
      _buildRouteButton(context, 'گالری ویدیوهای بزرگ (استریم)', '/bigVideoGallery', Colors.cyan),
      // دکمه جدید برای گالری HLS
      _buildRouteButton(context, 'گالری فیلم‌ها (HLS)', '/movieGallery', Colors.deepOrange),
      const SizedBox(height: 16),
      _buildAdvancedButtons(context),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('منوی اصلی'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(padding: const EdgeInsets.all(16), children: buttons),
      ),
    );
  }

  Widget _buildButton(BuildContext context, String title, Widget page, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ElevatedButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(title, style: const TextStyle(fontSize: 16, color: Colors.white)),
      ),
    );
  }

  Widget _buildRouteButton(BuildContext context, String title, String route, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ElevatedButton(
        onPressed: () => Navigator.pushNamed(context, route),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(title, style: const TextStyle(fontSize: 16, color: Colors.white)),
      ),
    );
  }

  Widget _buildAdvancedButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('پیشرفته:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => _showSelection(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.all(14),
                ),
                child: const Text('انتخاب'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.all(14),
                ),
                child: const Text('جایگزینی'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showSelection(BuildContext context) async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const SelectionPage()));
    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('انتخاب: $result')),
      );
    }
  }
}