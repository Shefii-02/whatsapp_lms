// lib/screens/chat/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/widgets.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller    = TextEditingController();
  final _scrollCtrl    = ScrollController();
  bool  _showScrollBtn = false;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Load older messages when near the top (list is reversed)
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(chatProvider.notifier).loadMessages();
    }

    // Show scroll-to-bottom button when scrolled up
    setState(() {
      _showScrollBtn = _scrollCtrl.offset > 300;
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    ref.read(chatProvider.notifier).sendChatMessage(text);
    _controller.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve:    Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatProvider);
    final conv  = state.activeConv;
    final msgs  = state.messages;
    final c     = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      appBar: _buildAppBar(conv, state, c),
      body: Column(
        children: [
          // ── Message list ──────────────────────────────────────────────────
          Expanded(
            child: Stack(
              children: [
                _buildMessageList(msgs, state, c),
                if (_showScrollBtn)
                  Positioned(
                    bottom: 8,
                    right:  16,
                    child:  FloatingActionButton.small(
                      backgroundColor: c.bg2,
                      onPressed:       _scrollToBottom,
                      child:           Icon(
                        Icons.keyboard_arrow_down,
                        color: c.text,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ── Input bar ─────────────────────────────────────────────────────
          _buildInputBar(c),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(
      Conversation? conv,
      ChatState state,
      AppColors c,
      ) {
    final typingUsers = state.typingStates.entries
        .where((e) => e.value && e.key != state.me?.id)
        .length;

    return AppBar(
      backgroundColor:  c.bg2,
      titleSpacing:     0,
      leading: IconButton(
        icon:      Icon(Icons.arrow_back, color: c.text),
        onPressed: () {
          ref.read(chatProvider.notifier).closeConversation();
          ref.read(chatProvider.notifier).loadConversations();
          Navigator.pop(context);
        },
      ),
      title: conv == null
          ? const SizedBox.shrink()
          : Row(
        children: [
          WAAvatar(
            name:     conv.displayName,
            imageUrl: conv.displayAvatar,
            isOnline: conv.otherUser?.online ?? false,
            showRing: true,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize:       MainAxisSize.min,
              children: [
                Text(
                  conv.displayName,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color:      c.text,
                    fontSize:   16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (typingUsers > 0)
                  Text(
                    typingUsers == 1 ? 'typing…' : '$typingUsers typing…',
                    style: TextStyle(color: c.green, fontSize: 12),
                  )
                else if (conv.otherUser?.online == true)
                  Text(
                    'online',
                    style: TextStyle(color: c.green, fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon:      Icon(Icons.videocam_outlined, color: c.text2),
          onPressed: () {},
        ),
        IconButton(
          icon:      Icon(Icons.call_outlined, color: c.text2),
          onPressed: () {},
        ),
        IconButton(
          icon:      Icon(Icons.more_vert, color: c.text2),
          onPressed: () {},
        ),
      ],
    );
  }

  // ── Message list ───────────────────────────────────────────────────────────
  Widget _buildMessageList(
      List<ChatMessage> msgs,
      ChatState state,
      AppColors c,
      ) {
    // Loading initial messages
    if (state.loadingMsgs && msgs.isEmpty) {
      return Center(child: CircularProgressIndicator(color: c.green));
    }

    // No messages yet
    if (msgs.isEmpty) {
      return Center(
        child: Text(
          'No messages yet.\nSay hello! 👋',
          textAlign: TextAlign.center,
          style:     TextStyle(color: c.text3, fontSize: 15),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollCtrl,
      reverse:    true,
      padding:    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount:  msgs.length + (state.hasMore ? 1 : 0),
      itemBuilder: (_, i) {
        // Load-more indicator at the top (end of reversed list)
        if (i == msgs.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child:   Center(
              child: state.loadingMsgs
                  ? CircularProgressIndicator(color: c.green, strokeWidth: 2)
                  : const SizedBox.shrink(),
            ),
          );
        }

        final msg  = msgs[i];
        final prev = i < msgs.length - 1 ? msgs[i + 1] : null;
        final next = i > 0              ? msgs[i - 1] : null;

        final showAvatar   = !msg.isMe &&
            (next == null || next.senderId != msg.senderId);
        final showSender   = state.activeConv?.type == 'group' &&
            !msg.isMe &&
            (prev == null || prev.senderId != msg.senderId);
        final showDateSep  = prev == null ||
            !_sameDay(msg.time, prev.time);

        return Column(
          children: [
            if (showDateSep) _DateSeparator(date: msg.time, c: c),
            _MessageBubble(
              msg:        msg,
              showAvatar: showAvatar,
              showSender: showSender,
              c:          c,
            ),
          ],
        );
      },
    );
  }

  // ── Input bar ──────────────────────────────────────────────────────────────
  Widget _buildInputBar(AppColors c) {
    return Container(
      padding:    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
        child: Row(
          children: [
            IconButton(
              icon:      Icon(Icons.attach_file, color: c.text2),
              onPressed: () {},
            ),
            Expanded(
              child: Container(
                padding:    const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color:        c.bg3,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller:  _controller,
                  style:       TextStyle(color: c.text),
                  maxLines:    5,
                  minLines:    1,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) =>
                      ref.read(chatProvider.notifier).setUserTyping(
                        _controller.text.isNotEmpty,
                      ),
                  decoration: InputDecoration(
                    hintText:    'Message…',
                    hintStyle:   TextStyle(color: c.text3),
                    border:      InputBorder.none,
                    isDense:     true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                padding:    const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

// ─────────────────────────────────────────────────────────────────────────────
//  Date separator
// ─────────────────────────────────────────────────────────────────────────────
class _DateSeparator extends StatelessWidget {
  final DateTime date;
  final AppColors c;

  const _DateSeparator({required this.date, required this.c});

  String _label() {
    final now  = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: c.text3.withOpacity(0.3))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              _label(),
              style: TextStyle(color: c.text3, fontSize: 12),
            ),
          ),
          Expanded(child: Divider(color: c.text3.withOpacity(0.3))),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Message bubble
// ─────────────────────────────────────────────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final ChatMessage msg;
  final bool        showAvatar;
  final bool        showSender;
  final AppColors   c;

  const _MessageBubble({
    required this.msg,
    required this.showAvatar,
    required this.showSender,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = msg.isMe;

    return Padding(
      padding: EdgeInsets.only(
        top:    showSender ? 8 : 2,
        bottom: 2,
        left:   isMe ? 60 : 0,
        right:  isMe ? 0  : 60,
      ),
      child: Row(
        mainAxisAlignment:
        isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar placeholder or spacer
          if (!isMe) ...[
            if (showAvatar)
              WAAvatar(
                name:   '',
                showRing: true,
              )
            else
              const SizedBox(width: 28),
            const SizedBox(width: 6),
          ],

          // Bubble
          Flexible(
            child: Column(
              crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (showSender && !isMe)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 2),
                    child:   Text(
                      '', // sender name placeholder — fill from participant map if needed
                      style: TextStyle(
                        color:      c.green,
                        fontSize:   12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                Container(
                  padding:    _bubblePadding(msg.type),
                  decoration: BoxDecoration(
                    color:        isMe ? c.green : c.bg2,
                    borderRadius: BorderRadius.only(
                      topLeft:     const Radius.circular(16),
                      topRight:    const Radius.circular(16),
                      bottomLeft:  Radius.circular(isMe ? 16 : 4),
                      bottomRight: Radius.circular(isMe ? 4  : 16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:      Colors.black.withOpacity(0.06),
                        blurRadius: 4,
                        offset:     const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _bubbleContent(context, msg, isMe),
                ),
                const SizedBox(height: 2),
                _buildTimestamp(isMe),
              ],
            ),
          ),
        ],
      ),
    );
  }

  EdgeInsets _bubblePadding(MessageType t) {
    if (t == MessageType.image || t == MessageType.video) {
      return EdgeInsets.zero;
    }
    return const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
  }

  Widget _bubbleContent(
      BuildContext context,
      ChatMessage msg,
      bool isMe,
      ) {
    switch (msg.type) {
      case MessageType.image:
        return _ImageBubble(url: msg.mediaUrl ?? '', isMe: isMe, c: c);

      case MessageType.video:
        return _VideoBubble(url: msg.mediaUrl ?? '', isMe: isMe, c: c);

      case MessageType.audio:
      case MessageType.voice:
        return _AudioBubble(msg: msg, isMe: isMe, c: c);

      case MessageType.file:
        return _FileBubble(msg: msg, isMe: isMe, c: c);

      case MessageType.deleted:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.block, size: 14, color: isMe ? Colors.white54 : c.text3),
            const SizedBox(width: 4),
            Text(
              'This message was deleted',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color:     isMe ? Colors.white70 : c.text3,
                fontSize:  14,
              ),
            ),
          ],
        );

      default:
        if (msg.status == MessageStatus.sending) {
          return Text(
            msg.text,
            style: TextStyle(
              color:   isMe ? Colors.white.withOpacity(0.7) : c.text,
              fontSize: 15,
            ),
          );
        }
        return Text(
          msg.text,
          style: TextStyle(
            color:   isMe ? Colors.white : c.text,
            fontSize: 15,
          ),
        );
    }
  }

  Widget _buildTimestamp(bool isMe) {
    final timeStr =
        '${msg.time.hour.toString().padLeft(2, '0')}:${msg.time.minute.toString().padLeft(2, '0')}';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          timeStr,
          style: TextStyle(color: c.text3, fontSize: 11),
        ),
        if (isMe) ...[
          const SizedBox(width: 3),
          _statusIcon(),
        ],
      ],
    );
  }

  Widget _statusIcon() {
    switch (msg.status) {
      case MessageStatus.sending:
        return Icon(Icons.access_time, size: 12, color: c.text3);
      case MessageStatus.sent:
        return Icon(Icons.check, size: 12, color: c.text3);
      case MessageStatus.delivered:
        return Icon(Icons.done_all, size: 12, color: c.text3);
      case MessageStatus.read:
        return Icon(Icons.done_all, size: 12, color: c.green);
      case MessageStatus.failed:
        return const Icon(Icons.error_outline, size: 12, color: Colors.red);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Media sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _ImageBubble extends StatelessWidget {
  final String    url;
  final bool      isMe;
  final AppColors c;

  const _ImageBubble({required this.url, required this.isMe, required this.c});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft:     const Radius.circular(16),
        topRight:    const Radius.circular(16),
        bottomLeft:  Radius.circular(isMe ? 16 : 4),
        bottomRight: Radius.circular(isMe ? 4  : 16),
      ),
      child: Image.network(
        url,
        width:     220,
        height:    200,
        fit:       BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width:  220,
          height: 150,
          color:  c.bg3,
          child:  Icon(Icons.broken_image, color: c.text3),
        ),
        loadingBuilder: (_, child, progress) => progress == null
            ? child
            : Container(
          width:  220,
          height: 150,
          color:  c.bg3,
          child:  Center(
            child: CircularProgressIndicator(
              value: progress.expectedTotalBytes != null
                  ? progress.cumulativeBytesLoaded /
                  progress.expectedTotalBytes!
                  : null,
              color: c.green,
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoBubble extends StatelessWidget {
  final String    url;
  final bool      isMe;
  final AppColors c;

  const _VideoBubble({required this.url, required this.isMe, required this.c});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft:     const Radius.circular(16),
        topRight:    const Radius.circular(16),
        bottomLeft:  Radius.circular(isMe ? 16 : 4),
        bottomRight: Radius.circular(isMe ? 4  : 16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width:  220,
            height: 150,
            color:  c.bg3,
            child:  Icon(Icons.video_file, size: 48, color: c.text3),
          ),
          Container(
            padding:    const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color:  Colors.black.withOpacity(0.5),
              shape:  BoxShape.circle,
            ),
            child: const Icon(Icons.play_arrow, color: Colors.white, size: 32),
          ),
        ],
      ),
    );
  }
}

class _AudioBubble extends StatelessWidget {
  final ChatMessage msg;
  final bool        isMe;
  final AppColors   c;

  const _AudioBubble({required this.msg, required this.isMe, required this.c});

  @override
  Widget build(BuildContext context) {
    final isVoice = msg.type == MessageType.voice;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isVoice ? Icons.mic : Icons.music_note,
          color: isMe ? Colors.white : c.green,
          size: 22,
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize:       MainAxisSize.min,
          children: [
            Container(
              width:  140,
              height: 2,
              decoration: BoxDecoration(
                color:        isMe
                    ? Colors.white.withOpacity(0.5)
                    : c.green.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isVoice ? 'Voice message' : 'Audio',
              style: TextStyle(
                color:   isMe ? Colors.white70 : c.text2,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
        Icon(
          Icons.play_circle_outline,
          color: isMe ? Colors.white : c.green,
          size:  28,
        ),
      ],
    );
  }
}

class _FileBubble extends StatelessWidget {
  final ChatMessage msg;
  final bool        isMe;
  final AppColors   c;

  const _FileBubble({required this.msg, required this.isMe, required this.c});

  String get _ext {
    final url  = msg.mediaUrl ?? msg.fileName ?? '';
    final name = msg.fileName ?? url.split('/').last;
    return name.split('.').last.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding:    const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color:        isMe
                ? Colors.white.withOpacity(0.2)
                : c.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _ext,
            style: TextStyle(
              color:      isMe ? Colors.white : c.green,
              fontSize:   11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize:       MainAxisSize.min,
            children: [
              Text(
                msg.fileName ?? msg.text,
                overflow:  TextOverflow.ellipsis,
                style: TextStyle(
                  color:      isMe ? Colors.white : c.text,
                  fontSize:   14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (msg.fileSize != null)
                Text(
                  _formatSize(msg.fileSize!),
                  style: TextStyle(
                    color:   isMe ? Colors.white60 : c.text3,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          Icons.download_outlined,
          color: isMe ? Colors.white : c.green,
          size:  22,
        ),
      ],
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024)       return '${bytes}B';
    if (bytes < 1048576)    return '${(bytes / 1024).toStringAsFixed(1)}KB';
    return '${(bytes / 1048576).toStringAsFixed(1)}MB';
  }
}