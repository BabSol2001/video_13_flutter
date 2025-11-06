// lib/big_video_gallery.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'big_video_player.dart'; // اضافه شد!

class BigVideoGalleryPage extends StatefulWidget {
  const BigVideoGalleryPage({super.key});

  @override
  State<BigVideoGalleryPage> createState() => _BigVideoGalleryPageState();
}

class _BigVideoGalleryPageState extends State<BigVideoGalleryPage> {
  List<Map<String, dynamic>> _videos = [];
  bool _isLoading = true;
  String? _error;

  // آدرس API (تغییر بده به IP خودت)
  static const String apiUrl = 'http://192.168.178.23:8000/api/bigvideos/';

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  Future<void> _fetchVideos() async {
    try {
      setState(() => _isLoading = true);
      final response = await http.get(Uri.parse(apiUrl)).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as List;
        setState(() {
          _videos = data.map((v) => v as Map<String, dynamic>).toList();
          _isLoading = false;
        });
      } else {
        throw Exception('خطا: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('گالری ویدیوهای بزرگ (استریم)'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchVideos),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('خطا: $_error'))
              : GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 16 / 9,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _videos.length,
                  itemBuilder: (context, index) {
                    final video = _videos[index];
                    return Card(
                      child: InkWell(
                        onTap: () {
                          if (video['hls_url'] != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute( // حالا کار می‌کنه!
                                builder: (_) => BigVideoPlayerPage(
                                  hlsUrl: video['hls_url'],
                                  title: video['title'],
                                ),
                              ),
                            );
                          }
                        },
                        child: Stack(
                          children: [
                            Image.network(
                              video['thumbnail'] ?? 'https://via.placeholder.com/320x240?text=No+Image',
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                            const Center(
                              child: Icon(Icons.play_circle, size: 50, color: Colors.white70),
                            ),
                            Positioned(
                              bottom: 8,
                              left: 8,
                              right: 8,
                              child: Container(
                                color: Colors.black54,
                                padding: const EdgeInsets.all(4),
                                child: Text(
                                  video['title'],
                                  style: const TextStyle(color: Colors.white, fontSize: 12),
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
    );
  }
}