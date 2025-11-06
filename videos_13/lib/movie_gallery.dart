// lib/movie_gallery.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'movie_player.dart';

class MovieGalleryPage extends StatefulWidget {
  const MovieGalleryPage({super.key});

  @override
  State<MovieGalleryPage> createState() => _MovieGalleryPageState();
}

class _MovieGalleryPageState extends State<MovieGalleryPage> {
  List<Map<String, dynamic>> _videos = [];
  bool _isLoading = true;
  String? _error;

  // درست: API از جنگو روی 8000
  static const String apiUrl = 'http://192.168.178.23:8081/api/movies/';

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  Future<void> _fetchVideos() async {
    try {
      setState(() => _isLoading = true);
      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List data = json.decode(utf8.decode(response.bodyBytes));
        setState(() {
          _videos = data.cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      } else {
        throw Exception('خطا در API: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _error = 'خطا در اتصال: $e';
        _isLoading = false;
      });
    }
  }

  String _formatDuration(double seconds) {
    final int mins = seconds ~/ 60;
    final int secs = seconds.toInt() % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('گالری فیلم‌ها'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchVideos,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text('خطا: $_error', textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchVideos,
                        child: const Text('تلاش مجدد'),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // 2 ستون
                    childAspectRatio: 16 / 9,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _videos.length,
                  itemBuilder: (context, index) {
                    final video = _videos[index];
                    final String title = video['title'] ?? 'بدون عنوان';
                    final String? thumbnail = video['thumbnail_url']; // درست: thumbnail_url
                    final double duration = (video['duration'] ?? 0).toDouble();
                    final String hlsUrl = video['hls_url'] ?? '';

                    return Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: hlsUrl.isNotEmpty
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MoviePlayerPage(
                                      hlsUrl: hlsUrl,
                                      title: title,
                                    ),
                                  ),
                                );
                              }
                            : null,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // تامبنیل با کش + خطا
                            thumbnail != null
                                ? Image.network(
                                    thumbnail,
                                    fit: BoxFit.cover,
                                    cacheWidth: 400,
                                    cacheHeight: 225,
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Container(
                                        color: Colors.grey[300],
                                        child: const Center(
                                          child: SizedBox(
                                            width: 30,
                                            height: 30,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          ),
                                        ),
                                      );
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      print('خطا در لود تامبنیل: $thumbnail');
                                      return Container(
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.broken_image, color: Colors.red),
                                      );
                                    },
                                  )
                                : Container(color: Colors.grey[300]),

                            // گرادیان
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black54],
                                ),
                              ),
                            ),

                            // آیکون پخش
                            const Center(
                              child: Icon(
                                Icons.play_circle_fill,
                                size: 56,
                                color: Colors.white70,
                              ),
                            ),

                            // عنوان و مدت
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (duration > 0)
                                      Text(
                                        _formatDuration(duration),
                                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}