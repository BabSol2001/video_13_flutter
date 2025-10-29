// lib/main.dart

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'statelesswidgets.dart';
import 'statefulwidgets.dart';
import 'navigation_examples.dart';
import 'video_gallery_windows.dart';
import 'video_gallery_url.dart';

void main() {
  // مقداردهی اولیه media_kit برای ویندوز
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
      title: 'نمونه Navigation در فلاتر',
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
          debugPrint('Navigating to /videoGallery on platform: ${kIsWeb ? "Web" : Platform.operatingSystem}');
          try {
            if (!kIsWeb && Platform.isWindows) {
              return const VideoGalleryWindowsPage();
            } else {
              debugPrint('Video gallery not supported on this platform');
              return Scaffold(
                appBar: AppBar(
                  title: const Text('خطا'),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                body: Center(
                  child: Text(
                    'گالری ویدیوها در این پلتفرم (وب یا غیرویندوز) پشتیبانی نمی‌شود.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                    textDirection: TextDirection.rtl,
                  ),
                ),
              );
            }
          } catch (e) {
            debugPrint('Error loading video gallery: $e');
            return Scaffold(
              appBar: AppBar(
                title: const Text('خطا'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              body: Center(
                child: Text(
                  'خطا در بارگذاری گالری ویدیوها: $e',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                  textDirection: TextDirection.rtl,
                ),
              ),
            );
          }
        },
        '/videoGalleryUrl': (context) {
          debugPrint('Navigating to /videoGalleryUrl on platform: ${kIsWeb ? "Web" : Platform.operatingSystem}');
          try {
            return const VideoGalleryUrlPage();
          } catch (e) {
            debugPrint('Error loading URL video gallery: $e');
            return Scaffold(
              appBar: AppBar(
                title: const Text('خطا'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              body: Center(
                child: Text(
                  'خطا در بارگذاری گالری ویدیوهای URL: $e',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                  textDirection: TextDirection.rtl,
                ),
              ),
            );
          }
        },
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
    // لیست ویجت‌های مشترک برای جلوگیری از تکرار کد
    final List<Widget> navigationWidgets = [
      _buildNavigationButton(
        context,
        'ویجت‌های Stateless',
        const StatelessPage(),
        Theme.of(context).colorScheme.primary,
      ),
      _buildNavigationButton(
        context,
        'ویجت‌های Stateful',
        const StatefulPage(),
        Theme.of(context).colorScheme.secondary,
      ),
      _buildNavigationButton(
        context,
        'صفحه پروفایل (Push ساده)',
        const ProfilePage(),
        Colors.green,
      ),
      _buildNamedRouteButton(
        context,
        'تنظیمات (Named Route)',
        '/settings',
        Colors.orange,
      ),
      _buildNamedRouteButton(
        context,
        'محصولات (With Data)',
        '/products',
        Colors.red,
      ),
      _buildNamedRouteButton(
        context,
        'گالری ویدیوها',
        '/videoGallery',
        Theme.of(context).colorScheme.primaryContainer,
      ),
      _buildNamedRouteButton(
        context,
        'گالری ویدیوهای URL',
        '/videoGalleryUrl',
        Theme.of(context).colorScheme.tertiary,
      ),
      _buildAdvancedNavigationButton(context),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('نمونه Navigation در فلاتر'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Breakpoint: اگر عرض صفحه بیشتر از 600 پیکسل بود
            final isLargeScreen = constraints.maxWidth > 600;
            return isLargeScreen
                ? GridView.builder(
                    padding: EdgeInsets.all(constraints.maxWidth * 0.02),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 6,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: navigationWidgets.length,
                    itemBuilder: (context, index) {
                      return navigationWidgets[index];
                    },
                  )
                : ListView(
                    padding: EdgeInsets.all(constraints.maxWidth * 0.02),
                    children: [
                      Text(
                        'انواع مختلف Navigation',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 20),
                      ...navigationWidgets,
                    ],
                  );
          },
        ),
      ),
    );
  }

  Widget _buildNavigationButton(
      BuildContext context, String title, Widget page, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      child: ElevatedButton(
        onPressed: () {
          debugPrint('Navigating to $title');
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => page),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(title),
      ),
    );
  }

  Widget _buildNamedRouteButton(
      BuildContext context, String title, String route, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      child: ElevatedButton(
        onPressed: () {
          debugPrint('Navigating to named route: $route');
          Navigator.pushNamed(context, route);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(title),
      ),
    );
  }

  Widget _buildAdvancedNavigationButton(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Navigation پیشرفته:',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  _showSelectionPage(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  foregroundColor: Theme.of(context).colorScheme.onSecondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('انتخاب (با نتیجه)'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  debugPrint('Replacing with SettingsPage');
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const SettingsPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.tertiary,
                  foregroundColor: Theme.of(context).colorScheme.onTertiary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('جایگزینی صفحه'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showSelectionPage(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SelectionPage(),
      ),
    );

    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('شما انتخاب کردید: $result'),
          duration: const Duration(seconds: 2),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }
}