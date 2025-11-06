// lib/video_gallery_url.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:http/http.dart' as http;

class VideoGalleryUrlPage extends StatefulWidget {
  const VideoGalleryUrlPage({super.key});

  @override
  State<VideoGalleryUrlPage> createState() => _VideoGalleryUrlPageState();
}

class _VideoGalleryUrlPageState extends State<VideoGalleryUrlPage> {
  List<Map<String, dynamic>> _videos = [];
  bool _isLoading = true;
  String? _error;

  // آدرس بک‌اند (برای امولاتور اندروید از 10.0.2.2 استفاده کن)
  static const String baseUrl = 'http:// 192.168.178.23:8000'; // یا 'http://127.0.0.1:8000' برای وب
  static const String apiUrl = '$baseUrl/api/videos/';

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  Future<void> _fetchVideos() async {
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
        setState(() {
          _videos = data.map((v) => v as Map<String, dynamic>).toList();
          _isLoading = false;
        });
      } else {
        throw Exception('خطا در دریافت ویدیوها: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching videos: $e');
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
        title: const Text('گالری ویدیوهای آنلاین'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchVideos,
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
                    Text('در حال دریافت ویدیوها از سرور...'),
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
                          onPressed: _fetchVideos,
                          child: const Text('تلاش مجدد'),
                        ),
                      ],
                    ),
                  )
                : _videos.isEmpty
                    ? const Center(
                        child: Text('هیچ ویدیویی در سرور وجود ندارد.'),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchVideos,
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
                            final videoUrl = video['video_file'] as String;
                            final thumbnailUrl = video['thumbnail'] as String? ??
                                '$baseUrl/static/images/placeholder.png';
                            final title = video['title'] as String;

                            return GestureDetector(
                              onTap: () {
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
                                          return Image.asset(
                                            'assets/images/placeholder.png',
                                            fit: BoxFit.cover,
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
                                    Icon(
                                      Icons.play_circle_outline,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withOpacity(0.7),
                                      size: 48,
                                    ),
                                    Positioned(
                                      bottom: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .surface
                                              .withOpacity(0.6),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          title,
                                          style: TextStyle(
                                            color: Theme.of(context).colorScheme.onSurface,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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

// lib/video_gallery_url.dart (ادامه کد، از ابتدای کلاس VideoPlayerUrlPage جایگزین شود)

// --- کلاس موقت برای تست دانلود ---

class VideoPlayerUrlPage extends StatefulWidget {
  final String videoUrl;
  final String title;

  const VideoPlayerUrlPage({
    super.key,
    required this.videoUrl,
    required this.title,
  });

  @override
  State<VideoPlayerUrlPage> createState() => _VideoPlayerUrlPageState();
}

class _VideoPlayerUrlPageState extends State<VideoPlayerUrlPage> {
  bool _isDownloading = true;
  String? _error;
  int _downloadedBytes = 0;
  int _totalBytes = 0;

  @override
  void initState() {
    super.initState();
    _downloadVideo();
  }

  Future<void> _downloadVideo() async {
    try {
      setState(() {
        _isDownloading = true;
        _error = null;
        _downloadedBytes = 0;
        _totalBytes = 0;
      });

      final uri = Uri.parse(widget.videoUrl);
      final request = http.Request('GET', uri);
      final response = await request.send();

      if (response.statusCode == 200) {
        // دریافت اندازه کلی فایل
        _totalBytes = response.contentLength ?? 0;
        
        // خواندن بایت‌ها برای شبیه‌سازی دانلود
        await for (var chunk in response.stream) {
          _downloadedBytes += chunk.length;
          // برای آپدیت UI درصد دانلود
          setState(() {}); 
        }

        // اگر تا اینجا برسد یعنی دانلود موفقیت آمیز است
        setState(() {
          _isDownloading = false;
          _error = null;
        });
      } else {
        throw Exception('خطا در دانلود (کد): ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Video download error: $e');
      if (mounted) {
        setState(() {
          _error = 'خطای اتصال یا زمان: ${e.toString()}';
          _isDownloading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String downloadStatus;
    if (_totalBytes > 0) {
      final percentage = (_downloadedBytes / _totalBytes * 100).toStringAsFixed(1);
      downloadStatus = 'دریافت شده: ${_downloadedBytes ~/ 1024} کیلوبایت از ${_totalBytes ~/ 1024} کیلوبایت ($percentage%)';
    } else if (_downloadedBytes > 0) {
      downloadStatus = 'در حال دریافت... (${_downloadedBytes ~/ 1024} کیلوبایت)';
    } else {
      downloadStatus = 'در حال آغاز دانلود...';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'تست دانلود: ${widget.title}',
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: _isDownloading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(downloadStatus),
                  const SizedBox(height: 8),
                  // نمایش نوار پیشرفت
                  if (_totalBytes > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: LinearProgressIndicator(
                        value: _downloadedBytes / _totalBytes,
                        backgroundColor: Colors.grey[300],
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  const SizedBox(height: 16),
                  const Text('این مرحله فقط برای تست اتصال است.'),
                ],
              )
            : _error != null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text('خطا در دانلود ویدیو: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _downloadVideo,
                        child: const Text('تلاش مجدد'),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 48),
                      const SizedBox(height: 16),
                      const Text(
                        '✅ اتصال به فایل ویدیو موفقیت آمیز است.',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text('فایل با موفقیت دانلود شد: ${_totalBytes ~/ 1024} کیلوبایت'),
                      const SizedBox(height: 16),
                      const Text(
                          'مشکل شما در پکیج video_player/chewie است، نه در آدرس‌دهی.'),
                    ],
                  ),
      ),
    );
  }

  @override
  void dispose() {
    // نیازی به Dispose کنترلر نیست
    super.dispose();
  }
}