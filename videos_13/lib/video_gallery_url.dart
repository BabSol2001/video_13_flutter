// lib/video_gallery_url.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;
import 'package:chewie/chewie.dart'; // برای سازگاری نگه داشته شده

class VideoGalleryUrlPage extends StatefulWidget {
  const VideoGalleryUrlPage({super.key});

  @override
  State<VideoGalleryUrlPage> createState() => _VideoGalleryUrlPageState();
}

class _VideoGalleryUrlPageState extends State<VideoGalleryUrlPage> {
  List<Map<String, dynamic>> _videos = [];
  bool _isLoading = true;
  String? _error;

  // 1. آدرس پایه برای ارتباط API (شبیه‌ساز معمولاً 10.0.2.2 را ترجیح می‌دهد)
  static const String apiBaseUrl = 'http://192.168.178.23:8000'; 
  static const String apiUrl = '$apiBaseUrl/api/videos/';

  // 2. آدرس جایگزین برای پخش ویدیو (اغلب نیاز به IP واقعی دارد)
  // ⚠️ مهم: این آدرس را با IP واقعی کامپیوترت (مثلا 192.168.1.10) جایگزین کن!
  static const String videoPlaybackIp = 'http://192.168.178.23:8000';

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
        
        // 💡 منطق کلیدی: جایگزینی آدرس ویدیوها
        final List<Map<String, dynamic>> processedVideos = data.map((v) {
          final map = v as Map<String, dynamic>;
          String? videoUrl = map['video_file'] as String?;
          
          if (videoUrl != null) {
            // ویدیوها را از آدرس 10.0.2.2 به IP واقعی تبدیل می‌کنیم
            map['video_file_for_player'] = videoUrl.replaceFirst(apiBaseUrl, videoPlaybackIp);
          } else {
            map['video_file_for_player'] = '';
          }
          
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
                            // آدرس تامبنیل از API (با 10.0.2.2) می‌آید و درست لود می‌شود
                            final thumbnailUrl = video['thumbnail'] as String? ??
                                '$apiBaseUrl/static/images/placeholder.png';
                            final title = video['title'] as String;

                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => VideoPlayerUrlPage(
                                      // آدرس پخش ویدیو از آدرس جایگزین (IP واقعی) می‌آید
                                      videoUrl: video['video_file_for_player'] as String,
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

// پخش ویدیو با video_player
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
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  String? _error;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      debugPrint('Initializing video: ${widget.videoUrl}');
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
      );

      await _controller.initialize();
      await _controller.setLooping(false);

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _error = null;
          _isPlaying = false;
        });
      }
    } catch (e) {
      debugPrint('Video player error: $e');
      if (mounted) {
        setState(() {
          _error = 'خطا در بارگذاری یا پخش ویدیو. آدرس: ${widget.videoUrl} | خطا: ${e.toString()}';
        });
      }
    }
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        _isPlaying = false;
      } else {
        _controller.play();
        _isPlaying = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('پخش: ${widget.title}'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: Center(
        child: _error != null
            ? SingleChildScrollView(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('خطا: $_error', textAlign: TextAlign.center),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _initializePlayer,
                      child: const Text('تلاش مجدد'),
                    ),
                  ],
                ),
            )
            : !_isInitialized
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('در حال بارگذاری ویدیو...'),
                    ],
                  )
                : Column(
                    children: [
                      // ویدیو
                      AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(_controller),
                            // دکمه Play/Pause وسط ویدیو
                            GestureDetector(
                              onTap: _togglePlayPause,
                              child: AnimatedOpacity(
                                opacity: _isPlaying ? 0.0 : 1.0,
                                duration: const Duration(milliseconds: 300),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  child: Icon(
                                    _isPlaying ? Icons.pause : Icons.play_arrow,
                                    color: Colors.white,
                                    size: 48,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // نوار پیشرفت
                      Container(
                        color: Colors.black87,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: VideoProgressIndicator(
                          _controller,
                          allowScrubbing: true,
                          colors: VideoProgressColors(
                            playedColor: Theme.of(context).colorScheme.primary,
                            bufferedColor: Colors.white30,
                            backgroundColor: Colors.white10,
                          ),
                        ),
                      ),
                      // کنترل‌ها
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Theme.of(context).colorScheme.primary,
                                size: 36,
                              ),
                              onPressed: _togglePlayPause,
                            ),
                            const SizedBox(width: 20),
                            IconButton(
                              icon: const Icon(Icons.replay_10, size: 32),
                              onPressed: () {
                                final pos = _controller.value.position;
                                _controller.seekTo(pos - const Duration(seconds: 10));
                              },
                            ),
                            const SizedBox(width: 20),
                            IconButton(
                              icon: const Icon(Icons.forward_10, size: 32),
                              onPressed: () {
                                final pos = _controller.value.position;
                                _controller.seekTo(pos + const Duration(seconds: 10));
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}