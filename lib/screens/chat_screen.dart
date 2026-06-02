import 'dart:math';
import 'package:dummy_app/screens/notification_states_screen.dart';
import 'package:dummy_app/screens/notifications_screen.dart';
import 'package:dummy_app/screens/student_selector_screen.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import '../providers/message_provider.dart';
import '../services/database_service.dart';
import 'contact_profile_screen.dart';

// // ─────────────────────────────────────────────────────────────────────────────
// //  ChatScreen
// // ─────────────────────────────────────────────────────────────────────────────
class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;

  const ChatScreen({super.key, required this.chatId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}
//
class _ChatScreenState extends ConsumerState<ChatScreen> with TickerProviderStateMixin {
  final _controller  = TextEditingController();
  final _scrollCtrl  = ScrollController();
  final _imagePicker = ImagePicker();
//
  bool _showDropdown = false;
  bool _showEmoji    = false;
  bool _isRecording  = false;
  bool _isPinned     = true;

//   // Recording waveform
  late AnimationController _waveCtrl;
  final List<double> _waveBars = List.generate(28, (_) => 0.15);
  final _rng = Random();

//   @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    )..addListener(_tickWave);
  }
//
  void _tickWave() {
    if (!_isRecording) return;
    setState(() {
      for (int i = 0; i < _waveBars.length - 1; i++) _waveBars[i] = _waveBars[i + 1];
      _waveBars[_waveBars.length - 1] = 0.15 + _rng.nextDouble() * 0.85;
    });
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_isRecording && mounted) _waveCtrl.forward(from: 0);
    });
  }
//
  @override
  void dispose() {
    _controller.dispose();
    _scrollCtrl.dispose();
    _waveCtrl.dispose();
    super.dispose();
  }
//
//   // ── Helpers ─────────────────────────────────────────────────────────────────
  bool get _isTyping => _controller.text.trim().isNotEmpty;

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 80), () {
      if (!_scrollCtrl.hasClients) return;
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }
//
//   // ── Send text via provider ───────────────────────────────────────────────────
//   Future<void> _sendMessage(WidgetRef ref) async {
//     final text = _controller.text.trim();
//     if (text.isEmpty) return;
//
//     await ref.read(messageProvider(widget.chatId).notifier).sendMessage(
//       text: text,
//       type: MessageType.text,
//     );
//
//     _controller.clear();
//     _scrollToBottom();
//   }
//
//   // ── Delete / Pin / React ─────────────────────────────────────────────────────
//   Future<void> _deleteMessage(ChatMessage msg) async {
//     // For now, just mark as deleted locally
//     // In a full implementation, send delete event to backend
//     await DatabaseService.instance.deleteMessage(msg.id);
//   }
//
//   void _pinMessage(ChatMessage msg) {
//     // Pin/unpin logic - implement with backend sync if needed
//   }
//
//   void _setReaction(ChatMessage msg, String emoji) {
//     // Reaction logic - implement with backend sync if needed
//   }
//
//   // ── Forward ──────────────────────────────────────────────────────────────────
//   void _forwardMessage(ChatMessage msg) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: AppColors.of(context).bg2,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
//       builder: (_) => _ForwardSheet(
//         msg: msg,
//         chats: SampleData.chats,
//         onForward: (chatIds) {
//           Navigator.pop(context);
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Forwarded to ${chatIds.length} chat${chatIds.length > 1 ? 's' : ''}'),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   // ── Recording ────────────────────────────────────────────────────────────────
//   void _startRecording() {
//     setState(() {
//       _isRecording = true;
//       for (int i = 0; i < _waveBars.length; i++) _waveBars[i] = 0.15;
//     });
//     _waveCtrl.forward(from: 0);
//     showModalBottomSheet(
//       context: context,
//       isDismissible: false,
//       backgroundColor: Colors.transparent,
//       builder: (_) => _RecordingSheet(
//         waveBars: _waveBars,
//         onStop: _stopRecording,
//         onCancel: _cancelRecording,
//       ),
//     );
//   }
//
//   void _stopRecording() {
//     _waveCtrl.stop();
//     setState(() => _isRecording = false);
//     Navigator.of(context, rootNavigator: true).pop();
//     _addMessage(ChatMessage(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       text: '', isMe: true, time: DateTime.now(),
//       type: MessageType.audio, status: MessageStatus.sent,
//       audioDuration: 3 + _rng.nextInt(20),
//       audioWave: List.generate(40, (_) => 0.1 + _rng.nextDouble() * 0.9),
//     ));
//   }
//
//   void _cancelRecording() {
//     _waveCtrl.stop();
//     setState(() => _isRecording = false);
//     Navigator.of(context, rootNavigator: true).pop();
//   }
//
//   // ── Tap-to-record (single tap mic) ──────────────────────────────────────────
//   void _tapRecordVoice() {
//     showModalBottomSheet(
//       context: context,
//       isDismissible: false,
//       backgroundColor: Colors.transparent,
//       builder: (_) => _TapRecordSheet(
//         rng: _rng,
//         onDone: (dur, wave) {
//           Navigator.pop(context);
//           _addMessage(ChatMessage(
//             id: DateTime.now().millisecondsSinceEpoch.toString(),
//             text: '', isMe: true, time: DateTime.now(),
//             type: MessageType.audio, status: MessageStatus.sent,
//             audioDuration: dur,
//             audioWave: wave,
//           ));
//         },
//         onCancel: () => Navigator.pop(context),
//       ),
//     );
//   }
//
//   // ── Camera ───────────────────────────────────────────────────────────────────
//   Future<void> _openCamera() async {
//     final xfile = await _imagePicker.pickImage(
//       source: ImageSource.camera,
//       imageQuality: 85,
//     );
//     if (xfile == null || !mounted) return;
//     _addMessage(ChatMessage(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       text: '', isMe: true, time: DateTime.now(),
//       type: MessageType.image, status: MessageStatus.sent,
//       localPath: xfile.path,
//     ));
//   }
//
//   // ── File / Gallery / Audio pickers ──────────────────────────────────────────
//   Future<void> _pickDocument() async {
//     final result = await FilePicker.pickFiles(
//       type: FileType.custom,
//       allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt'],
//     );
//     if (result == null || !mounted) return;
//     final f = result.files.first;
//     _addMessage(ChatMessage(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       text: f.name, isMe: true, time: DateTime.now(),
//       type: MessageType.file, status: MessageStatus.sent,
//       fileName: f.name,
//       fileSize: (f.size / (1024 * 1024)),
//       localPath: f.path,
//     ));
//   }
//
//   Future<void> _pickGalleryImages() async {
//     final files = await _imagePicker.pickMultiImage(imageQuality: 85);
//     if (files.isEmpty || !mounted) return;
//     for (final xfile in files) {
//       _addMessage(ChatMessage(
//         id: '${DateTime.now().millisecondsSinceEpoch}_${xfile.name}',
//         text: '', isMe: true, time: DateTime.now(),
//         type: MessageType.image, status: MessageStatus.sent,
//         localPath: xfile.path,
//       ));
//     }
//   }
//
//   Future<void> _pickAudioFile() async {
//     final result = await FilePicker.pickFiles(
//       type: FileType.audio,
//     );
//     if (result == null || !mounted) return;
//     final f = result.files.first;
//     _addMessage(ChatMessage(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       text: '', isMe: true, time: DateTime.now(),
//       type: MessageType.audio, status: MessageStatus.sent,
//       fileName: f.name,
//       audioDuration: 30 + _rng.nextInt(120),
//       audioWave: List.generate(40, (_) => 0.1 + _rng.nextDouble() * 0.9),
//       localPath: f.path,
//     ));
//   }
//
//   // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Consumer(
        builder: (context, ref, _) {
          return SizedBox(height: 10,);
        });
  }

