// lib/video_gallery_web.dart

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

// لیست ویدیوها
const List<String> videoPaths = [
  'assets/videos/152085-802335503_small.mp4',
  'assets/videos/185947-876963225_medium.mp4',
  'assets/videos/212404_small.mp4',
  'assets/videos/236711_small.mp4',
  'assets/videos/246391_medium.mp4',
  'assets/videos/293788_tiny.mp4',
  'assets/videos/304330_tiny.mp4',
];

class VideoGalleryWebPage extends StatefulWidget {
  const VideoGalleryWebPage({super.key});

  @override
  State<VideoGalleryWebPage> createState() => _VideoGalleryWebPageState();
}

class _VideoGalleryWebPageState extends State<VideoGalleryWebPage> {
  final Map<String, String> _thumbnails = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadThumbnails();
  }

  // تابع برای بارگذاری مسیرهای تامبنیل‌ها از assets/thumbnails
  Future<void> _loadThumbnails() async {
    debugPrint('Starting _loadThumbnails');
    if (videoPaths.isEmpty) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    for (final videoPath in videoPaths) {
      if (!mounted) return;
      try {
        final thumbnailPath = 'assets/thumbnails/${videoPath.split('/').last.replaceAll('.mp4', '.png')}';
        debugPrint('Loading thumbnail for $videoPath: $thumbnailPath');
        // بررسی وجود فایل تامبنیل در assets
        await DefaultAssetBundle.of(context).load(thumbnailPath).catchError((e) {
          debugPrint('Thumbnail not found for $videoPath: $e');
          throw e; // Re-throw the error instead of returning null
        });
        setState(() {
          _thumbnails[videoPath] = thumbnailPath;
        });
      } catch (e) {
        debugPrint('Error loading thumbnail for $videoPath: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('خطا در بارگذاری تصویر پیش‌نمایش برای ${videoPath.split('/').last}'),
              duration: const Duration(seconds: 3),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
          setState(() {
            _thumbnails[videoPath] = 'assets/images/placeholder.png';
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
        ? (orientation == Orientation.landscape ? 2 : 1) // 2 ستون در حالت افقی موبایل، 1 ستون در عمودی
        : screenWidth < 1200
            ? 3 // تبلت‌ها (3 ستون)
            : 4; // دسکتاپ (4 ستون)

    // تنظیم نسبت ابعاد (عرض به ارتفاع) برای کارت‌ها
    final double childAspectRatio = screenWidth < 600
        ? (orientation == Orientation.landscape ? 4 / 3 : 16 / 9) // 4/3 برای افقی موبایل، 16/9 برای عمودی
        : screenWidth < 1200
            ? 4 / 3 // نسبت متعادل برای تبلت
            : 16 / 10; // نسبت عریض برای دسکتاپ

    return Scaffold(
      appBar: AppBar(
        title: const Text('گالری ویدیوها'),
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
            : videoPaths.isEmpty
                ? Center(
                    child: Text(
                      'هیچ ویدیویی برای نمایش وجود ندارد.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : GridView.builder(
                    padding: EdgeInsets.all(screenWidth * 0.02), // پدینگ نسبی
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount, // تعداد ستون‌های پویا
                      crossAxisSpacing: screenWidth * 0.02, // فاصله افقی نسبی
                      mainAxisSpacing: screenWidth * 0.02, // فاصله عمودی نسبی
                      childAspectRatio: childAspectRatio, // نسبت ابعاد پویا
                    ),
                    itemCount: videoPaths.length,
                    itemBuilder: (context, index) {
                      final videoPath = videoPaths[index];
                      final thumbnailPath = _thumbnails[videoPath];
                      debugPrint('Thumbnail path for $videoPath: $thumbnailPath');
                      return GestureDetector(
                        onTap: () {
                          debugPrint('Navigating to VideoPlayerPage for $videoPath');
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VideoPlayerPage(videoPath: videoPath),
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
                                    'ویدیو ${index + 1}',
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

class VideoPlayerPage extends StatefulWidget {
  final String videoPath;

  const VideoPlayerPage({super.key, required this.videoPath});

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    debugPrint('Initializing video: ${widget.videoPath}');
    try {
      _videoPlayerController = VideoPlayerController.asset(widget.videoPath);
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
        debugPrint('Video initialized: ${widget.videoPath}');
      }
    } catch (e) {
      debugPrint('Video load error for ${widget.videoPath}: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا در بارگذاری ویدیو ${widget.videoPath.split('/').last}'),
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
          'پخش ویدیو: ${widget.videoPath.split('/').last}',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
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