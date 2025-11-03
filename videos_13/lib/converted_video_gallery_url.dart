// lib/converted_video_gallery_url.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;
import 'package:chewie/chewie.dart';

// پلیر را از فایل اصلی ایمپورت می‌کنیم
// (فرض: video_gallery_url.dart در همان پوشه است)
import 'video_gallery_url.dart';

class ConvertedVideoGalleryUrlPage extends StatefulWidget {
  const ConvertedVideoGalleryUrlPage({super.key});

  @override
  State<ConvertedVideoGalleryUrlPage> createState() => _ConvertedVideoGalleryUrlPageState();
}

class _ConvertedVideoGalleryUrlPageState extends State<ConvertedVideoGalleryUrlPage> {
  List<Map<String, dynamic>> _videos = [];
  bool _isLoading = true;
  String? _error;

  // آدرس‌های ثابت
  static const String apiBaseUrl = 'http://192.168.178.23:8000';
  static const String apiUrl = '$apiBaseUrl/api/videos/';
  static const String videoPlaybackIp = 'http://192.168.178.23:8000';

  // تصویر پیش‌فرض — بهتره در پروژه داشته باشی
  static const String placeholderImage = '$apiBaseUrl/static/images/placeholder.png';

  @override
  void initState() {
    super.initState();
    _fetchConvertedVideos();
  }

  Future<void> _fetchConvertedVideos() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final response = await http.get(Uri.parse(apiUrl)).timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));

        final List<Map<String, dynamic>> processedVideos = data
          .map((v) => v as Map<String, dynamic>)
          .map((v) {
          final map = Map<String, dynamic>.from(v);
  
  // URL کامل از سریالایزر میاد — بدون تغییر!
            map['video_file_for_player'] = map['video_url'] as String;
  
            return map;
          }).toList();

        setState(() {
          _videos = processedVideos;
          _isLoading = false;
        });
      } else {
        throw Exception('خطا در دریافت ویدیوها: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching converted videos: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final Orientation orientation = MediaQuery.of(context).orientation;

    final int crossAxisCount = screenWidth < 600
        ? (orientation == Orientation.landscape ? 2 : 1)
        : screenWidth < 1200
            ? 3
            : 4;

    final double childAspectRatio = screenWidth < 600
        ? (orientation == Orientation.landscape ? 4 / 3 : 16 / 9)
        : screenWidth < 1200
            ? 4 / 3
            : 16 / 10;

    return Scaffold(
      appBar: AppBar(
        title: const Text('گالری ویدیوهای 1080p'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchConvertedVideos,
            tooltip: 'بروزرسانی',
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: _isLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('در حال دریافت ویدیوهای تبدیل‌شده...'),
                  ],
                ),
              )
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 48),
                        const SizedBox(height: 16),
                        Text('خطا: $_error'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _fetchConvertedVideos,
                          child: const Text('تلاش مجدد'),
                        ),
                      ],
                    ),
                  )
                : _videos.isEmpty
                    ? const Center(
                        child: Text('هیچ ویدیوی تبدیل‌شده‌ای در سرور وجود ندارد.'),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchConvertedVideos,
                        child: GridView.builder(
                          padding: EdgeInsets.all(screenWidth * 0.02),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: screenWidth * 0.02,
                            mainAxisSpacing: screenWidth * 0.02,
                            childAspectRatio: childAspectRatio,
                          ),
                          itemCount: _videos.length,
                          itemBuilder: (context, index) {
                            final video = _videos[index];
                            final String thumbnailUrl = video['thumbnail'] as String? ?? placeholderImage;
                            final String title = video['title'] as String? ?? 'بدون عنوان';

                            return GestureDetector(
                              onTap: () {
                                final String videoUrl = video['video_file_for_player'] as String;
                                if (videoUrl.isEmpty) return;

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => VideoPlayerUrlPage(
                                      videoUrl: videoUrl,
                                      title: title,
                                    ),
                                  ),
                                );
                              },
                              child: Card(
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        thumbnailUrl,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.grey[300],
                                            child: const Center(
                                              child: Icon(
                                                Icons.movie_outlined,
                                                color: Colors.grey,
                                                size: 48,
                                              ),
                                            ),
                                          );
                                        },
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) return child;
                                          return const Center(
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          );
                                        },
                                      ),
                                    ),
                                    // آیکن پخش
                                    Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [
                                            Colors.black54,
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.play_circle_outline,
                                        color: Colors.white,
                                        size: 48,
                                      ),
                                    ),
                                    // عنوان
                                    Positioned(
                                      bottom: 8,
                                      left: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.7),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
      ),
    );
  }
}