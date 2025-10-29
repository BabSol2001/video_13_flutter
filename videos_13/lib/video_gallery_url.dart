// lib/video_gallery_url.dart

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

// لیست ویدیوهای آنلاین و تامبنیل‌های مربوطه
const List<Map<String, String>> videoUrls = [
  {
    'url': 'https://www.pexels.com/download/video/152085/',
    'thumbnail': 'assets/thumbnails/video1.png',
    'title': 'ویدیو 1 (آنلاین)',
  },
  {
    'url': 'https://www.pexels.com/download/video/185947/',
    'thumbnail': 'assets/thumbnails/video2.png',
    'title': 'ویدیو 2 (آنلاین)',
  },
  {
    'url': 'https://www.pexels.com/download/video/212404/',
    'thumbnail': 'assets/thumbnails/video3.png',
    'title': 'ویدیو 3 (آنلاین)',
  },
];

class VideoGalleryUrlPage extends StatefulWidget {
  const VideoGalleryUrlPage({super.key});

  @override
  State<VideoGalleryUrlPage> createState() => _VideoGalleryUrlPageState();
}

class _VideoGalleryUrlPageState extends State<VideoGalleryUrlPage> {
  final Map<String, String> _thumbnails = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadThumbnails();
  }

  // تابع برای بارگذاری مسیرهای تامبنیل‌ها از assets/thumbnails
  Future<void> _loadThumbnails() async {
    debugPrint('Starting _loadThumbnails for URL videos');
    if (videoUrls.isEmpty) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    for (final video in videoUrls) {
      if (!mounted) return;
      final url = video['url']!;
      final thumbnailPath = video['thumbnail']!;
      try {
        debugPrint('Loading thumbnail for $url: $thumbnailPath');
        // بررسی وجود فایل تامبنیل در assets
        await DefaultAssetBundle.of(context).load(thumbnailPath).catchError((e) {
          debugPrint('Thumbnail not found for $url: $e');
          throw e;
        });
        setState(() {
          _thumbnails[url] = thumbnailPath;
        });
      } catch (e) {
        debugPrint('Error loading thumbnail for $url: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('خطا در بارگذاری تصویر پیش‌نمایش برای ${video['title']}'),
              duration: const Duration(seconds: 3),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
          setState(() {
            _thumbnails[url] = 'assets/images/placeholder.png';
          });
        }
      }
      // تأخیر برای کاهش فشار روی UI thread
      await Future.delayed(const Duration(milliseconds: 100));
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // دریافت عرض صفحه و جهت‌گیری
    final double screenWidth = MediaQuery.of(context).size.width;
    final Orientation orientation = MediaQuery.of(context).orientation;

    // محاسبه تعداد ستون‌ها بر اساس عرض صفحه
    final int crossAxisCount = screenWidth < 600
        ? (orientation == Orientation.landscape ? 2 : 1)
        : screenWidth < 1200
            ? 3
            : 4;

    // تنظیم نسبت ابعاد (عرض به ارتفاع) برای کارت‌ها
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
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'در حال بارگذاری تصاویر پیش‌نمایش...',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              )
            : videoUrls.isEmpty
                ? Center(
                    child: Text(
                      'هیچ ویدیویی برای نمایش وجود ندارد.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : GridView.builder(
                    padding: EdgeInsets.all(screenWidth * 0.02),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: screenWidth * 0.02,
                      mainAxisSpacing: screenWidth * 0.02,
                      childAspectRatio: childAspectRatio,
                    ),
                    itemCount: videoUrls.length,
                    itemBuilder: (context, index) {
                      final video = videoUrls[index];
                      final videoUrl = video['url']!;
                      final thumbnailPath = _thumbnails[videoUrl];
                      final title = video['title']!;
                      debugPrint('Thumbnail path for $videoUrl: $thumbnailPath');
                      return GestureDetector(
                        onTap: () {
                          debugPrint('Navigating to VideoPlayerUrlPage for $videoUrl');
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
                                child: Image.asset(
                                  thumbnailPath ?? 'assets/images/placeholder.png',
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder: (context, error, stackTrace) {
                                    debugPrint('Error loading thumbnail $thumbnailPath: $error');
                                    return Image.asset(
                                      'assets/images/placeholder.png',
                                      fit: BoxFit.cover,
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
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                                    ),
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
    );
  }
}

class VideoPlayerUrlPage extends StatefulWidget {
  final String videoUrl;
  final String title;

  const VideoPlayerUrlPage({super.key, required this.videoUrl, required this.title});

  @override
  State<VideoPlayerUrlPage> createState() => _VideoPlayerUrlPageState();
}

class _VideoPlayerUrlPageState extends State<VideoPlayerUrlPage> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    debugPrint('Initializing video: ${widget.videoUrl}');
    try {
      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _videoPlayerController!.initialize();
      if (mounted) {
        _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController!,
          autoPlay: false,
          looping: false,
          showControls: true,
          allowFullScreen: true,
          aspectRatio: _videoPlayerController!.value.aspectRatio,
          errorBuilder: (context, errorMessage) {
            return Center(
              child: Text(
                'خطا در پخش: $errorMessage',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            );
          },
          materialProgressColors: ChewieProgressColors(
            playedColor: Theme.of(context).colorScheme.primary,
            handleColor: Theme.of(context).colorScheme.primaryContainer,
            backgroundColor: Theme.of(context).colorScheme.surface,
            bufferedColor: Theme.of(context).colorScheme.surfaceContainer,
          ),
        );
        setState(() {});
        debugPrint('Video initialized: ${widget.videoUrl}');
      }
    } catch (e) {
      debugPrint('Video load error for ${widget.videoUrl}: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا در بارگذاری ویدیو ${widget.title}: $e'),
            duration: const Duration(seconds: 3),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'پخش ویدیو: ${widget.title}',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: _chewieController != null &&
                _chewieController!.videoPlayerController.value.isInitialized
            ? AspectRatio(
                aspectRatio: _chewieController!.aspectRatio ?? 16 / 9,
                child: Chewie(controller: _chewieController!),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'در حال بارگذاری ویدیو...',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
      ),
    );
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }
}