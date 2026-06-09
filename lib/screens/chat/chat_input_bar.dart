import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/chat_provider.dart';

class ChatInputBar extends ConsumerStatefulWidget {
  final ChatMessage? replyingTo;
  final VoidCallback? onReplySent;

  const ChatInputBar({super.key, this.replyingTo, this.onReplySent});

  @override
  ConsumerState<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends ConsumerState<ChatInputBar>
    with SingleTickerProviderStateMixin {
  final _controller  = TextEditingController();
  final _rng         = Random();
  final _picker      = ImagePicker();
  bool  _showEmoji   = false;
  bool  _isRecording = false;
  bool  _hasText     = false;

  static const _emojiCategories = {
    'Smileys':  ['😀','😂','😍','🥰','😎','🤔','😅','🥹','😭','😤','🤩','😇','🤪','😏','😒','🙄','😬','🤫','🤭','😌'],
    'Gestures': ['👍','👎','👋','🤝','✌️','🤞','🙌','👏','🫶','❤️','🔥','⭐','💔','💯','🎯','💪','🫂','🤜','🤛','🫡'],
    'Objects':  ['🎉','🎁','📸','🎵','🎮','💡','📚','💻','🏆','🌟','🚀','🎂','🍕','☕','🍔','🌈','⚡','🌊','🎭','🏠'],
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sendText() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    ref.read(chatProvider.notifier).sendChatMessage(text, replyTo: widget.replyingTo);
    _controller.clear();
    setState(() => _hasText = false);
    ref.read(chatProvider.notifier).setUserTyping(false);
    widget.onReplySent?.call();
  }

  void _insertEmoji(String emoji) {
    final sel     = _controller.selection;
    final text    = _controller.text;
    final start   = sel.start < 0 ? text.length : sel.start;
    final end     = sel.end   < 0 ? start       : sel.end;
    final newText = text.replaceRange(start, end, emoji);
    _controller.value = TextEditingValue(
      text:      newText,
      selection: TextSelection.collapsed(offset: start + emoji.length),
    );
    setState(() => _hasText = newText.trim().isNotEmpty);
  }

  // ── Gallery: multiple images, each sent as separate message ───────────────
  Future<void> _pickGalleryImages() async {
    final files = await _picker.pickMultiImage(imageQuality: 85);
    if (files.isEmpty) return;
    _showUploadProgress(files.length);
    for (final f in files) {
      await ref.read(chatProvider.notifier).sendImageMessage(f);
    }
    if (mounted) Navigator.of(context, rootNavigator: true).pop(); // dismiss progress
  }

  // ── Camera: capture photo ─────────────────────────────────────────────────
  Future<void> _capturePhoto() async {
    final file = await _picker.pickImage(
      source:       ImageSource.camera,
      imageQuality: 85,
    );
    if (file == null) return;
    await ref.read(chatProvider.notifier).sendImageMessage(file);
  }

  // ── Camera: capture video ─────────────────────────────────────────────────
  Future<void> _captureVideo() async {
    final file = await _picker.pickVideo(
      source:          ImageSource.camera,
      maxDuration:     const Duration(minutes: 5),
    );
    if (file == null) return;
    await ref.read(chatProvider.notifier).sendVideoMessage(file);
  }

  // ── Document picker ───────────────────────────────────────────────────────
  Future<void> _pickDocument() async {
    final result = await FilePicker.pickFiles(
      allowMultiple: false,
      type:          FileType.any,
      withData:      kIsWeb,
    );
    if (result == null || result.files.isEmpty) return;
    await ref.read(chatProvider.notifier)
        .sendPlatformFileMessage(result.files.first, MessageType.file); // ✅
  }

  // ── Audio picker ──────────────────────────────────────────────────────────
  Future<void> _pickAudio() async {
    final result = await FilePicker.pickFiles(
      allowMultiple: false,
      type:          FileType.audio,
      withData:      kIsWeb,
    );
    if (result == null || result.files.isEmpty) return;
    await ref.read(chatProvider.notifier)
        .sendPlatformFileMessage(result.files.first, MessageType.audio); // ✅
  }

  // ── Voice recording sheet ─────────────────────────────────────────────────
  void _tapRecordVoice() {
    showModalBottomSheet(
      context:          context,
      backgroundColor:  Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _TapRecordSheet(
        rng:    _rng,
        onDone: (path, secs) async {
          Navigator.pop(context);
          print("voice sending");
          await ref.read(chatProvider.notifier).sendVoiceMessage(path, secs);
        },
        onCancel: () => Navigator.pop(context),
      ),
    );
  }

  // ── Hold-to-record ────────────────────────────────────────────────────────
  void _startRecording() {
    HapticFeedback.mediumImpact();
    setState(() => _isRecording = true);
  }

  void _stopRecording() {
    setState(() => _isRecording = false);
  }

  // ── Upload progress overlay ───────────────────────────────────────────────
  void _showUploadProgress(int count) {
    showDialog(
      context:    context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.of(context).bg2,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Sending $count image${count > 1 ? 's' : ''}…',
              style: TextStyle(color: AppColors.of(context).text),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_showEmoji)
          _EmojiPanel(
            categories: _emojiCategories,
            c:          c,
            onEmoji:    _insertEmoji,
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: c.bg2,
            boxShadow: [
              BoxShadow(
                color:      Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset:     const Offset(0, -1),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _InputIcon(
                  icon:  _showEmoji ? Icons.keyboard_alt_outlined : Icons.emoji_emotions_outlined,
                  color: _showEmoji ? c.green : c.text2,
                  bg:    c.bg3,
                  onTap: () => setState(() => _showEmoji = !_showEmoji),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color:        c.bg3,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller:          _controller,
                      style:               TextStyle(color: c.text),
                      maxLines:            5,
                      minLines:            1,
                      textCapitalization:  TextCapitalization.sentences,
                      onChanged: (v) {
                        setState(() => _hasText = v.trim().isNotEmpty);
                        ref.read(chatProvider.notifier).setUserTyping(v.isNotEmpty);
                      },
                      decoration: InputDecoration(
                        hintText:       'Message…',
                        hintStyle:      TextStyle(color: c.text3),
                        border:         InputBorder.none,
                        isDense:        true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                if (!_hasText) ...[
                  _InputIcon(
                    icon:  Icons.attach_file,
                    color: c.text2,
                    bg:    c.bg3,
                    onTap: () => _showAttachSheet(context, c),
                  ),
                  const SizedBox(width: 6),
                ],
                GestureDetector(
                  onTap: () {
                    if (_hasText) {
                      if (_showEmoji) setState(() => _showEmoji = false);
                      _sendText();
                    } else {
                      _tapRecordVoice();
                    }
                  },
                  onLongPressStart: (_) { if (!_hasText) _startRecording(); },
                  onLongPressEnd:   (_) { if (_isRecording) _stopRecording(); },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width:  44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _isRecording ? Colors.red : c.green,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isRecording ? Icons.stop : (_hasText ? Icons.send : Icons.mic),
                      color: Colors.white,
                      size:  20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showAttachSheet(BuildContext context, AppColors c) {
    showModalBottomSheet(
      context:         context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AttachSheet(
        c:              c,
        onGallery:      () { Navigator.pop(context); _pickGalleryImages(); },
        onCamera:       () { Navigator.pop(context); _capturePhoto(); },
        onVideo:        () { Navigator.pop(context); _captureVideo(); },
        onDocument:     () { Navigator.pop(context); _pickDocument(); },
        onAudio:        () { Navigator.pop(context); _pickAudio(); },
        onLocation:     () { Navigator.pop(context); /* TODO */ },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Attach sheet — callbacks only, no logic inside
// ─────────────────────────────────────────────────────────────────────────────
class _AttachSheet extends StatelessWidget {
  final AppColors c;
  final VoidCallback onGallery, onCamera, onVideo,
      onDocument, onAudio, onLocation;

  const _AttachSheet({
    required this.c,
    required this.onGallery,
    required this.onCamera,
    required this.onVideo,
    required this.onDocument,
    required this.onAudio,
    required this.onLocation,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _AItem(Icons.photo_library_outlined,    'Gallery',  Colors.purple, onGallery),
      _AItem(Icons.camera_alt_outlined,        'Camera',   Colors.red,    onCamera),
      _AItem(Icons.videocam_outlined,          'Video',    Colors.orange, onVideo),
      _AItem(Icons.insert_drive_file_outlined, 'Document', Colors.blue,   onDocument),
      _AItem(Icons.headphones_outlined,        'Audio',    Colors.teal,   onAudio),
      _AItem(Icons.location_on_outlined,       'Location', Colors.green,  onLocation),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: _sheetHandle(c)),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap:       true,
            crossAxisCount:   3,
            mainAxisSpacing:  16,
            crossAxisSpacing: 16,
            childAspectRatio: 1,
            children: items.map((item) => GestureDetector(
              onTap: item.onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width:  60,
                    height: 60,
                    decoration: BoxDecoration(
                      color:        item.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(item.icon, color: item.color, size: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(item.label, style: TextStyle(color: c.text2, fontSize: 13)),
                ],
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _AItem {
  final IconData icon;
  final String   label;
  final Color    color;
  final VoidCallback onTap;
  const _AItem(this.icon, this.label, this.color, this.onTap);
}

// ─────────────────────────────────────────────────────────────────────────────
//  Tap-to-record sheet — uses `record` package for real mic
// ─────────────────────────────────────────────────────────────────────────────
class _TapRecordSheet extends StatefulWidget {
  final Random rng;
  final void Function(String path, int durationSecs) onDone;
  final VoidCallback onCancel;

  const _TapRecordSheet({
    required this.rng,
    required this.onDone,
    required this.onCancel,
  });

  @override
  State<_TapRecordSheet> createState() => _TapRecordSheetState();
}

class _TapRecordSheetState extends State<_TapRecordSheet>
    with SingleTickerProviderStateMixin {
  final _recorder = AudioRecorder();
  bool   _recording = false;
  int    _secs      = 0;
  String? _filePath;
  final List<double> _bars = List.generate(32, (_) => 0.15);
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 120),
    )..addListener(_tick);
    _startRecording(); // auto-start
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _recorder.dispose();
    super.dispose();
  }

  void _tick() {
    if (!_recording) return;
    setState(() {
      for (int i = 0; i < _bars.length - 1; i++) {
        _bars[i] = _bars[i + 1];
      }
      _bars[_bars.length - 1] = 0.1 + widget.rng.nextDouble() * 0.9;
    });
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_recording && mounted) _ctrl.forward(from: 0);
    });
  }

  Future<void> _startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return;

    final dir  = await getTemporaryDirectory();
    _filePath  = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
      path: _filePath!,
    );
    setState(() => _recording = true);
    _ctrl.forward(from: 0);

    // tick counter
    Stream.periodic(const Duration(seconds: 1), (i) => i + 1)
        .takeWhile((_) => _recording)
        .listen((s) { if (mounted) setState(() => _secs = s); });
  }

  Future<void> _pauseResume() async {
    if (_recording) {
      await _recorder.pause();
      _ctrl.stop();
      setState(() => _recording = false);
    } else {
      await _recorder.resume();
      setState(() => _recording = true);
      _ctrl.forward(from: 0);
    }
  }

  Future<void> _send() async {
    _ctrl.stop();
    final path = await _recorder.stop();
    if (path == null) return;
    widget.onDone(path, _secs);
  }

  Future<void> _cancel() async {
    _ctrl.stop();
    await _recorder.stop();
    // delete the temp file
    if (_filePath != null) {
      try { await File(_filePath!).delete(); } catch (_) {}
    }
    widget.onCancel();
  }

  String get _time =>
      '${(_secs ~/ 60).toString().padLeft(2, '0')}:${(_secs % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      margin:  const EdgeInsets.fromLTRB(12, 0, 12, 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        c.bg2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Timer + status
          Row(
            children: [
              if (_recording) const _PulsingDot(),
              if (_recording) const SizedBox(width: 8),
              Text(
                _time,
                style: TextStyle(
                  color:      _recording ? c.red : c.text2,
                  fontSize:   16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _recording ? 'Recording…' : 'Paused',
                style: TextStyle(color: c.text2, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Waveform
          SizedBox(
            height: 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: _bars.map((h) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    height: 4 + h * 40,
                    decoration: BoxDecoration(
                      color:        _recording ? c.green : c.text3,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              // Cancel
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _cancel,
                  icon:  Icon(Icons.delete_outline, color: c.red),
                  label: Text('Cancel', style: TextStyle(color: c.red)),
                  style: OutlinedButton.styleFrom(
                    side:  BorderSide(color: c.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Pause / Resume
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pauseResume,
                  icon: Icon(
                    _recording ? Icons.pause : Icons.mic,
                    color: c.green,
                  ),
                  label: Text(
                    _recording ? 'Pause' : 'Resume',
                    style: TextStyle(color: c.green),
                  ),
                  style: OutlinedButton.styleFrom(
                    side:  BorderSide(color: c.green),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Send
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _secs == 0 ? null : _send,
                  icon:  const Icon(Icons.send, color: Colors.white),
                  label: const Text('Send', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Pulsing dot, EmojiPanel, InputIcon, sheetHandle  (unchanged from original)
// ─────────────────────────────────────────────────────────────────────────────
class _PulsingDot extends StatefulWidget {
  const _PulsingDot();
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync:    this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _ctrl,
    child: Container(
      width:  10, height: 10,
      decoration: BoxDecoration(
        color: AppColors.of(context).red,
        shape: BoxShape.circle,
      ),
    ),
  );
}

class _EmojiPanel extends StatefulWidget {
  final Map<String, List<String>> categories;
  final AppColors c;
  final void Function(String) onEmoji;
  const _EmojiPanel({required this.categories, required this.c, required this.onEmoji});
  @override
  State<_EmojiPanel> createState() => _EmojiPanelState();
}

class _EmojiPanelState extends State<_EmojiPanel> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    final keys   = widget.categories.keys.toList();
    final emojis = widget.categories[keys[_tab]] ?? [];
    return Container(
      height: 240,
      color:  widget.c.bg3,
      child: Column(
        children: [
          Row(
            children: List.generate(keys.length, (i) => Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: _tab == i ? widget.c.green : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    keys[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color:      _tab == i ? widget.c.green : widget.c.text3,
                      fontSize:   12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            )),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8, mainAxisSpacing: 4, crossAxisSpacing: 4,
              ),
              itemCount: emojis.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => widget.onEmoji(emojis[i]),
                child: Center(child: Text(emojis[i], style: const TextStyle(fontSize: 24))),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InputIcon extends StatelessWidget {
  final IconData icon;
  final Color color, bg;
  final VoidCallback onTap;
  const _InputIcon({required this.icon, required this.color, required this.bg, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 44, height: 44,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 22),
    ),
  );
}

Widget _sheetHandle(AppColors c) => Container(
  width: 40, height: 4,
  decoration: BoxDecoration(
    color:        c.text3.withOpacity(0.3),
    borderRadius: BorderRadius.circular(2),
  ),
);