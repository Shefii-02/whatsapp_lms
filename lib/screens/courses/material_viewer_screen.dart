// lib/screens/courses/material_viewer_screen.dart
//
// Opens each material type inside the app:
//   PDF    → flutter_pdfview (inline viewer)
//   Audio  → just_audio     (audio player)
//   Image  → InteractiveViewer (pinch-zoom)
//   Docx   → url_launcher   (system handler — no in-app docx renderer exists)
//   Other  → url_launcher

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart' hide MaterialType;
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/course_models.dart';
import '../../theme/app_theme.dart';

class MaterialViewerScreen extends StatefulWidget {
  final CourseMaterial material;
  const MaterialViewerScreen({super.key, required this.material});

  @override
  State<MaterialViewerScreen> createState() => _MaterialViewerScreenState();
}

class _MaterialViewerScreenState extends State<MaterialViewerScreen> {
  bool   _loading  = true;
  String? _error;
  String? _localPath;  // used by PDF viewer
  int    _totalPages  = 0;
  int    _currentPage = 0;

  // Audio
  AudioPlayer? _audioPlayer;
  bool _audioReady  = false;
  bool _audioPlaying = false;
  Duration _audioDuration = Duration.zero;
  Duration _audioPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final type = widget.material.type;
    try {
      if (type == MaterialType.pdf) {
        await _downloadFile();
      } else if (type == MaterialType.voice) {
        await _initAudio();
      } else if (type == MaterialType.image) {
        setState(() => _loading = false);
      } else {
        // docx / other — open externally
        setState(() => _loading = false);
        await _openExternal();
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _error   = e.toString();
      });
    }
  }

  // ── PDF download ───────────────────────────────────────────────────────────

  Future<void> _downloadFile() async {
    final dir  = await getTemporaryDirectory();
    final name = 'material_${widget.material.id}.pdf';
    final file = File('${dir.path}/$name');

    if (!await file.exists()) {
      await Dio().download(widget.material.fileUrl, file.path,
          onReceiveProgress: (r, t) {});
    }

    setState(() {
      _localPath = file.path;
      _loading   = false;
    });
  }

  // ── Audio init ────────────────────────────────────────────────────────────

  Future<void> _initAudio() async {
    _audioPlayer = AudioPlayer();
    await _audioPlayer!.setUrl(widget.material.fileUrl);

    _audioPlayer!.durationStream.listen((d) {
      if (d != null && mounted) setState(() => _audioDuration = d);
    });

    _audioPlayer!.positionStream.listen((p) {
      if (mounted) setState(() => _audioPosition = p);
    });

    _audioPlayer!.playerStateStream.listen((s) {
      if (mounted) {
        setState(() => _audioPlaying = s.playing);
        if (s.processingState == ProcessingState.completed) {
          _audioPlayer!.seek(Duration.zero);
          _audioPlayer!.pause();
        }
      }
    });

    setState(() {
      _audioReady = true;
      _loading    = false;
    });
  }

  Future<void> _openExternal() async {
    final uri = Uri.parse(widget.material.fileUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void dispose() {
    _audioPlayer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c    = AppColors.of(context);
    final type = widget.material.type;

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg2,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: c.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.material.title,
          style: TextStyle(
              color: c.text, fontWeight: FontWeight.w600, fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          // Open externally as fallback
          IconButton(
            icon: Icon(Icons.open_in_new_rounded, color: c.text2, size: 20),
            tooltip: 'Open in browser',
            onPressed: _openExternal,
          ),
        ],
        // Page counter for PDF
        bottom: type == MaterialType.pdf && _totalPages > 0
            ? PreferredSize(
                preferredSize: const Size.fromHeight(20),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    'Page ${_currentPage + 1} of $_totalPages',
                    style:
                        TextStyle(fontSize: 12, color: c.text3),
                  ),
                ),
              )
            : null,
      ),
      body: _buildBody(c, type),
    );
  }

  Widget _buildBody(AppColors c, MaterialType type) {
    if (_loading) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text('Loading…', style: TextStyle(color: c.text3, fontSize: 13)),
        ]),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 44, color: c.red),
                const SizedBox(height: 10),
                Text(_error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.text2, fontSize: 13)),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('Open in Browser'),
                  onPressed: _openExternal,
                ),
              ]),
        ),
      );
    }

    return switch (type) {
      MaterialType.pdf   => _PdfView(
          localPath: _localPath!,
          c: c,
          onRender:      (n) => setState(() => _totalPages   = n),
          onPageChanged: (p) => setState(() => _currentPage  = p),
        ),
      MaterialType.image => _ImageView(url: widget.material.fileUrl, c: c),
      MaterialType.voice => _AudioView(
          player:    _audioPlayer!,
          ready:     _audioReady,
          playing:   _audioPlaying,
          duration:  _audioDuration,
          position:  _audioPosition,
          material:  widget.material,
          c: c,
        ),
      _ => const SizedBox.shrink(), // docx/other — already opened externally
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PDF Viewer
// ─────────────────────────────────────────────────────────────────────────────

class _PdfView extends StatelessWidget {
  final String localPath;
  final AppColors c;
  final void Function(int) onRender;
  final void Function(int) onPageChanged;

  const _PdfView({
    required this.localPath,
    required this.c,
    required this.onRender,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PDFView(
      filePath: localPath,
      enableSwipe: true,
      swipeHorizontal: false,
      autoSpacing: false,
      pageFling: true,
      backgroundColor: c.bg,
      onRender: (n) => onRender(n ?? 0),
      onPageChanged: (p, _) => onPageChanged(p ?? 0),
      onError: (e) => debugPrint('PDF error: $e'),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Image Viewer (pinch-zoom)
// ─────────────────────────────────────────────────────────────────────────────

class _ImageView extends StatelessWidget {
  final String url;
  final AppColors c;
  const _ImageView({required this.url, required this.c});

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 5.0,
      child: Center(
        child: Image.network(
          url,
          fit: BoxFit.contain,
          loadingBuilder: (ctx, child, progress) {
            if (progress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: progress.expectedTotalBytes != null
                    ? progress.cumulativeBytesLoaded /
                        progress.expectedTotalBytes!
                    : null,
              ),
            );
          },
          errorBuilder: (_, __, ___) => Center(
            child: Icon(Icons.broken_image_outlined,
                size: 60, color: c.text3),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Audio Player
// ─────────────────────────────────────────────────────────────────────────────

class _AudioView extends StatelessWidget {
  final AudioPlayer player;
  final bool ready;
  final bool playing;
  final Duration duration;
  final Duration position;
  final CourseMaterial material;
  final AppColors c;

  const _AudioView({
    required this.player,
    required this.ready,
    required this.playing,
    required this.duration,
    required this.position,
    required this.material,
    required this.c,
  });

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final progress = duration.inMilliseconds > 0
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Waveform icon
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.headphones_rounded,
                size: 56, color: Colors.purple),
          ),
          const SizedBox(height: 28),

          // Title
          Text(material.title,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: c.text),
              textAlign: TextAlign.center),
          if (material.uploadedBy != null) ...[
            const SizedBox(height: 6),
            Text(material.uploadedBy!,
                style: TextStyle(fontSize: 13, color: c.text3)),
          ],
          const SizedBox(height: 32),

          // Slider
          SliderTheme(
            data: SliderThemeData(
              trackHeight:       3,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape:
                  const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor:  Colors.purple,
              inactiveTrackColor: Colors.purple.withOpacity(0.2),
              thumbColor:        Colors.purple,
              overlayColor:      Colors.purple.withOpacity(0.2),
            ),
            child: Slider(
              value: progress.clamp(0.0, 1.0),
              onChanged: ready
                  ? (v) => player.seek(
                      Duration(
                          milliseconds:
                              (v * duration.inMilliseconds).toInt()))
                  : null,
            ),
          ),

          // Time
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_fmt(position),
                      style:
                          TextStyle(fontSize: 12, color: c.text3)),
                  Text(_fmt(duration),
                      style:
                          TextStyle(fontSize: 12, color: c.text3)),
                ]),
          ),
          const SizedBox(height: 24),

          // Controls
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            // Rewind 10s
            IconButton(
              icon: const Icon(Icons.replay_10_rounded),
              iconSize: 36,
              color: c.text2,
              onPressed: ready
                  ? () => player.seek(
                      position - const Duration(seconds: 10))
                  : null,
            ),
            const SizedBox(width: 16),
            // Play / Pause
            GestureDetector(
              onTap: ready
                  ? () => playing ? player.pause() : player.play()
                  : null,
              child: Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                    color: Colors.purple, shape: BoxShape.circle),
                child: Icon(
                  playing
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Forward 10s
            IconButton(
              icon: const Icon(Icons.forward_10_rounded),
              iconSize: 36,
              color: c.text2,
              onPressed: ready
                  ? () => player.seek(
                      position + const Duration(seconds: 10))
                  : null,
            ),
          ]),
        ],
      ),
    );
  }
}
