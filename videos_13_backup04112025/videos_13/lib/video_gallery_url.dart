// lib/video_gallery_url.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;
import 'package:chewie/chewie.dart';

class VideoGalleryUrlPage extends StatefulWidget {
  const VideoGalleryUrlPage({super.key});

  @override
  State<VideoGalleryUrlPage> createState() => _VideoGalleryUrlPageState();
}

class _VideoGalleryUrlPageState extends State<VideoGalleryUrlPage> {
  List<Map<String, dynamic>> _videos = [];
  bool _isLoading = true;
  String? _error;

  static const String apiBaseUrl = 'http://192.168.178.23:8000';
  static const String apiUrl = '$apiBaseUrl/api/videos-list/';
  static const String videoPlaybackIp = 'http://192.168.178.23:8000';
  static const String placeholderImage = '$videoPlaybackIp/static/images/placeholder.jpg';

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
        
        final List<Map<String, dynamic>> processedVideos = data
            .where((v) => (v as Map<String, dynamic>)['video_file'] != null)
            .map((v) {
          final map = v as Map<String, dynamic>;
          
          // فایل ویدیو اصلی
          String? videoUrl = map['video_file'] as String?;
          if (videoUrl != null) {
            if (!videoUrl.startsWith('http')) {
              videoUrl = '$videoPlaybackIp$videoUrl';
            }
            map['video_file_for_player'] = videoUrl;
          } else {
            map['video_file_for_player'] = '';
          }

          // تامبنیل اصلی
          String? thumbnailUrl = map['thumbnail'] as String?;
          if (thumbnailUrl != null && !thumbnailUrl.startsWith('http')) {
            map['thumbnail'] = '$videoPlaybackIp$thumbnailUrl';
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
                            final thumbnailUrl = video['thumbnail'] as String? ?? placeholderImage;
                            final title = video['title'] as String;
                            final videoUrl = video['video_file_for_player'] as String;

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
                                          return Container(
                                            color: Colors.grey[300],
                                            child: const Icon(
                                              Icons.movie_outlined,
                                              color: Colors.grey,
                                              size: 48,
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
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [
                                            Colors.black.withOpacity(0.7),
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
                                    Positioned(
                                      bottom: 8,
                                      right: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.6),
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
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isInitialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      setState(() {
        _error = null;
        _isInitialized = false;
      });

      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: true,
        looping: false,
        fullScreenByDefault: false,
        errorBuilder: (context, errorMessage) {
          return Center(child: Text(errorMessage, style: const TextStyle(color: Colors.white)));
        },
      );

      setState(() {
        _isInitialized = true;
      });
    } catch (e, stackTrace) {
      debugPrint('Error initializing video player: $e');
      debugPrint('Stack: $stackTrace');
      debugPrint('URL: ${widget.videoUrl}');

      if (mounted) {
        setState(() {
          _error = 'خطا در بارگذاری ویدیو: ${e.toString()}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _isInitialized
          ? AppBar(
              title: Text(widget.title, style: const TextStyle(color: Colors.white)),
              backgroundColor: Colors.black87,
              foregroundColor: Colors.white,
              iconTheme: const IconThemeData(color: Colors.white),
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            )
          : null,
      body: _error != null
          ? Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 64),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _initializePlayer,
                      icon: const Icon(Icons.refresh),
                      label: const Text('تلاش مجدد'),
                    ),
                  ],
                ),
              ),
            )
          : !_isInitialized
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 16),
                      Text('در حال بارگذاری ویدیو...', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Chewie(controller: _chewieController!),
                      ),
                    ),
                    if (!_chewieController!.isFullScreen)
                      Container(
                        color: Colors.black87,
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  ValueListenableBuilder(
                                    valueListenable: _videoPlayerController,
                                    builder: (context, value, child) {
                                      return Text(
                                        '${_formatDuration(value.position)} / '
                                        '${_formatDuration(value.duration ?? Duration.zero)}',
                                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.info_outline, color: Colors.white),
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return hours == '00' ? '$minutes:$seconds' : '$hours:$minutes:$seconds';
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }
}