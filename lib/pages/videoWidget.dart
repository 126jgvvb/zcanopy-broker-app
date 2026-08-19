import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerX extends StatefulWidget {
  final String videoUrl;
  final double height;
  final bool autoPlay;

  const VideoPlayerX({super.key, required this.videoUrl, this.height = 220, this.autoPlay = true});

  @override
  State<VideoPlayerX> createState() => _VideoPlayerXState();
}

class _VideoPlayerXState extends State<VideoPlayerX> {
  late VideoPlayerController _controller;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      if (widget.videoUrl.startsWith('http')) {
        _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      } else if (widget.videoUrl.startsWith('file://')) {
        _controller = VideoPlayerController.file(
          File(widget.videoUrl.replaceFirst('file://', '')),
        );
      } else if (File(widget.videoUrl).existsSync()) {
        _controller = VideoPlayerController.file(File(widget.videoUrl));
      } else {
        _controller = VideoPlayerController.asset(widget.videoUrl);
      }
      await _controller.initialize();
      if (!mounted) return;
      setState(() => isInitialized = true);
      if (widget.autoPlay) {
        _controller.play();
        _controller.setLooping(true);
      }
    } catch (e) {
      debugPrint('Video init error: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final mins = twoDigits(duration.inMinutes.remainder(60));
    final secs = twoDigits(duration.inSeconds.remainder(60));
    return '${duration.inHours > 0 ? '${twoDigits(duration.inHours)}:' : ''}$mins:$secs';
  }

  void _goFullScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FullScreenWidget(controller: _controller),
      ),
    );
  }

  void _toggleVideo() {
    if (!mounted) return;
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!isInitialized) {
      return SizedBox(
        height: widget.height,
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFFA9610E)),
        ),
      );
    }
    return SizedBox(
      height: widget.height,
      child: Column(
        children: [
          Expanded(
            child: AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: Stack(alignment: Alignment.center, children: [
                VideoPlayer(_controller),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black54, Colors.transparent],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _toggleVideo,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: _controller.value.isPlaying ? 0.0 : 1.0,
                    child: Container(
                      decoration: const BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                      padding: const EdgeInsets.all(12),
                      child: Icon(
                        _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                  ),
                )
              ]),
            ),
          ),
          Container(
            color: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _toggleVideo,
                  icon: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white),
                ),
                Text(
                  '${_formatDuration(_controller.value.position)}/${_formatDuration(_controller.value.duration)}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                IconButton(
                  onPressed: _goFullScreen,
                  icon: const Icon(Icons.fullscreen),
                  color: Colors.white,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class FullScreenWidget extends StatefulWidget {
  final VideoPlayerController controller;
  const FullScreenWidget({super.key, required this.controller});

  @override
  State<FullScreenWidget> createState() => _FullScreenWidgetState();
}

class _FullScreenWidgetState extends State<FullScreenWidget> {
  bool _overlayVisible = true;

  @override
  void initState() {
    super.initState();
    widget.controller.play();
  }

  void _toggleVideo() {
    setState(() {
      if (widget.controller.value.isPlaying) {
        widget.controller.pause();
        _overlayVisible = true;
      } else {
        widget.controller.play();
        _overlayVisible = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: widget.controller.value.isInitialized
          ? Center(
              child: AspectRatio(
                aspectRatio: widget.controller.value.aspectRatio,
                child: Stack(alignment: Alignment.center, children: [
                  VideoPlayer(widget.controller),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent
                        ],
                      ),
                    ),
                  ),
                  if (_overlayVisible)
                    GestureDetector(
                      onTap: _toggleVideo,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: _overlayVisible ? 1.0 : 0.0,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.black38,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Icon(
                            widget.controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                      ),
                    )
                ]),
              ),
            )
          : const Center(child: CircularProgressIndicator(color: Colors.brown)),
    );
  }
}