//         // Watch messages from provider
//         final messages = ref.watch(messageProvider(widget.chatId));
//
//         return GestureDetector(
//           onTap: () {
//             if (_showDropdown) setState(() => _showDropdown = false);
//             if (_showEmoji)    setState(() => _showEmoji    = false);
//           },
//           child: Scaffold(
//             backgroundColor: AppColors.of(context).bg2,
//             // Use Stack as root so the dropdown floats above everything
//             body: Stack(
//               children: [
//                 Column(
//                   children: [
//                     _buildHeader(context),
//                     Divider(height: 0.5, color: AppColors.of(context).divider, indent: 90),
//                     if (_isPinned) _buildPinBar(),
//                     Divider(height: 0.5, color: AppColors.of(context).divider, indent: 90),
//                     Expanded(
//                       child: Container(
//                         color: AppColors.of(context).bg,
//                         child: ListView.builder(
//                           controller: _scrollCtrl,
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 8,
//                           ),
//                           itemCount: messages.length + 1,
//                           itemBuilder: (ctx, i) {
//                             if (i == 0) {
//                               return const _DateChip(label: 'TODAY');
//                             }
//
//                             final msg = messages[i - 1];
//                             // Show pending indicator for messages awaiting send
//                             final isPending = msg.status == MessageStatus.sent && msg.isMe;
//
//                             return _MessageBubble(
//                               msg: msg,
//                               isPending: isPending,
//                               onDelete: () => _deleteMessage(msg),
//                               onReact: (e) => _setReaction(msg, e),
//                               onPin: () => _pinMessage(msg),
//                               onForward: () => _forwardMessage(msg),
//                             );
//                           },
//                         ),
//                       ),
//                     ),
//                     _buildInputBar(context, ref),
//                     if (_showEmoji) _buildEmojiPicker(),
//                   ],
//                 ),
//
//                 // ── Dropdown floats over everything via Overlay-level Stack ──────
//                 if (_showDropdown)
//                   Positioned(
//                     // header height ≈ SafeArea(~44) + 10 top pad + ~56 row = ~110
//                     top: MediaQuery.of(context).padding.top + 60,
//                     right: 4,
//                 child: Material(
//                   color: Colors.transparent,
//                   elevation: 24,
//                   child: _ChatDropdown(
//                     onClose: () => setState(() => _showDropdown = false),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ── Emoji picker ─────────────────────────────────────────────────────────────
//   Widget _buildEmojiPicker() {
//     return SizedBox(
//       height: 300,
//       child: EmojiPicker(
//         onEmojiSelected: (_, emoji) =>
//             setState(() => _controller.text += emoji.emoji),
//         config:  Config(
//           emojiViewConfig: EmojiViewConfig(emojiSizeMax: 28, columns: 8),
//           categoryViewConfig: CategoryViewConfig(
//             initCategory: Category.SMILEYS,
//             indicatorColor: AppColors.of(context).green,
//             iconColorSelected: AppColors.of(context).green,
//             categoryIcons: CategoryIcons(
//               recentIcon:   Icons.access_time,
//               smileyIcon:   Icons.emoji_emotions_outlined,
//               animalIcon:   Icons.pets_outlined,
//               foodIcon:     Icons.fastfood_outlined,
//               activityIcon: Icons.sports_soccer_outlined,
//               travelIcon:   Icons.flight_outlined,
//               objectIcon:   Icons.lightbulb_outlined,
//               symbolIcon:   Icons.tag,
//               flagIcon:     Icons.flag_outlined,
//             ),
//           ),
//           bottomActionBarConfig: BottomActionBarConfig(
//             showSearchViewButton: true,
//             showBackspaceButton:  true,
//           ),
//           searchViewConfig: SearchViewConfig(hintText: 'Search emoji'),
//         ),
//       ),
//     );
//   }
//
//   // ── Header (no dropdown here — it's in the root Stack) ──────────────────────
//   Widget _buildHeader(BuildContext context) {
//     return SafeArea(
//       bottom: false,
//       child: Container(
//         color: AppColors.of(context).bg2,
//         child: Padding(
//           padding: const EdgeInsets.only(top: 10, bottom: 4),
//           child: Row(
//             children: [
//               IconButton(
//                 icon: Icon(Icons.arrow_back, color: AppColors.of(context).text),
//                 onPressed: () => Navigator.pop(context),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.push(context,
//                     MaterialPageRoute(builder: (_) => const ContactProfileScreen())),
//                 child: const WAAvatar(emoji: '🙎‍♀️', size: 40, isOnline: true),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: GestureDetector(
//                   onTap: () => Navigator.push(context,
//                       MaterialPageRoute(builder: (_) => const ContactProfileScreen())),
//                   child:  Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text('Jenny ❤️', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.of(context).text)),
//                       Text('online',   style: TextStyle(fontSize: 13, color: AppColors.of(context).green)),
//                     ],
//                   ),
//                 ),
//               ),
//               IconButton(
//                 icon: Icon(
//                   Icons.notifications_active,
//                   color: AppColors.of(context).text2,
//                 ),
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => const StudentSelectorScreen(),
//                     ),
//                   );
//                 },
//               ),
//               IconButton(icon: Icon(Icons.call_outlined,     color: AppColors.of(context).text2), onPressed: () {}),
//               IconButton(
//                 icon: Icon(Icons.more_vert, color: AppColors.of(context).text2),
//                 onPressed: () => setState(() => _showDropdown = !_showDropdown),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ── Pin bar ──────────────────────────────────────────────────────────────────
//   Widget _buildPinBar() {
//     return Container(
//       color: AppColors.of(context).bg2,
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: Row(
//         children: [
//           Icon(Icons.push_pin, size: 16, color: AppColors.of(context).green),
//           const SizedBox(width: 10),
//            Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text('📍 Meet me at the mall', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.of(context).text)),
//                 Text('Hill Valley Mall, Sat 8pm', style: TextStyle(fontSize: 12, color: AppColors.of(context).text3)),
//               ],
//             ),
//           ),
//           IconButton(
//             icon: Icon(Icons.close, color: AppColors.of(context).text2),
//             onPressed: () => setState(() => _isPinned = false),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ── Input bar ────────────────────────────────────────────────────────────────
//   Widget _buildInputBar(BuildContext context, WidgetRef ref) {
//     return Container(
//       color: AppColors.of(context).bg2,
//       padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
//       child: Row(
//         children: [
//           Expanded(
//             child: Container(
//               constraints: const BoxConstraints(maxHeight: 120),
//               decoration: BoxDecoration(
//                 color: AppColors.of(context).bg3,
//                 borderRadius: BorderRadius.circular(25),
//               ),
//               child: Row(
//                 children: [
//                   IconButton(
//                     icon: Icon(Icons.emoji_emotions_outlined, color: AppColors.of(context).text2),
//                     onPressed: () {
//                       FocusScope.of(context).unfocus();
//                       setState(() => _showEmoji = !_showEmoji);
//                     },
//                   ),
//                   Expanded(
//                     child: TextField(
//                       controller: _controller,
//                       maxLines: null,
//                       style: TextStyle(color: AppColors.of(context).text, fontSize: 15),
//                       decoration:  InputDecoration(
//                         hintText: 'Message',
//                         hintStyle: TextStyle(color: AppColors.of(context).text3, fontSize: 15),
//                         border: InputBorder.none,
//                         isDense: true,
//                       ),
//                       onSubmitted: (_) => _sendMessage(ref),
//                     ),
//                   ),
//                   IconButton(
//                     icon: Icon(Icons.attach_file, color: AppColors.of(context).text2),
//                     onPressed: () => AttachBottomSheet.show(
//                       context,
//                       onDocument:  _pickDocument,
//                       onGallery:   _pickGalleryImages,
//                       onAudio:     _pickAudioFile,
//                       onCamera:    _openCamera,
//                     ),
//                   ),
//                   // Camera icon — direct capture
//                   IconButton(
//                     icon: Icon(Icons.camera_alt_outlined, color: AppColors.of(context).text2),
//                     onPressed: _openCamera,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           // Mic: tap = record sheet; hold = hold-to-record; typing = send
//           GestureDetector(
//             onTap: () {
//               if (_isTyping) {
//                 _sendMessage(ref);
//               } else {
//                 _tapRecordVoice();
//               }
//             },
//             onLongPressStart: (_) { if (!_isTyping) _startRecording(); },
//             onLongPressEnd:   (_) { if (_isRecording) _stopRecording(); },
//             child: Container(
//               width: 44, height: 44,
//               decoration:  BoxDecoration(color: AppColors.of(context).green, shape: BoxShape.circle),
//               child: Icon(_isTyping ? Icons.send : Icons.mic, color: Colors.white, size: 20),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
}
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Tap-to-record sheet  (tap mic once → opens this sheet)
// // ─────────────────────────────────────────────────────────────────────────────
// class _TapRecordSheet extends StatefulWidget {
//   final Random rng;
//   final void Function(int dur, List<double> wave) onDone;
//   final VoidCallback onCancel;
//   const _TapRecordSheet({required this.rng, required this.onDone, required this.onCancel});
//
//   @override
//   State<_TapRecordSheet> createState() => _TapRecordSheetState();
// }
//
// class _TapRecordSheetState extends State<_TapRecordSheet> with SingleTickerProviderStateMixin {
//   bool _recording = false;
//   int _secs = 0;
//   final List<double> _bars = List.generate(32, (_) => 0.15);
//   late AnimationController _ctrl;
//
//   @override
//   void initState() {
//     super.initState();
//     _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 120))
//       ..addListener(_tick);
//     // Auto-start
//     _toggleRecord();
//   }
//
//   @override
//   void dispose() { _ctrl.dispose(); super.dispose(); }
//
//   void _tick() {
//     if (!_recording) return;
//     setState(() {
//       for (int i = 0; i < _bars.length - 1; i++) _bars[i] = _bars[i + 1];
//       _bars[_bars.length - 1] = 0.1 + widget.rng.nextDouble() * 0.9;
//     });
//     Future.delayed(const Duration(milliseconds: 120), () {
//       if (_recording && mounted) _ctrl.forward(from: 0);
//     });
//   }
//
//   void _toggleRecord() {
//     if (!_recording) {
//       setState(() => _recording = true);
//       _ctrl.forward(from: 0);
//       Stream.periodic(const Duration(seconds: 1), (i) => i + 1)
//           .takeWhile((_) => _recording)
//           .listen((s) { if (mounted) setState(() => _secs = s); });
//     } else {
//       _ctrl.stop();
//       setState(() => _recording = false);
//     }
//   }
//
//   String get _time =>
//       '${(_secs ~/ 60).toString().padLeft(2,'0')}:${(_secs % 60).toString().padLeft(2,'0')}';
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.fromLTRB(12, 0, 12, 24),
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(color: AppColors.of(context).bg2, borderRadius: BorderRadius.circular(20)),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Timer + status
//           Row(
//             children: [
//               if (_recording) const _PulsingDot(),
//               if (_recording) const SizedBox(width: 8),
//               Text(_time, style: TextStyle(
//                   color: _recording ? AppColors.of(context).red : AppColors.of(context).text2,
//                   fontSize: 16, fontWeight: FontWeight.w600)),
//               const SizedBox(width: 8),
//               Text(_recording ? 'Recording…' : 'Paused',
//                   style: TextStyle(color: AppColors.of(context).text2, fontSize: 14)),
//             ],
//           ),
//           const SizedBox(height: 16),
//           // Waveform
//           SizedBox(
//             height: 48,
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: _bars.map((h) => Expanded(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 1),
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 100),
//                     height: 4 + h * 40,
//                     decoration: BoxDecoration(
//                       color: _recording ? AppColors.of(context).green : AppColors.of(context).text3,
//                       borderRadius: BorderRadius.circular(3),
//                     ),
//                   ),
//                 ),
//               )).toList(),
//             ),
//           ),
//           const SizedBox(height: 20),
//           Row(
//             children: [
//               // Cancel
//               Expanded(
//                 child: OutlinedButton.icon(
//                   onPressed: widget.onCancel,
//                   icon: Icon(Icons.delete_outline, color: AppColors.of(context).red),
//                   label: Text('Cancel', style: TextStyle(color: AppColors.of(context).red)),
//                   style: OutlinedButton.styleFrom(
//                     side:  BorderSide(color: AppColors.of(context).red),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               // Pause / Resume
//               Expanded(
//                 child: OutlinedButton.icon(
//                   onPressed: _toggleRecord,
//                   icon: Icon(_recording ? Icons.pause : Icons.mic, color: AppColors.of(context).green),
//                   label: Text(_recording ? 'Pause' : 'Resume',
//                       style: TextStyle(color: AppColors.of(context).green)),
//                   style: OutlinedButton.styleFrom(
//                     side:  BorderSide(color: AppColors.of(context).green),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               // Send
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: _secs == 0 ? null : () {
//                     _ctrl.stop();
//                     final wave = List.generate(40, (_) => 0.1 + widget.rng.nextDouble() * 0.9);
//                     widget.onDone(_secs, wave);
//                   },
//                   icon: const Icon(Icons.send, color: Colors.white),
//                   label: const Text('Send', style: TextStyle(color: Colors.white)),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.of(context).green,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Hold-to-record sheet
// // ─────────────────────────────────────────────────────────────────────────────
// class _RecordingSheet extends StatefulWidget {
//   final List<double> waveBars;
//   final VoidCallback onStop;
//   final VoidCallback onCancel;
//   const _RecordingSheet({required this.waveBars, required this.onStop, required this.onCancel});
//   @override
//   State<_RecordingSheet> createState() => _RecordingSheetState();
// }
// class _RecordingSheetState extends State<_RecordingSheet> {
//   int _secs = 0;
//   late final _timer = Stream.periodic(const Duration(seconds: 1), (i) => i + 1)
//       .listen((s) { if (mounted) setState(() => _secs = s); });
//   @override
//   void dispose() { _timer.cancel(); super.dispose(); }
//   String get _time =>
//       '${(_secs ~/ 60).toString().padLeft(2,'0')}:${(_secs % 60).toString().padLeft(2,'0')}';
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.fromLTRB(12, 0, 12, 24),
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(color: AppColors.of(context).bg2, borderRadius: BorderRadius.circular(20)),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             children: [
//               const _PulsingDot(),
//               const SizedBox(width: 8),
//               Text(_time, style: TextStyle(color: AppColors.of(context).red, fontSize: 16, fontWeight: FontWeight.w600)),
//               const SizedBox(width: 8),
//               Text('Recording…', style: TextStyle(color: AppColors.of(context).text2, fontSize: 14)),
//             ],
//           ),
//           const SizedBox(height: 16),
//           SizedBox(
//             height: 48,
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: widget.waveBars.map((h) => Expanded(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 1),
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 100),
//                     height: 4 + h * 40,
//                     decoration: BoxDecoration(color: AppColors.of(context).green, borderRadius: BorderRadius.circular(3)),
//                   ),
//                 ),
//               )).toList(),
//             ),
//           ),
//           const SizedBox(height: 20),
//           Row(
//             children: [
//               Expanded(
//                 child: OutlinedButton.icon(
//                   onPressed: widget.onCancel,
//                   icon: Icon(Icons.delete_outline, color: AppColors.of(context).red),
//                   label: Text('Cancel', style: TextStyle(color: AppColors.of(context).red)),
//                   style: OutlinedButton.styleFrom(
//                     side:  BorderSide(color: AppColors.of(context).red),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: widget.onStop,
//                   icon: const Icon(Icons.send, color: Colors.white),
//                   label: const Text('Send', style: TextStyle(color: Colors.white)),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.of(context).green,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _PulsingDot extends StatefulWidget {
//   const _PulsingDot();
//   @override
//   State<_PulsingDot> createState() => _PulsingDotState();
// }
// class _PulsingDotState extends State<_PulsingDot> with SingleTickerProviderStateMixin {
//   late final _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..repeat(reverse: true);
//   @override void dispose() { _ctrl.dispose(); super.dispose(); }
//   @override
//   Widget build(BuildContext context) => FadeTransition(
//     opacity: _ctrl,
//     child: Container(width: 10, height: 10,
//         decoration:  BoxDecoration(color: AppColors.of(context).red, shape: BoxShape.circle)),
//   );
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Forward sheet
// // ─────────────────────────────────────────────────────────────────────────────
// class _ForwardSheet extends StatefulWidget {
//   final ChatMessage msg;
//   final List<Chat> chats;
//   final void Function(List<String>) onForward;
//   const _ForwardSheet({required this.msg, required this.chats, required this.onForward});
//   @override
//   State<_ForwardSheet> createState() => _ForwardSheetState();
// }
// class _ForwardSheetState extends State<_ForwardSheet> {
//   final Set<String> _selected = {};
//
//   @override
//   Widget build(BuildContext context) {
//     return DraggableScrollableSheet(
//       initialChildSize: 0.65,
//       minChildSize: 0.4,
//       maxChildSize: 0.9,
//       expand: false,
//       builder: (_, sc) => Container(
//         decoration:  BoxDecoration(
//           color: AppColors.of(context).bg2,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//         ),
//         child: Column(
//           children: [
//             const SizedBox(height: 12),
//             Container(width: 36, height: 4,
//                 decoration: BoxDecoration(color: AppColors.of(context).bg4, borderRadius: BorderRadius.circular(2))),
//             const SizedBox(height: 12),
//              Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16),
//               child: Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text('Forward to', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.of(context).text)),
//               ),
//             ),
//             const SizedBox(height: 8),
//             // Preview of the message being forwarded
//             Container(
//               margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: AppColors.of(context).bg3,
//                 borderRadius: BorderRadius.circular(8),
//                 border:  Border(left: BorderSide(color: AppColors.of(context).green, width: 3)),
//               ),
//               child: Row(
//                 children: [
//                   Icon(Icons.forward, color: AppColors.of(context).green, size: 16),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       widget.msg.type == MessageType.text
//                           ? (widget.msg.text.isEmpty ? 'Message' : widget.msg.text)
//                           : _typeLabel(widget.msg.type),
//                       style: TextStyle(fontSize: 13, color: AppColors.of(context).text2),
//                       maxLines: 2, overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Divider(color: AppColors.of(context).bg3),
//             Expanded(
//               child: ListView.builder(
//                 controller: sc,
//                 itemCount: widget.chats.length,
//                 itemBuilder: (_, i) {
//                   final chat = widget.chats[i];
//                   final selected = _selected.contains(chat.id);
//                   return ListTile(
//                     leading: CircleAvatar(
//                       backgroundColor: AppColors.of(context).bg3,
//                       child: Text(chat.avatar, style: const TextStyle(fontSize: 20)),
//                     ),
//                     title: Text(chat.name, style: TextStyle(color: AppColors.of(context).text)),
//                     subtitle: Text(chat.lastMessage,
//                         maxLines: 1, overflow: TextOverflow.ellipsis,
//                         style: TextStyle(fontSize: 12, color: AppColors.of(context).text3)),
//                     trailing: AnimatedContainer(
//                       duration: const Duration(milliseconds: 150),
//                       width: 24, height: 24,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: selected ? AppColors.of(context).green : Colors.transparent,
//                         border: Border.all(color: selected ? AppColors.of(context).green : AppColors.of(context).text3, width: 2),
//                       ),
//                       child: selected
//                           ? const Icon(Icons.check, color: Colors.white, size: 14)
//                           : null,
//                     ),
//                     onTap: () => setState(() {
//                       selected ? _selected.remove(chat.id) : _selected.add(chat.id);
//                     }),
//                   );
//                 },
//               ),
//             ),
//             if (_selected.isNotEmpty)
//               Padding(
//                 padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).padding.bottom + 12),
//                 child: SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton.icon(
//                     onPressed: () => widget.onForward(_selected.toList()),
//                     icon: const Icon(Icons.send, color: Colors.white),
//                     label: Text(
//                       'Forward to ${_selected.length} chat${_selected.length > 1 ? 's' : ''}',
//                       style: const TextStyle(color: Colors.white),
//                     ),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.of(context).green,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   String _typeLabel(MessageType t) {
//     switch (t) {
//       case MessageType.image:   return '📷 Photo';
//       case MessageType.audio:   return '🎵 Voice message';
//       case MessageType.video:   return '🎬 Video';
//       case MessageType.file:    return '📄 Document';
//       case MessageType.link:    return '🔗 Link';
//       default:                  return 'Message';
//     }
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Dropdown  (z-index fixed — rendered in root Stack with high elevation)
// // ─────────────────────────────────────────────────────────────────────────────
// class _ChatDropdown extends StatelessWidget {
//   final VoidCallback onClose;
//   const _ChatDropdown({required this.onClose});
//
//   static const _items = [
//     {'label': 'Search',             'icon': Icons.search},
//     {'label': 'Pinned Messages',    'icon': Icons.push_pin_outlined},
//     {'label': 'Mute Notifications', 'icon': Icons.volume_off_outlined},
//     {'label': 'Media & links',      'icon': Icons.perm_media_outlined},
//     {'label': 'Report',             'icon': Icons.flag_outlined},
//     {'label': 'Leave group',        'icon': Icons.exit_to_app, 'danger': true},
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 210,
//       decoration: BoxDecoration(
//         color: AppColors.of(context).bg2,
//         borderRadius: BorderRadius.circular(8),
//         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, spreadRadius: 2)],
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: _items.map((item) {
//           final isDanger = item['danger'] == true;
//           return InkWell(
//             onTap: onClose,
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
//               child: Row(
//                 children: [
//                   Icon(item['icon'] as IconData, size: 18,
//                       color: isDanger ? AppColors.of(context).red : AppColors.of(context).text2),
//                   const SizedBox(width: 12),
//                   Text(item['label'] as String,
//                       style: TextStyle(fontSize: 15,
//                           color: isDanger ? AppColors.of(context).red : AppColors.of(context).text)),
//                 ],
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Date chip
// // ─────────────────────────────────────────────────────────────────────────────
// class _DateChip extends StatelessWidget {
//   final String label;
//   const _DateChip({required this.label});
//   @override
//   Widget build(BuildContext context) => Center(
//     child: Container(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//       decoration: BoxDecoration(color: AppColors.of(context).bg3, borderRadius: BorderRadius.circular(10)),
//       child: Text(label, style: TextStyle(fontSize: 12, color: AppColors.of(context).text2)),
//     ),
//   );
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Message bubble router
// // ─────────────────────────────────────────────────────────────────────────────
// class _MessageBubble extends StatelessWidget {
//   final ChatMessage msg;
//   final bool isPending;
//   final VoidCallback onDelete;
//   final ValueChanged<String> onReact;
//   final VoidCallback onPin;
//   final VoidCallback onForward;
//
//   const _MessageBubble({
//     required this.msg,
//     this.isPending = false,
//     required this.onDelete,
//     required this.onReact,
//     required this.onPin,
//     required this.onForward,
//   });
//
//   String _fmt(DateTime t) =>
//       '${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}';
//
//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
//       child: Container(
//         constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.76),
//         margin: const EdgeInsets.symmetric(vertical: 3),
//         child: _buildContent(context),
//       ),
//     );
//   }
//
//   Widget _buildContent(BuildContext context) {
//     final time = _fmt(msg.time);
//     switch (msg.type) {
//       case MessageType.image:
//         return _ImageBubble(msg: msg, fmtTime: time, isPending: isPending, onDelete: onDelete, onReact: onReact, onPin: onPin, onForward: onForward);
//       case MessageType.file:
//         return _FileBubble(msg: msg, fmtTime: time, isPending: isPending, onDelete: onDelete, onReact: onReact, onPin: onPin, onForward: onForward);
//       case MessageType.link:
//         return _LinkBubble(msg: msg, fmtTime: time, isPending: isPending, onDelete: onDelete, onReact: onReact, onPin: onPin, onForward: onForward);
//       case MessageType.deleted:
//         return _DeletedBubble(msg: msg, fmtTime: time);
//       case MessageType.audio:
//         return _AudioBubble(msg: msg, fmtTime: time, isPending: isPending, onDelete: onDelete, onReact: onReact, onPin: onPin, onForward: onForward);
//       case MessageType.video:
//         return _VideoBubble(msg: msg, fmtTime: time, isPending: isPending, onDelete: onDelete, onReact: onReact, onPin: onPin, onForward: onForward);
//       default:
//         return _TextBubble(msg: msg, fmtTime: time, isPending: isPending, onDelete: onDelete, onReact: onReact, onPin: onPin, onForward: onForward);
//     }
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Shared long-press options  (used by ALL bubble types)
// // ─────────────────────────────────────────────────────────────────────────────
// void _showMessageOptions(
//     BuildContext context, {
//       required ChatMessage msg,
//       required VoidCallback onDelete,
//       required ValueChanged<String> onReact,
//       required VoidCallback onPin,
//       required VoidCallback onForward,
//     }) {
//   showModalBottomSheet(
//     context: context,
//     backgroundColor: AppColors.of(context).bg2,
//     shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
//     builder: (_) => Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         // Reaction strip
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 14),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: ['👍','❤️','😂','😮','😢','🙏','🔥','👏'].map((e) {
//               final selected = msg.reaction == e;
//               return GestureDetector(
//                 onTap: () { onReact(e); Navigator.pop(context); },
//                 child: Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: selected
//                       ? BoxDecoration(color: AppColors.of(context).green.withOpacity(0.2), borderRadius: BorderRadius.circular(20))
//                       : null,
//                   child: Text(e, style: const TextStyle(fontSize: 26)),
//                 ),
//               );
//             }).toList(),
//           ),
//         ),
//         Divider(height: 1, color: AppColors.of(context).bg3),
//         ListTile(
//           leading: Icon(Icons.reply, color: AppColors.of(context).text2),
//           title: Text('Reply', style: TextStyle(color: AppColors.of(context).text)),
//           onTap: () => Navigator.pop(context),
//         ),
//         ListTile(
//           leading: Icon(Icons.copy, color: AppColors.of(context).text2),
//           title: Text('Copy', style: TextStyle(color: AppColors.of(context).text)),
//           onTap: () => Navigator.pop(context),
//         ),
//         // ── Forward ──
//         ListTile(
//           leading: Icon(Icons.forward, color: AppColors.of(context).text2),
//           title: Text('Forward', style: TextStyle(color: AppColors.of(context).text)),
//           onTap: () { Navigator.pop(context); onForward(); },
//         ),
//         ListTile(
//           leading: Icon(msg.isPinned ? Icons.push_pin : Icons.push_pin_outlined, color: AppColors.of(context).text2),
//           title: Text(msg.isPinned ? 'Unpin' : 'Pin', style: TextStyle(color: AppColors.of(context).text)),
//           onTap: () { onPin(); Navigator.pop(context); },
//         ),
//         ListTile(
//           leading: Icon(Icons.delete_outline, color: AppColors.of(context).red),
//           title: Text('Delete', style: TextStyle(color: AppColors.of(context).red)),
//           onTap: () { onDelete(); Navigator.pop(context); },
//         ),
//         ListTile(
//           leading: Icon(Icons.flag_outlined, color: AppColors.of(context).text2),
//           title: Text('Report', style: TextStyle(color: AppColors.of(context).text)),
//           onTap: () {
//             Navigator.pop(context);
//             _showReportDialog(context);
//           },
//         ),
//         const SizedBox(height: 8),
//       ],
//     ),
//   );
// }
//
// void _showReportDialog(BuildContext context) {
//   final ctrl = TextEditingController();
//   showDialog(
//     context: context,
//     builder: (_) => AlertDialog(
//       backgroundColor: AppColors.of(context).bg2,
//       title: Text('Report Message', style: TextStyle(color: AppColors.of(context).text)),
//       content: TextField(
//         controller: ctrl,
//         style: TextStyle(color: AppColors.of(context).text),
//         decoration:  InputDecoration(
//           hintText: 'Reason (optional)',
//           hintStyle: TextStyle(color: AppColors.of(context).text3),
//         ),
//       ),
//       actions: [
//         TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
//         ElevatedButton(
//           onPressed: () => Navigator.pop(context),
//           style: ElevatedButton.styleFrom(backgroundColor: AppColors.of(context).green),
//           child: const Text('Submit', style: TextStyle(color: Colors.white)),
//         ),
//       ],
//     ),
//   );
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Bubble shell
// // ─────────────────────────────────────────────────────────────────────────────
// class _BubbleShell extends StatelessWidget {
//   final ChatMessage msg;
//   final Widget child;
//   const _BubbleShell({required this.msg, required this.child});
//
//   @override
//   Widget build(BuildContext context) => Container(
//     padding: const EdgeInsets.fromLTRB(10, 7, 10, 5),
//     decoration: BoxDecoration(
//       color: msg.isMe ? AppColors.of(context).msgOut : AppColors.of(context).msgIn,
//       borderRadius: BorderRadius.only(
//         topLeft:     const Radius.circular(8),
//         topRight:    const Radius.circular(8),
//         bottomLeft:  Radius.circular(msg.isMe ? 8 : 0),
//         bottomRight: Radius.circular(msg.isMe ? 0 : 8),
//       ),
//       border: msg.isPinned
//           ?  Border(left: BorderSide(color: AppColors.of(context).green, width: 3))
//           : null,
//     ),
//     child: child,
//   );
// }
//
// Widget _metaRow(BuildContext context, ChatMessage msg, String time, {bool isPending = false}) => Row(
//   mainAxisSize: MainAxisSize.min,
//   children: [
//     if (isPending)
//       Padding(
//         padding: const EdgeInsets.only(right: 3),
//         child: Icon(Icons.schedule, size: 11, color: AppColors.of(context).text3),
//       ),
//     Text(time, style: TextStyle(fontSize: 11, color: AppColors.of(context).text3)),
//     if (msg.isMe) ...[const SizedBox(width: 3), MessageTicks(status: msg.status)],
//   ],
// );
//
// Widget _reactionBadge(BuildContext context, ChatMessage msg) {
//   if (msg.reaction == null) return const SizedBox.shrink();
//   return Padding(
//     padding: const EdgeInsets.only(top: 2, left: 6, right: 6),
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//       decoration: BoxDecoration(color: AppColors.of(context).bg3, borderRadius: BorderRadius.circular(12)),
//       child: Text(msg.reaction!, style: const TextStyle(fontSize: 16)),
//     ),
//   );
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Text bubble
// // ─────────────────────────────────────────────────────────────────────────────
// class _TextBubble extends StatelessWidget {
//   final ChatMessage msg;
//   final String fmtTime;
//   final bool isPending;
//   final VoidCallback onDelete;
//   final ValueChanged<String> onReact;
//   final VoidCallback onPin;
//   final VoidCallback onForward;
//
//   const _TextBubble({required this.msg, required this.fmtTime, this.isPending = false, required this.onDelete,
//     required this.onReact, required this.onPin, required this.onForward});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onLongPress: () => _showMessageOptions(context,
//           msg: msg, onDelete: onDelete, onReact: onReact, onPin: onPin, onForward: onForward),
//       child: Column(
//         crossAxisAlignment: msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//         children: [
//           _BubbleShell(
//             msg: msg,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: [
//                 Text(msg.text, style: TextStyle(fontSize: 15, color: AppColors.of(context).text, height: 1.4)),
//                 const SizedBox(height: 2),
//                 _metaRow(context, msg, fmtTime, isPending: isPending),
//               ],
//             ),
//           ),
//           _reactionBadge(context, msg),
//         ],
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Image bubble
// // ─────────────────────────────────────────────────────────────────────────────
// class _ImageBubble extends StatelessWidget {
//   final ChatMessage msg;
//   final String fmtTime;
//   final bool isPending;
//   final VoidCallback onDelete;
//   final ValueChanged<String> onReact;
//   final VoidCallback onPin;
//   final VoidCallback onForward;
//
//   const _ImageBubble({required this.msg, required this.fmtTime, this.isPending = false, required this.onDelete,
//     required this.onReact, required this.onPin, required this.onForward});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onLongPress: () => _showMessageOptions(context,
//           msg: msg, onDelete: onDelete, onReact: onReact, onPin: onPin, onForward: onForward),
//       child: Column(
//         crossAxisAlignment: msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//         children: [
//           _BubbleShell(
//             msg: msg,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 GestureDetector(
//                   onTap: () => Navigator.push(context,
//                       MaterialPageRoute(builder: (_) => _FullScreenImageViewer(localPath: msg.localPath))),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(6),
//                     child: Container(
//                       width: 200, height: 150,
//                       color: AppColors.of(context).bg4,
//                       child: msg.localPath != null
//                           ? Image.asset(msg.localPath!, fit: BoxFit.cover,
//                           errorBuilder: (_, __, ___) =>
//                           const Center(child: Text('🏙️', style: TextStyle(fontSize: 48))))
//                           : const Center(child: Text('🏙️', style: TextStyle(fontSize: 48))),
//                     ),
//                   ),
//                 ),
//                 if (msg.text.isNotEmpty)
//                   Padding(padding: const EdgeInsets.only(top: 6),
//                       child: Text(msg.text, style: TextStyle(fontSize: 15, color: AppColors.of(context).text))),
//                 const SizedBox(height: 2),
//                 _metaRow(context, msg, fmtTime, isPending: isPending),
//               ],
//             ),
//           ),
//           _reactionBadge(context, msg),
//         ],
//       ),
//     );
//   }
// }
//
// class _FullScreenImageViewer extends StatelessWidget {
//   final String? localPath;
//   const _FullScreenImageViewer({this.localPath});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         backgroundColor: Colors.black,
//         iconTheme: const IconThemeData(color: Colors.white),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.download, color: Colors.white),
//             onPressed: () {
//               ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Image saved to gallery')));
//             },
//           ),
//           IconButton(icon: const Icon(Icons.share, color: Colors.white), onPressed: () {}),
//         ],
//       ),
//       body: Center(
//         child: InteractiveViewer(
//           minScale: 0.5, maxScale: 4.0,
//           child: localPath != null
//               ? Image.asset(localPath!, errorBuilder: (_, __, ___) =>
//           const Text('🏙️', style: TextStyle(fontSize: 120)))
//               : const Text('🏙️', style: TextStyle(fontSize: 120)),
//         ),
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  File bubble
// // ─────────────────────────────────────────────────────────────────────────────
// class _FileBubble extends StatelessWidget {
//   final ChatMessage msg;
//   final String fmtTime;
//   final bool isPending;
//   final VoidCallback onDelete;
//   final ValueChanged<String> onReact;
//   final VoidCallback onPin;
//   final VoidCallback onForward;
//
//   const _FileBubble({required this.msg, required this.fmtTime, this.isPending = false, required this.onDelete,
//     required this.onReact, required this.onPin, required this.onForward});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onLongPress: () => _showMessageOptions(context,
//           msg: msg, onDelete: onDelete, onReact: onReact, onPin: onPin, onForward: onForward),
//       child: Column(
//         crossAxisAlignment: msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//         children: [
//           _BubbleShell(
//             msg: msg,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: [
//                 GestureDetector(
//                   onTap: () => Navigator.push(context,
//                       MaterialPageRoute(builder: (_) => _FullScreenPdfViewer(fileName: msg.fileName ?? msg.text))),
//                   child: Container(
//                     padding: const EdgeInsets.all(10),
//                     decoration: BoxDecoration(color: AppColors.of(context).bg4, borderRadius: BorderRadius.circular(8)),
//                     child: Row(
//                       children: [
//                         Container(
//                           width: 42, height: 42,
//                           decoration: BoxDecoration(color: const Color(0xFFFF4444), borderRadius: BorderRadius.circular(10)),
//                           child: const Icon(Icons.picture_as_pdf, color: Colors.white, size: 22),
//                         ),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(msg.fileName ?? msg.text, overflow: TextOverflow.ellipsis,
//                                   style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.of(context).text)),
//                               Text('${msg.fileSize?.toStringAsFixed(1) ?? '?'} MB · PDF',
//                                   style: TextStyle(fontSize: 12, color: AppColors.of(context).text3)),
//                             ],
//                           ),
//                         ),
//                         Icon(Icons.open_in_new, color: AppColors.of(context).text2, size: 20),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 _metaRow(context, msg, fmtTime, isPending: isPending),
//               ],
//             ),
//           ),
//           _reactionBadge(context, msg),
//         ],
//       ),
//     );
//   }
// }
//
// class _FullScreenPdfViewer extends StatelessWidget {
//   final String fileName;
//   const _FullScreenPdfViewer({required this.fileName});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[200],
//       appBar: AppBar(
//         title: Text(fileName, style: const TextStyle(fontSize: 14), overflow: TextOverflow.ellipsis),
//         backgroundColor: const Color(0xFFFF4444),
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(icon: const Icon(Icons.download),
//               onPressed: () => ScaffoldMessenger.of(context)
//                   .showSnackBar(SnackBar(content: Text('$fileName downloaded')))),
//           IconButton(icon: const Icon(Icons.share), onPressed: () {}),
//         ],
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: ListView.builder(
//               padding: const EdgeInsets.all(12),
//               itemCount: 4,
//               itemBuilder: (_, i) => Container(
//                 margin: const EdgeInsets.only(bottom: 12),
//                 height: 400,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(4),
//                   boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)],
//                 ),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(Icons.picture_as_pdf, color: Color(0xFFFF4444), size: 48),
//                     const SizedBox(height: 12),
//                     Text('Page ${i + 1}', style: const TextStyle(fontSize: 18, color: Colors.grey)),
//                     const SizedBox(height: 8),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 32),
//                       child: Column(
//                         children: List.generate(6, (j) => Container(
//                           margin: const EdgeInsets.symmetric(vertical: 4),
//                           height: 10,
//                           decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(5)),
//                           width: j % 3 == 0 ? double.infinity : (j % 2 == 0 ? 200.0 : 250.0),
//                         )),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           Container(
//             color: Colors.white,
//             padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
//             child: SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 onPressed: () => ScaffoldMessenger.of(context)
//                     .showSnackBar(SnackBar(content: Text('$fileName downloaded'))),
//                 icon: const Icon(Icons.download),
//                 label: const Text('Download PDF'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFFFF4444), foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Video bubble
// // ─────────────────────────────────────────────────────────────────────────────
// class _VideoBubble extends StatelessWidget {
//   final ChatMessage msg;
//   final String fmtTime;
//   final bool isPending;
//   final VoidCallback onDelete;
//   final ValueChanged<String> onReact;
//   final VoidCallback onPin;
//   final VoidCallback onForward;
//
//   const _VideoBubble({required this.msg, required this.fmtTime, this.isPending = false, required this.onDelete,
//     required this.onReact, required this.onPin, required this.onForward});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onLongPress: () => _showMessageOptions(context,
//           msg: msg, onDelete: onDelete, onReact: onReact, onPin: onPin, onForward: onForward),
//       child: Column(
//         crossAxisAlignment: msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//         children: [
//           _BubbleShell(
//             msg: msg,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 GestureDetector(
//                   onTap: () => Navigator.push(context,
//                       MaterialPageRoute(builder: (_) => const _FullScreenVideoPlayer())),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(6),
//                     child: Stack(
//                       children: [
//                         Container(width: 200, height: 140, color: Colors.black87,
//                             child: const Center(child: Text('🎬', style: TextStyle(fontSize: 48)))),
//                         Positioned.fill(
//                           child: Center(
//                             child: Container(
//                               width: 48, height: 48,
//                               decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
//                               child: const Icon(Icons.play_arrow, color: Colors.white, size: 30),
//                             ),
//                           ),
//                         ),
//                         Positioned(
//                           bottom: 6, right: 8,
//                           child: Text(
//                             '0:${msg.audioDuration?.toString().padLeft(2,'0') ?? '15'}',
//                             style: const TextStyle(color: Colors.white, fontSize: 11),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 _metaRow(context, msg, fmtTime, isPending: isPending),
//               ],
//             ),
//           ),
//           _reactionBadge(context, msg),
//         ],
//       ),
//     );
//   }
// }
//
// class _FullScreenVideoPlayer extends StatefulWidget {
//   const _FullScreenVideoPlayer();
//   @override
//   State<_FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
// }
// class _FullScreenVideoPlayerState extends State<_FullScreenVideoPlayer> {
//   bool _playing = false;
//   double _pos = 0.0;
//
//   @override
//   void initState() {
//     super.initState();
//     SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//   }
//
//   @override
//   void dispose() {
//     SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           const Center(child: Text('🎬', style: TextStyle(fontSize: 100))),
//           Positioned(
//             top: 0, left: 0, right: 0,
//             child: AppBar(
//               backgroundColor: Colors.transparent,
//               iconTheme: const IconThemeData(color: Colors.white),
//               actions: [
//                 IconButton(icon: const Icon(Icons.download), color: Colors.white, onPressed: () {}),
//                 IconButton(icon: const Icon(Icons.share),    color: Colors.white, onPressed: () {}),
//               ],
//             ),
//           ),
//           Positioned(
//             bottom: 0, left: 0, right: 0,
//             child: Container(
//               padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
//                 ),
//               ),
//               child: Column(
//                 children: [
//                   Slider(
//                     value: _pos,
//                     onChanged: (v) => setState(() => _pos = v),
//                     activeColor: AppColors.of(context).green,
//                     inactiveColor: Colors.white24,
//                   ),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       IconButton(
//                         icon: const Icon(Icons.replay_10, color: Colors.white, size: 30),
//                         onPressed: () {},
//                       ),
//                       const SizedBox(width: 20),
//                       GestureDetector(
//                         onTap: () => setState(() => _playing = !_playing),
//                         child: Container(
//                           width: 56, height: 56,
//                           decoration:  BoxDecoration(
//                               color: AppColors.of(context).green, shape: BoxShape.circle),
//                           child: Icon(
//                             _playing ? Icons.pause : Icons.play_arrow,
//                             color: Colors.white, size: 32,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 20),
//                       IconButton(
//                         icon: const Icon(Icons.forward_10, color: Colors.white, size: 30),
//                         onPressed: () {},
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Audio bubble
// // ─────────────────────────────────────────────────────────────────────────────
// class _AudioBubble extends StatefulWidget {
//   final ChatMessage msg;
//   final String fmtTime;
//   final VoidCallback onDelete;
//   final ValueChanged<String> onReact;
//   final VoidCallback onPin;
//   final VoidCallback onForward;
//
//   const _AudioBubble({
//     required this.msg,
//     required this.fmtTime,
//     required this.onDelete,
//     required this.onReact,
//     required this.onPin,
//     required this.onForward,
//   });
//
//   @override
//   State<_AudioBubble> createState() => _AudioBubbleState();
// }
//
// class _AudioBubbleState extends State<_AudioBubble>
//     with SingleTickerProviderStateMixin {
//   bool _playing = false;
//   double _progress = 0.0;
//   late AnimationController _playCtrl;
//
//   @override
//   void initState() {
//     super.initState();
//     _playCtrl = AnimationController(
//       vsync: this,
//       duration: Duration(seconds: widget.msg.audioDuration ?? 10),
//     )..addListener(() {
//       if (mounted) setState(() => _progress = _playCtrl.value);
//       if (_playCtrl.isCompleted) {
//         setState(() {
//           _playing  = false;
//           _progress = 0;
//         });
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _playCtrl.dispose();
//     super.dispose();
//   }
//
//   void _togglePlay() {
//     setState(() => _playing = !_playing);
//     if (_playing) {
//       _playCtrl.forward(from: _progress);
//     } else {
//       _playCtrl.stop();
//     }
//   }
//
//   String _fmtDur(int s) =>
//       '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
//
//   @override
//   Widget build(BuildContext context) {
//     final dur       = widget.msg.audioDuration ?? 10;
//     final bars      = widget.msg.audioWave ?? List.generate(40, (_) => 0.5);
//     final remaining = (dur * (1 - _progress)).round();
//
//     return GestureDetector(
//       onLongPress: () => _showMessageOptions(
//         context,
//         msg:       widget.msg,
//         onDelete:  widget.onDelete,
//         onReact:   widget.onReact,
//         onPin:     widget.onPin,
//         onForward: widget.onForward,
//       ),
//       child: Column(
//         crossAxisAlignment:
//         widget.msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//         children: [
//           _BubbleShell(
//             msg: widget.msg,
//             child: Row(
//               children: [
//                 // Play / Pause
//                 GestureDetector(
//                   onTap: _togglePlay,
//                   child: Container(
//                     width: 40, height: 40,
//                     decoration:  BoxDecoration(
//                         color: AppColors.of(context).green, shape: BoxShape.circle),
//                     child: Icon(
//                       _playing ? Icons.pause : Icons.play_arrow,
//                       color: Colors.white, size: 22,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Waveform scrubber
//                       GestureDetector(
//                         onHorizontalDragUpdate: (d) {
//                           final box =
//                           context.findRenderObject() as RenderBox;
//                           final frac = (box
//                               .globalToLocal(d.globalPosition)
//                               .dx /
//                               box.size.width)
//                               .clamp(0.0, 1.0);
//                           setState(() => _progress = frac);
//                           _playCtrl.value = frac;
//                         },
//                         child: SizedBox(
//                           height: 32,
//                           child: Row(
//                             crossAxisAlignment: CrossAxisAlignment.center,
//                             children: List.generate(bars.length, (i) {
//                               final filled = i / bars.length <= _progress;
//                               return Expanded(
//                                 child: Padding(
//                                   padding: const EdgeInsets.symmetric(
//                                       horizontal: 0.5),
//                                   child: Container(
//                                     height: 4 + bars[i] * 24,
//                                     decoration: BoxDecoration(
//                                       color: filled
//                                           ? AppColors.of(context).green
//                                           : AppColors.of(context).text3,
//                                       borderRadius: BorderRadius.circular(3),
//                                     ),
//                                   ),
//                                 ),
//                               );
//                             }),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(_fmtDur(remaining),
//                               style: TextStyle(
//                                   fontSize: 11, color: AppColors.of(context).text3)),
//                           _metaRow(context, widget.msg, widget.fmtTime),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           _reactionBadge(context, widget.msg),
//         ],
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Link bubble
// // ─────────────────────────────────────────────────────────────────────────────
// class _LinkBubble extends StatelessWidget {
//   final ChatMessage msg;
//   final String fmtTime;
//   final bool isPending;
//   final VoidCallback onDelete;
//   final ValueChanged<String> onReact;
//   final VoidCallback onPin;
//   final VoidCallback onForward;
//
//   const _LinkBubble({
//     required this.msg,
//     required this.fmtTime,
//     required this.onDelete,
//     required this.onReact,
//     required this.onPin,
//     required this.onForward,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onLongPress: () => _showMessageOptions(
//         context,
//         msg:       msg,
//         onDelete:  onDelete,
//         onReact:   onReact,
//         onPin:     onPin,
//         onForward: onForward,
//       ),
//       child: Column(
//         crossAxisAlignment:
//         msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//         children: [
//           _BubbleShell(
//             msg: msg,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 if (msg.text.isNotEmpty)
//                   Padding(
//                     padding: const EdgeInsets.only(bottom: 6),
//                     child: Text(msg.text,
//                         style: TextStyle(
//                             fontSize: 15, color: AppColors.of(context).text)),
//                   ),
//                 Container(
//                   decoration: BoxDecoration(
//                       color: AppColors.of(context).bg4,
//                       borderRadius: BorderRadius.circular(8)),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Container(
//                         height: 80,
//                         decoration: const BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [Color(0xFF1A3A4A), Color(0xFF0D2535)],
//                             begin: Alignment.topLeft,
//                             end: Alignment.bottomRight,
//                           ),
//                           borderRadius:
//                           BorderRadius.vertical(top: Radius.circular(8)),
//                         ),
//                         alignment: Alignment.center,
//                         child: Icon(Icons.link,
//                             color: AppColors.of(context).green, size: 36),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.all(10),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(msg.linkTitle ?? '',
//                                 style: TextStyle(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.of(context).text)),
//                             const SizedBox(height: 2),
//                             Text(msg.linkUrl ?? '',
//                                 style: TextStyle(
//                                     fontSize: 12, color: AppColors.of(context).green)),
//                             const SizedBox(height: 8),
//                             SizedBox(
//                               width: double.infinity,
//                               child: ElevatedButton(
//                                 onPressed: () {},
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: AppColors.of(context).green,
//                                   foregroundColor: Colors.white,
//                                   shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(20)),
//                                   padding:
//                                   const EdgeInsets.symmetric(vertical: 6),
//                                 ),
//                                 child: const Text('🌐 Open Link',
//                                     style: TextStyle(
//                                         fontSize: 13,
//                                         fontWeight: FontWeight.w600)),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: _metaRow(context, msg, fmtTime, isPending: isPending),
//                 ),
//               ],
//             ),
//           ),
//           _reactionBadge(context, msg),
//         ],
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Deleted bubble
// // ─────────────────────────────────────────────────────────────────────────────
// class _DeletedBubble extends StatelessWidget {
//   final ChatMessage msg;
//   final String fmtTime;
//   const _DeletedBubble({required this.msg, required this.fmtTime});
//
//   @override
//   Widget build(BuildContext context) {
//     return _BubbleShell(
//       msg: msg,
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(Icons.block, size: 14, color: AppColors.of(context).text3),
//           const SizedBox(width: 4),
//           Text(
//             'This message was deleted',
//             style: TextStyle(
//               fontSize: 14,
//               color: AppColors.of(context).text3,
//               fontStyle: FontStyle.italic,
//             ),
//           ),
//           const SizedBox(width: 8),
//           _metaRow(context, msg, fmtTime, isPending: isPending),
//         ],
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// //  Attach bottom sheet
// // ─────────────────────────────────────────────────────────────────────────────
// class AttachBottomSheet extends StatelessWidget {
//   final VoidCallback onDocument;
//   final VoidCallback onGallery;
//   final VoidCallback onAudio;
//   final VoidCallback onCamera;
//
//   const AttachBottomSheet({
//     super.key,
//     required this.onDocument,
//     required this.onGallery,
//     required this.onAudio,
//     required this.onCamera,
//   });
//
//   static void show(
//       BuildContext context, {
//         required VoidCallback onDocument,
//         required VoidCallback onGallery,
//         required VoidCallback onAudio,
//         required VoidCallback onCamera,
//       }) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: AppColors.of(context).bg2,
//       shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
//       builder: (_) => AttachBottomSheet(
//         onDocument: onDocument,
//         onGallery:  onGallery,
//         onAudio:    onAudio,
//         onCamera:   onCamera,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final opts = [
//       _Opt(Icons.insert_drive_file_outlined, 'Document',
//           const Color(0xFF7B68EE), () { Navigator.pop(context); onDocument(); }),
//       _Opt(Icons.camera_alt_outlined, 'Camera',
//           const Color(0xFFE91E8C), () { Navigator.pop(context); onCamera(); }),
//       _Opt(Icons.photo_library_outlined, 'Gallery',
//           const Color(0xFF9C27B0), () { Navigator.pop(context); onGallery(); }),
//       _Opt(Icons.music_note_outlined, 'Audio',
//           const Color(0xFFFF9800), () { Navigator.pop(context); onAudio(); }),
//       _Opt(Icons.money, 'Payment',
//           const Color(0xFF4CAF50), () => Navigator.pop(context)),
//       _Opt(Icons.video_collection_outlined, 'Class',
//           const Color(0xFF2196F3), () => Navigator.pop(context)),
//       _Opt(Icons.picture_as_pdf_sharp, 'Material',
//           const Color(0xFFF44336), () { Navigator.pop(context); onDocument(); }),
//       _Opt(Icons.poll_outlined, 'Poll',
//           const Color(0xFF00BCD4), () => Navigator.pop(context)),
//     ];
//
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             width: 36, height: 4,
//             decoration: BoxDecoration(
//                 color: AppColors.of(context).bg4,
//                 borderRadius: BorderRadius.circular(2)),
//           ),
//           const SizedBox(height: 20),
//           GridView.count(
//             crossAxisCount: 4,
//             shrinkWrap: true,
//             childAspectRatio: 1.0,
//             mainAxisSpacing: 16,
//             physics: const NeverScrollableScrollPhysics(),
//             children: opts.map((o) => GestureDetector(
//               onTap: o.onTap,
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Container(
//                     width: 54, height: 54,
//                     decoration: BoxDecoration(
//                         color: Colors.transparent,
//                         border: Border.all(color: o.color, width: 1),
//                         borderRadius: BorderRadius.circular(16)),
//                     child: Icon(o.icon, color: o.color, size: 26),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(o.label,
//                       style: TextStyle(
//                           fontSize: 12, color: AppColors.of(context).text2)),
//                 ],
//               ),
//             )).toList(),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _Opt {
//   final IconData icon;
//   final String label;
//   final Color color;
//   final VoidCallback onTap;
//   const _Opt(this.icon, this.label, this.color, this.onTap);
// }