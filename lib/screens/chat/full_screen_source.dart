// lib/screens/chat/full_screen_source.dart

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import '../../models/models.dart';
import '../../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Full-screen image viewer
// ─────────────────────────────────────────────────────────────────────────────
class FullScreenImageViewer extends StatefulWidget {
  final String? url;
  final String? localPath;
  const FullScreenImageViewer({super.key, this.url, this.localPath});

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  bool _downloading = false;

  Future<void> _download() async {
    if (widget.url == null || _downloading) return;
    setState(() => _downloading = true);
    try {
      final dir  = await getTemporaryDirectory();
      final name = widget.url!.split('/').last.split('?').first;
      final path = '${dir.path}/$name';
      await Dio().download(widget.url!, path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved to $path')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Download failed')),
        );
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget;
    if (widget.url != null && widget.url!.isNotEmpty) {
      imageWidget = Image.network(
        widget.url!,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image, color: Colors.white54, size: 64),
        ),
      );
    } else if (widget.localPath != null) {
      imageWidget = Image.file(File(widget.localPath!), fit: BoxFit.contain);
    } else {
      imageWidget = const Center(
        child: Icon(Icons.broken_image, color: Colors.white54, size: 64),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          _downloading
              ? const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
          )
              : IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: _download,
          ),
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: imageWidget,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Full-screen video player
// ─────────────────────────────────────────────────────────────────────────────
class FullScreenVideoPlayer extends StatefulWidget {
  final String? url;
  const FullScreenVideoPlayer({super.key, this.url});

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer> {
  VideoPlayerController? _ctrl;
  bool _initialized = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    if (widget.url != null && widget.url!.isNotEmpty) {
      _ctrl = VideoPlayerController.networkUrl(Uri.parse(widget.url!))
        ..initialize().then((_) {
          if (mounted) {
            setState(() => _initialized = true);
            _ctrl!.play();
          }
        });
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => setState(() => _showControls = !_showControls),
        child: Stack(
          children: [
            // ── Video / placeholder ──────────────────────────────────────
            Center(
              child: _initialized && _ctrl != null
                  ? AspectRatio(
                aspectRatio: _ctrl!.value.aspectRatio,
                child: VideoPlayer(_ctrl!),
              )
                  : widget.url != null
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Icon(
                Icons.video_file,
                color: Colors.white38,
                size: 80,
              ),
            ),
            // ── Top bar ───────────────────────────────────────────────────
            if (_showControls)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: AppBar(
                  backgroundColor: Colors.black54,
                  iconTheme: const IconThemeData(color: Colors.white),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.download, color: Colors.white),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.share, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            // ── Bottom controls ───────────────────────────────────────────
            if (_showControls && _initialized && _ctrl != null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.8),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ValueListenableBuilder(
                        valueListenable: _ctrl!,
                        builder: (_, v, __) => Slider(
                          value: v.position.inMilliseconds
                              .toDouble()
                              .clamp(0, v.duration.inMilliseconds.toDouble()),
                          max: v.duration.inMilliseconds
                              .toDouble()
                              .clamp(1, double.infinity),
                          onChanged: (val) => _ctrl!.seekTo(
                            Duration(milliseconds: val.toInt()),
                          ),
                          activeColor: c.green,
                          inactiveColor: Colors.white24,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.replay_10,
                              color: Colors.white,
                              size: 30,
                            ),
                            onPressed: () => _ctrl!.seekTo(
                              _ctrl!.value.position -
                                  const Duration(seconds: 10),
                            ),
                          ),
                          const SizedBox(width: 20),
                          ValueListenableBuilder(
                            valueListenable: _ctrl!,
                            builder: (_, v, __) => GestureDetector(
                              onTap: () =>
                              v.isPlaying ? _ctrl!.pause() : _ctrl!.play(),
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: c.green,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  v.isPlaying ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          IconButton(
                            icon: const Icon(
                              Icons.forward_10,
                              color: Colors.white,
                              size: 30,
                            ),
                            onPressed: () => _ctrl!.seekTo(
                              _ctrl!.value.position +
                                  const Duration(seconds: 10),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Audio bubble — inline playback (public so message_bubble.dart can use it)
// ─────────────────────────────────────────────────────────────────────────────
class AudioBubble extends StatefulWidget {
  final ChatMessage msg;
  final bool isMe;
  final AppColors c;

  const AudioBubble({
    super.key,
    required this.msg,
    required this.isMe,
    required this.c,
  });

  @override
  State<AudioBubble> createState() => _AudioBubbleState();
}

class _AudioBubbleState extends State<AudioBubble> {
  AudioPlayer? _player;
  bool _playing = false;
  Duration _pos = Duration.zero;
  Duration _dur = Duration.zero;

  @override
  void initState() {
    super.initState();
    if (widget.msg.mediaUrl != null) {
      _player = AudioPlayer();
      _player!.setUrl(widget.msg.mediaUrl!).then((_) {
        if (mounted) {
          setState(() => _dur = _player!.duration ?? Duration.zero);
        }
      });
      _player!.positionStream.listen((p) {
        if (mounted) setState(() => _pos = p);
      });
      _player!.playerStateStream.listen((s) {
        if (mounted) {
          setState(() => _playing = s.playing);
          if (s.processingState == ProcessingState.completed) {
            _player!.seek(Duration.zero);
            setState(() {
              _playing = false;
              _pos = Duration.zero;
            });
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  String _fmt(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:'
          '${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final isVoice = widget.msg.type == MessageType.voice;
    final c       = widget.c;
    final isMe    = widget.isMe;
    final progress = _dur.inMilliseconds > 0
        ? (_pos.inMilliseconds / _dur.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Play / pause button
            GestureDetector(
              onTap: () {
                if (_player == null) return;
                _playing ? _player!.pause() : _player!.play();
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isMe
                      ? Colors.white.withOpacity(0.2)
                      : c.green.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _playing ? Icons.pause : Icons.play_arrow,
                  color: isMe ? Colors.white : c.green,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Progress + time
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 130,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 3,
                      backgroundColor: isMe
                          ? Colors.white.withOpacity(0.3)
                          : c.green.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation(
                        isMe ? Colors.white : c.green,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_fmt(_pos)} / ${_fmt(_dur)}',
                  style: TextStyle(
                    color: isMe ? Colors.white70 : c.text2,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
            Icon(
              isVoice ? Icons.mic : Icons.music_note,
              color: isMe ? Colors.white60 : c.text3,
              size: 16,
            ),
          ],
        ),
        const SizedBox(height: 4),
        _FsTimestampRow(
          msg: widget.msg,
          isMe: isMe,
          c: c,
          timeStr: _fmtTime(widget.msg.time),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Full-screen PDF viewer
// ─────────────────────────────────────────────────────────────────────────────
class FullScreenPdfViewer extends StatefulWidget {
  final String fileName;
  final String? url;

  const FullScreenPdfViewer({
    super.key,
    required this.fileName,
    this.url,
  });

  @override
  State<FullScreenPdfViewer> createState() => _FullScreenPdfViewerState();
}

class _FullScreenPdfViewerState extends State<FullScreenPdfViewer> {
  String? _localPath;
  bool _loading = true;
  int _pages   = 0;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    if (widget.url == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final dir  = await getTemporaryDirectory();
      final path = '${dir.path}/${widget.fileName}';
      final file = File(path);
      if (!await file.exists()) {
        await Dio().download(widget.url!, path);
      }
      if (mounted) setState(() { _localPath = path; _loading = false; });
    } catch (e) {
      debugPrint('PDF load error: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text(
          widget.fileName,
          style: const TextStyle(fontSize: 14),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: const Color(0xFFFF4444),
        foregroundColor: Colors.white,
        actions: [
          if (_pages > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
              child: Text(
                '$_current / $_pages',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${widget.fileName} saved')),
                );
              }
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _localPath == null
          ? const Center(child: Text('Could not load PDF'))
          : PDFView(
        filePath: _localPath!,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: true,
        pageFling: true,
        onRender: (pages) => setState(() {
          _pages   = pages ?? 0;
          _current = 1;
        }),
        onPageChanged: (page, _) =>
            setState(() => _current = (page ?? 0) + 1),
        onError: (e) => debugPrint('PDFView error: $e'),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Helpers (private to this file)
// ─────────────────────────────────────────────────────────────────────────────
String _fmtTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';

// Renamed to _FsTimestampRow to avoid symbol clash with message_bubble.dart
class _FsTimestampRow extends StatelessWidget {
  final ChatMessage msg;
  final bool isMe;
  final AppColors c;
  final String timeStr;

  const _FsTimestampRow({
    required this.msg,
    required this.isMe,
    required this.c,
    required this.timeStr,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        timeStr,
        style: TextStyle(
          color: isMe ? Colors.white60 : c.text3,
          fontSize: 11,
        ),
      ),
      if (isMe) ...[
        const SizedBox(width: 3),
        _statusIcon(msg.status),
      ],
    ],
  );

  Widget _statusIcon(MessageStatus s) {
    switch (s) {
      case MessageStatus.sending:
        return const Icon(Icons.access_time, size: 12, color: Colors.white60);
      case MessageStatus.sent:
        return const Icon(Icons.check, size: 12, color: Colors.white60);
      case MessageStatus.delivered:
        return const Icon(Icons.done_all, size: 12, color: Colors.white60);
      case MessageStatus.read:
        return const Icon(Icons.done_all, size: 12, color: Colors.white);
      case MessageStatus.failed:
        return const Icon(Icons.error_outline, size: 12, color: Colors.red);
    }
  }
}