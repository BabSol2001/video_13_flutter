// lib/video_gallery.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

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

class VideoGalleryPage extends StatefulWidget {
  const VideoGalleryPage({super.key});

  @override
  State<VideoGalleryPage> createState() => _VideoGalleryPageState();
}

class _VideoGalleryPageState extends State<VideoGalleryPage> {
  final Map<String, String> _thumbnails = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _generateThumbnails();
  }

  // تابع کمکی برای کپی کردن محتوای Asset به یک فایل موقت
  Future<File> _copyAssetToFile(String assetPath, String tempPath) async {
    final byteData = await rootBundle.load(assetPath);
    final fileName = assetPath.split('/').last;
    final file = File('$tempPath/$fileName');
    await file.writeAsBytes(
      byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
      flush: true,
    );
    debugPrint('Asset copied to temporary file: ${file.path}');
    return file;
  }

  Future<void> _generateThumbnails() async {
    debugPrint('Starting _generateThumbnails');
    if (videoPaths.isEmpty) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    try {
      final tempDir = await getTemporaryDirectory();
      final tempPath = tempDir.path;

      for (final assetPath in videoPaths) {
        if (!mounted) return;
        debugPrint('Processing video asset: $assetPath');

        File? tempVideoFile;
        try {
          // 1. کپی Asset به فایل موقت
          tempVideoFile = await _copyAssetToFile(assetPath, tempPath);
          final videoFilePath = tempVideoFile.path;

          debugPrint('Generating thumbnail for local path: $videoFilePath');

          // 2. تولید تصویر پیش‌نمایش
          final thumbnailData = await VideoThumbnail.thumbnailData(
            video: videoFilePath,
            imageFormat: ImageFormat.PNG,
            maxWidth: 150,
            quality: 50,
          );

          if (thumbnailData != null && mounted) {
            final thumbnailFile = File('$tempPath/${assetPath.hashCode}.png');
            await thumbnailFile.writeAsBytes(thumbnailData);
            debugPrint('Thumbnail saved for $assetPath at ${thumbnailFile.path}');
            setState(() {
              _thumbnails[assetPath] = thumbnailFile.path;
            });
          } else {
            debugPrint('No thumbnail data for $assetPath');
          }
        } catch (e) {
          debugPrint('Thumbnail or Asset copy error for $assetPath: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'خطا در تولید تصویر پیش‌نمایش برای ${assetPath.split('/').last}',
                ),
                duration: const Duration(seconds: 3),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        } finally {
          // 3. حذف فایل موقت
          try {
            if (tempVideoFile != null && await tempVideoFile.exists()) {
              await tempVideoFile.delete();
              debugPrint('Temporary video file deleted.');
            }
          } catch (e) {
            debugPrint('Error deleting temporary file: $e');
          }
        }

        // تأخیر برای کاهش فشار روی UI thread
        await Future.delayed(const Duration(milliseconds: 100));
      }
    } catch (e) {
      debugPrint('Error in _generateThumbnails: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('خطا در دسترسی به دایرکتوری موقت'),
            duration: const Duration(seconds: 3),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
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

    // محاسبه تعداد ستون‌ها بر اساس عرض صفحه و جهت‌گیری
    final int crossAxisCount = screenWidth < 600
        ? (orientation == Orientation.landscape ? 2 : 1) // 2 ستون در حالت افقی موبایل، 1 ستون در حالت عمودی
        : screenWidth < 1200
            ? 3 // تبلت‌ها (3 ستون)
            : 4; // دسکتاپ یا صفحه‌های بزرگ‌تر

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
                                child: thumbnailPath != null
                                    ? Image.file(
                                        File(thumbnailPath),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        errorBuilder: (context, error, stackTrace) =>
                                            Image.asset(
                                          'assets/images/placeholder.png',
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Image.asset(
                                        'assets/images/placeholder.png',
                                        fit: BoxFit.cover,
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
  late final VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    debugPrint('Initializing video: ${widget.videoPath}');
    _videoPlayerController = VideoPlayerController.asset(widget.videoPath);
    try {
      await _videoPlayerController.initialize();
      if (mounted) {
        _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController,
          autoPlay: false,
          looping: false,
          showControls: true,
          allowFullScreen: true,
          aspectRatio: _videoPlayerController.value.aspectRatio,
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
            bufferedColor: Theme.of(context).colorScheme.surfaceContainerHighest,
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
            content: Text(
              'خطا در بارگذاری ویدیو ${widget.videoPath.split('/').last}',
            ),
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
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }
}