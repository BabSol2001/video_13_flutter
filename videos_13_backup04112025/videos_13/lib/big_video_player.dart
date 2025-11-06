// lib/big_video_player.dart
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class BigVideoPlayerPage extends StatefulWidget {
  final String hlsUrl;
  final String title;

  const BigVideoPlayerPage({super.key, required this.hlsUrl, required this.title});

  @override
  State<BigVideoPlayerPage> createState() => _BigVideoPlayerPageState();
}

class _BigVideoPlayerPageState extends State<BigVideoPlayerPage> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.hlsUrl));
      await _controller!.initialize();
      setState(() => _isInitialized = true);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _error != null
          ? Center(child: Text('خطا: $_error'))
          : _isInitialized
              ? Center(child: AspectRatio(aspectRatio: 16 / 9, child: VideoPlayer(_controller!)))
              : const Center(child: CircularProgressIndicator()),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller!.value.isPlaying ? _controller!.pause() : _controller!.play(),
        child: Icon(_controller!.value.isPlaying ? Icons.pause : Icons.play_arrow),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}