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

// تابع کمکی برای کپی کردن محتوای Asset به یک فایل موقت
Future<File> copyAssetToFile(String assetPath, String tempPath) async {
  try {
    final byteData = await rootBundle.load(assetPath);
    final fileName = assetPath.split('/').last;
    final file = File('$tempPath/${fileName.replaceAll('.mp4', '_${DateTime.now().millisecondsSinceEpoch}.mp4')}');
    await file.parent.create(recursive: true); // ایجاد دایرکتوری والد
    await file.writeAsBytes(
      byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
      flush: true,
    );
    if (await file.exists()) {
      debugPrint('Asset copied to temporary file: ${file.path}');
      return file;
    } else {
      throw Exception('Failed to create temporary file: ${file.path}');
    }
  } catch (e) {
    debugPrint('Error copying asset $assetPath: $e');
    rethrow;
  }
}

class VideoGalleryWindowsPage extends StatefulWidget {
  const VideoGalleryWindowsPage({super.key});

  @override
  State<VideoGalleryWindowsPage> createState() => _VideoGalleryWindowsPageState();
}

class _VideoGalleryWindowsPageState extends State<VideoGalleryWindowsPage> {
  final Map<String, String> _thumbnails = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _generateThumbnails();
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
          tempVideoFile = await copyAssetToFile(assetPath, tempPath);
          final videoFilePath = tempVideoFile.path;

          debugPrint('Generating thumbnail for local path: $videoFilePath');

          final thumbnailPath = await VideoThumbnail.thumbnailFile(
            video: videoFilePath,
            thumbnailPath: '$tempPath/${assetPath.hashCode}_${DateTime.now().millisecondsSinceEpoch}.png',
            imageFormat: ImageFormat.PNG,
            maxWidth: 300,
            quality: 85,
          );

          if (thumbnailPath != null && await File(thumbnailPath).exists() && mounted) {
            debugPrint('Thumbnail saved for $assetPath at $thumbnailPath');
            setState(() {
              _thumbnails[assetPath] = thumbnailPath;
            });
          } else {
            debugPrint('No thumbnail generated for $assetPath');
            setState(() {
              _thumbnails[assetPath] = 'assets/images/placeholder.png';
            });
          }
        } catch (e) {
          debugPrint('Thumbnail or Asset copy error for $assetPath: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('خطا در تولید تصویر پیش‌نمایش برای ${assetPath.split('/').last}: $e'),
                duration: const Duration(seconds: 5),
              ),
            );
            setState(() {
              _thumbnails[assetPath] = 'assets/images/placeholder.png';
            });
          }
        } finally {
          await Future.delayed(const Duration(milliseconds: 500));
          try {
            if (tempVideoFile != null && await tempVideoFile.exists()) {
              await tempVideoFile.delete();
              debugPrint('Temporary video file deleted: ${tempVideoFile.path}');
            }
          } catch (e) {
            debugPrint('Error deleting temporary file: $e');
          }
        }
        await Future.delayed(const Duration(milliseconds: 200));
      }
    } catch (e) {
      debugPrint('Error in _generateThumbnails: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا در دسترسی به دایرکتوری موقت: $e'),
            duration: const Duration(seconds: 3),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('گالری ویدیوها (ویندوز)'),
        backgroundColor: Colors.purple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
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
                    Text('در حال بارگذاری تصاویر پیش‌نمایش...'),
                  ],
                ),
              )
            : videoPaths.isEmpty
                ? const Center(
                    child: Text('هیچ ویدیویی برای نمایش وجود ندارد.'),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(8.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 16 / 9,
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
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (thumbnailPath != null)
                                Image.file(
                                  File(thumbnailPath),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder: (context, error, stackTrace) {
                                    debugPrint('Image.file error for $thumbnailPath: $error');
                                    return Image.asset(
                                      'assets/images/placeholder.png',
                                      fit: BoxFit.cover,
                                    );
                                  },
                                )
                              else
                                Image.asset(
                                  'assets/images/placeholder.png',
                                  fit: BoxFit.cover,
                                ),
                              const Icon(
                                Icons.play_circle_outline,
                                color: Colors.white70,
                                size: 48,
                              ),
                              Positioned(
                                bottom: 8,
                                right: 8,
                                child: Text(
                                  'ویدیو ${index + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    backgroundColor: Colors.black54,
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
  File? _tempVideoFile;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    debugPrint('Initializing video: ${widget.videoPath}');
    try {
      final tempDir = await getTemporaryDirectory();
      final tempPath = tempDir.path;
      _tempVideoFile = await copyAssetToFile(widget.videoPath, tempPath);
      if (await _tempVideoFile!.exists()) {
        _videoPlayerController = VideoPlayerController.file(_tempVideoFile!);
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
              debugPrint('Chewie error for ${widget.videoPath}: $errorMessage');
              return Center(
                child: Text(
                  'خطا در پخش: $errorMessage',
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
            materialProgressColors: ChewieProgressColors(
              playedColor: Colors.purple,
              handleColor: Colors.purpleAccent,
              backgroundColor: Colors.grey,
              bufferedColor: Colors.white30,
            ),
          );
          setState(() {});
          debugPrint('Video initialized: ${widget.videoPath}');
        }
      } else {
        throw Exception('Temporary video file does not exist: ${_tempVideoFile!.path}');
      }
    } catch (e) {
      debugPrint('Video load error for ${widget.videoPath}: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطا در بارگذاری ویدیو ${widget.videoPath.split('/').last}: $e'),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('پخش ویدیو: ${widget.videoPath.split('/').last}'),
        backgroundColor: Colors.purple,
      ),
      body: Center(
        child: _chewieController != null &&
                _chewieController!.videoPlayerController.value.isInitialized
            ? AspectRatio(
                aspectRatio: _chewieController!.aspectRatio ?? 16 / 9,
                child: Chewie(controller: _chewieController!),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('در حال بارگذاری ویدیو...'),
                ],
              ),
      ),
    );
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_tempVideoFile != null && _tempVideoFile!.existsSync()) {
        try {
          _tempVideoFile!.deleteSync();
          debugPrint('Temporary video file deleted: ${_tempVideoFile!.path}');
        } catch (e) {
          debugPrint('Error deleting temporary file: $e');
        }
      }
    });
    super.dispose();
  }
}