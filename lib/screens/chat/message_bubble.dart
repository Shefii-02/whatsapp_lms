// lib/screens/chat/message_bubble.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/widgets.dart';
import 'full_screen_source.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Message Bubble
// ─────────────────────────────────────────────────────────────────────────────
class MessageBubble extends ConsumerWidget {
  final ChatMessage msg;
  final bool showAvatar;
  final bool showSender;
  final AppColors c;
  final void Function(ChatMessage) onReply;
  final void Function(ChatMessage) onForward;
  final void Function(ChatMessage) onScrollToReply;

  const MessageBubble({
    super.key,
    required this.msg,
    required this.showAvatar,
    required this.showSender,
    required this.c,
    required this.onReply,
    required this.onForward,
    required this.onScrollToReply,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMe = msg.isMe;

    return GestureDetector(
      onLongPress: () => _showContextMenu(context, ref),
      child: Padding(
        padding: EdgeInsets.only(
          top: showSender ? 8 : 2,
          bottom: 2,
          left: isMe ? 60 : 0,
          right: isMe ? 0 : 60,
        ),
        child: Row(
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe) ...[
              showAvatar
                  ? WAAvatar(name: msg.senderName, showRing: false)
                  : const SizedBox(width: 36),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (showSender && !isMe)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 2),
                      child: Text(
                        msg.senderName,
                        style: TextStyle(
                          color: c.green,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  _BubbleCard(
                    msg: msg,
                    isMe: isMe,
                    c: c,
                    onScrollToReply: onScrollToReply,
                  ),
                  if (msg.reactions.isNotEmpty)
                    _ReactionsRow(reactions: msg.reactions, c: c),
                  const SizedBox(height: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context, WidgetRef ref) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ContextMenu(
        msg: msg,
        c: c,
        ref: ref,
        onReply: () {
          Navigator.pop(context);
          onReply(msg);
        },
        onForward: () {
          Navigator.pop(context);
          onForward(msg);
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Bubble card
// ─────────────────────────────────────────────────────────────────────────────
class _BubbleCard extends StatelessWidget {
  final ChatMessage msg;
  final bool isMe;
  final AppColors c;
  final void Function(ChatMessage) onScrollToReply;

  const _BubbleCard({
    required this.msg,
    required this.isMe,
    required this.c,
    required this.onScrollToReply,
  });

  bool get _isMedia =>
      msg.type == MessageType.image || msg.type == MessageType.video;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: Radius.circular(isMe ? 16 : 4),
      bottomRight: Radius.circular(isMe ? 4 : 16),
    );

    return Container(
      constraints: const BoxConstraints(minWidth: 80),
      decoration: BoxDecoration(
        color: isMe ? c.green : c.bg2,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (msg.replyTo != null)
              GestureDetector(
                onTap: () => onScrollToReply(msg.replyTo!),
                child: _ReplyBanner(
                  replyTo: msg.replyTo!,
                  isMe: isMe,
                  c: c,
                ),
              ),
            Padding(
              padding: _isMedia
                  ? EdgeInsets.zero
                  : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: IntrinsicWidth(
                stepWidth: 1,
                child: _buildContent(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (msg.type) {
      case MessageType.image:
        return _ImageBubble(msg: msg, isMe: isMe, c: c);
      case MessageType.video:
        return _VideoBubble(msg: msg, isMe: isMe, c: c);
      case MessageType.audio:
      case MessageType.voice:
        return AudioBubble(
            msg: msg, isMe: isMe, c: c); // from full_screen_source
      case MessageType.file:
        return _FileBubble(msg: msg, isMe: isMe, c: c);
      case MessageType.link:
        return _LinkBubble(msg: msg, isMe: isMe, c: c);
      case MessageType.deleted:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.block,
              size: 14,
              color: isMe ? Colors.white54 : c.text3,
            ),
            const SizedBox(width: 4),
            Text(
              'This message was deleted',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: isMe ? Colors.white70 : c.text3,
                fontSize: 14,
              ),
            ),
          ],
        );
      default:
        return _TextContent(msg: msg, isMe: isMe, c: c);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Text content
// ─────────────────────────────────────────────────────────────────────────────
class _TextContent extends StatelessWidget {
  final ChatMessage msg;
  final bool isMe;
  final AppColors c;

  const _TextContent({
    required this.msg,
    required this.isMe,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = _fmtTime(msg.time);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(
              child: Text(
                msg.text,
                style: TextStyle(
                  color: isMe
                      ? (msg.status == MessageStatus.sending
                          ? Colors.white.withOpacity(0.7)
                          : Colors.white)
                      : c.text,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        _TimestampRow(msg: msg, isMe: isMe, c: c, timeStr: timeStr),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Reply banner
// ─────────────────────────────────────────────────────────────────────────────
class _ReplyBanner extends StatelessWidget {
  final ChatMessage replyTo;
  final bool isMe;
  final AppColors c;

  const _ReplyBanner({
    required this.replyTo,
    required this.isMe,
    required this.c,
  });

  String get _preview {
    switch (replyTo.type) {
      case MessageType.image:
        return '📷 Photo';
      case MessageType.video:
        return '🎥 Video';
      case MessageType.audio:
      case MessageType.voice:
        return '🎤 Voice message';
      case MessageType.file:
        return '📎 ${replyTo.fileName ?? 'File'}';
      default:
        return replyTo.text.isEmpty ? '📎 Attachment' : replyTo.text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = replyTo.isMe ? Colors.deepOrange : c.text2;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: Colors.white54,
        border: Border(left: BorderSide(color: accentColor, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            replyTo.isMe ? 'You' : replyTo.senderName,
            style: TextStyle(
              color: accentColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _preview,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isMe ? c.text : c.text2,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Timestamp row
// ─────────────────────────────────────────────────────────────────────────────
class _TimestampRow extends StatelessWidget {
  final ChatMessage msg;
  final bool isMe;
  final AppColors c;
  final String timeStr;

  const _TimestampRow({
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

// ─────────────────────────────────────────────────────────────────────────────
//  Reactions row
// ─────────────────────────────────────────────────────────────────────────────
class _ReactionsRow extends StatelessWidget {
  final List<MessageReaction> reactions;
  final AppColors c;

  const _ReactionsRow({required this.reactions, required this.c});

  @override
  Widget build(BuildContext context) {
    final Map<String, int> grouped = {};
    for (final r in reactions) {
      grouped[r.emoji] = (grouped[r.emoji] ?? 0) + 1;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: grouped.entries
            .map((e) => Container(
                  margin: const EdgeInsets.only(right: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.bg3,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.bg2),
                  ),
                  child: Text(
                    e.value > 1 ? '${e.key} ${e.value}' : e.key,
                    style: const TextStyle(fontSize: 12),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Image bubble
// ─────────────────────────────────────────────────────────────────────────────
class _ImageBubble extends StatelessWidget {
  final ChatMessage msg;
  final bool isMe;
  final AppColors c;

  const _ImageBubble({required this.msg, required this.isMe, required this.c});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FullScreenImageViewer(
            url: msg.mediaUrl,
            localPath: msg.localPath,
          ),
        ),
      ),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          ClipRRect(
            child: Image.network(
              msg.mediaUrl ?? '',
              width: 220,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 220,
                height: 150,
                color: c.bg3,
                child: Icon(Icons.broken_image, color: c.text3),
              ),
              loadingBuilder: (_, child, p) => p == null
                  ? child
                  : Container(
                      width: 220,
                      height: 150,
                      color: c.bg3,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: p.expectedTotalBytes != null
                              ? p.cumulativeBytesLoaded / p.expectedTotalBytes!
                              : null,
                          color: c.green,
                        ),
                      ),
                    ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(6),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.45),
              borderRadius: BorderRadius.circular(10),
            ),
            child: _TimestampRow(
              msg: msg,
              isMe: isMe,
              c: c,
              timeStr: _fmtTime(msg.time),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Video bubble
// ─────────────────────────────────────────────────────────────────────────────
class _VideoBubble extends StatelessWidget {
  final ChatMessage msg;
  final bool isMe;
  final AppColors c;

  const _VideoBubble({required this.msg, required this.isMe, required this.c});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FullScreenVideoPlayer(url: msg.mediaUrl), // ✅
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 220,
            height: 150,
            color: c.bg3,
            child: Icon(Icons.video_file, size: 48, color: c.text3),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.play_arrow, color: Colors.white, size: 32),
          ),
          Positioned(
            bottom: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.45),
                borderRadius: BorderRadius.circular(10),
              ),
              child: _TimestampRow(
                msg: msg,
                isMe: isMe,
                c: c,
                timeStr: _fmtTime(msg.time),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  File bubble
// ─────────────────────────────────────────────────────────────────────────────
class _FileBubble extends StatelessWidget {
  final ChatMessage msg;
  final bool isMe;
  final AppColors c;

  const _FileBubble({required this.msg, required this.isMe, required this.c});

  String get _ext {
    final n = msg.fileName ?? msg.mediaUrl?.split('/').last ?? '';
    final p = n.split('.');
    return p.length > 1 ? p.last.toUpperCase() : 'FILE';
  }

  String _fmt(int b) {
    if (b < 1024) return '${b}B';
    if (b < 1048576) return '${(b / 1024).toStringAsFixed(1)}KB';
    return '${(b / 1048576).toStringAsFixed(1)}MB';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FullScreenPdfViewer(
            fileName: msg.fileName ?? msg.text,
            url: msg.mediaUrl, // ✅
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isMe
                      ? Colors.white.withOpacity(0.2)
                      : c.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _ext,
                  style: TextStyle(
                    color: isMe ? Colors.white : c.green,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      msg.fileName ?? msg.text,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isMe ? Colors.white : c.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (msg.fileSize != null)
                      Text(
                        _fmt(msg.fileSize!),
                        style: TextStyle(
                          color: isMe ? Colors.white60 : c.text3,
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
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: 4),
          _TimestampRow(
            msg: msg,
            isMe: isMe,
            c: c,
            timeStr: _fmtTime(msg.time),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Link bubble
// ─────────────────────────────────────────────────────────────────────────────
class _LinkBubble extends StatelessWidget {
  final ChatMessage msg;
  final bool isMe;
  final AppColors c;

  const _LinkBubble({
    required this.msg,
    required this.isMe,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    final url = msg.mediaUrl ?? msg.text;

    return GestureDetector(
      onTap: () async {
        final Uri? uri = Uri.tryParse(url);

        if (uri != null && await canLaunchUrl(uri)) {
          await launchUrl(
            uri,
            mode: LaunchMode.externalApplication, // Automatically falls back to browser if app is missing
          );
        } else {
          // Showing an Alert Dialog if the link completely fails to launch
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text('Cannot Open Link'),
                content: const Text(
                    'We couldn\'t find an application or browser to open this Google Meet link. '
                        'Please make sure you have a web browser or the Google Meet app installed.'
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('OK'),
                  ),
                ],
              );
            },
          );
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isMe
                      ? Colors.white.withOpacity(0.2)
                      : c.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.link,
                  color: isMe ? Colors.white : c.green,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (msg.linkTitle != null)
                      Text(
                        msg.linkTitle!,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isMe ? Colors.white : c.text,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    Text(
                      url,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isMe ? Colors.white70 : c.green,
                        fontSize: 12,
                        decoration: TextDecoration.underline,
                        decorationColor: isMe ? Colors.white70 : c.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _TimestampRow(
            msg: msg,
            isMe: isMe,
            c: c,
            timeStr: _fmtTime(msg.time),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Context menu
// ─────────────────────────────────────────────────────────────────────────────
class _ContextMenu extends StatelessWidget {
  final ChatMessage msg;
  final AppColors c;
  final WidgetRef ref;
  final VoidCallback onReply;
  final VoidCallback onForward;

  const _ContextMenu({
    required this.msg,
    required this.c,
    required this.ref,
    required this.onReply,
    required this.onForward,
  });

  static const _quickReactions = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: _sheetHandle(c)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _quickReactions
                .map((emoji) => GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        ref
                            .read(chatProvider.notifier)
                            .sendReaction(msg.id, emoji);
                      },
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: c.bg3,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),
          _Action(
            icon: Icons.reply,
            color: c.green,
            label: 'Reply',
            c: c,
            onTap: onReply,
          ),
          if (msg.type == MessageType.text)
            _Action(
              icon: Icons.copy,
              color: c.text2,
              label: 'Copy',
              c: c,
              onTap: () {
                Navigator.pop(context);
                Clipboard.setData(ClipboardData(text: msg.text));
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Copied', style: TextStyle(color: c.text)),
                  backgroundColor: c.bg3,
                  duration: const Duration(seconds: 1),
                ));
              },
            ),
          _Action(
            icon: Icons.forward,
            color: c.text2,
            label: 'Forward',
            c: c,
            onTap: onForward,
          ),
          _Action(
            icon: msg.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            color: c.text2,
            label: msg.isPinned ? 'Unpin' : 'Pin message',
            c: c,
            onTap: () {
              Navigator.pop(context);
              ref.read(chatProvider.notifier).togglePinMessage(msg.id);
            },
          ),
          if (msg.isMe)
            _Action(
              icon: Icons.delete_outline,
              color: Colors.red,
              label: 'Delete',
              c: c,
              onTap: () {
                Navigator.pop(context);
                _deleteDialog(context);
              },
            ),
          _Action(
            icon: Icons.flag_outlined,
            color: Colors.orange,
            label: 'Report',
            c: c,
            onTap: () => reportSheet(context),
          ),
        ],
      ),
    );
  }

  void _deleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: c.bg2,
        title: Text('Delete message?', style: TextStyle(color: c.text)),
        content:
            Text('This cannot be undone.', style: TextStyle(color: c.text2)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('Cancel', style: TextStyle(color: c.text2)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await ref.read(chatProvider.notifier).deleteMessage(msg.id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Message deleted'),
                  backgroundColor: c.bg3,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void reportSheet(BuildContext context) {
    const reasons = [
      'Spam',
      'Inappropriate content',
      'Harassment or bullying',
      'False information',
      'Other',
    ];

    final TextEditingController otherCtrl = TextEditingController();
    String? selected;

    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setState) {
          final isOther = selected == 'Other';
          final canSubmit = selected != null &&
              (!isOther || otherCtrl.text.trim().isNotEmpty);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(child: _sheetHandle(c)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.flag_outlined, color: Colors.orange),
                      const SizedBox(width: 10),
                      Text(
                        'Report message',
                        style: TextStyle(
                          color: c.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.bg3,
                      border: Border(
                        left: BorderSide(color: Colors.orange, width: 3),
                      ),
                    ),
                    child: Text(
                      msg.text.isEmpty ? '📎 Attachment' : msg.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: c.text2, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...reasons.map((r) => RadioListTile<String>(
                        dense: true,
                        value: r,
                        groupValue: selected,
                        activeColor: Colors.orange,
                        title: Text(
                          r,
                          style: TextStyle(color: c.text, fontSize: 14),
                        ),
                        onChanged: (v) => setState(() {
                          selected = v;
                          if (v != 'Other') otherCtrl.clear();
                        }),
                      )),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child: isOther
                        ? Padding(
                            padding: const EdgeInsets.only(
                              left: 16,
                              right: 8,
                              bottom: 8,
                            ),
                            child: TextField(
                              controller: otherCtrl,
                              autofocus: true,
                              maxLines: 3,
                              minLines: 2,
                              maxLength: 300,
                              style: TextStyle(color: c.text, fontSize: 14),
                              decoration: InputDecoration(
                                hintText: 'Please describe the issue…',
                                hintStyle:
                                    TextStyle(color: c.text3, fontSize: 13),
                                filled: true,
                                fillColor: c.bg3,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                    color: Colors.orange,
                                    width: 1.5,
                                  ),
                                ),
                                counterStyle: TextStyle(
                                  color: c.text3,
                                  fontSize: 11,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: canSubmit
                          ? () {
                              final reason =
                                  isOther ? otherCtrl.text.trim() : selected!;
                              Navigator.pop(sheetCtx);
                              Navigator.pop(context);
                              ref
                                  .read(chatProvider.notifier)
                                  .reportMessage(msg.id, reason);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Reported',
                                    style: TextStyle(color: c.text),
                                  ),
                                  backgroundColor: c.bg3,
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canSubmit ? Colors.orange : c.bg3,
                        disabledBackgroundColor: c.bg3,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Send report',
                        style: TextStyle(
                          color: canSubmit ? Colors.white : c.text3,
                          fontWeight: FontWeight.w600,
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
    ).whenComplete(() => otherCtrl.dispose());
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Action tile
// ─────────────────────────────────────────────────────────────────────────────
class _Action extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final AppColors c;
  final VoidCallback onTap;

  const _Action({
    required this.icon,
    required this.color,
    required this.label,
    required this.c,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(label, style: TextStyle(color: c.text, fontSize: 15)),
        onTap: onTap,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Date separator
// ─────────────────────────────────────────────────────────────────────────────
class DateSeparator extends StatelessWidget {
  final DateTime date;
  final AppColors c;

  const DateSeparator({super.key, required this.date, required this.c});

  String _label() {
    final diff = DateTime.now().difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(child: Divider(color: c.text3.withOpacity(0.3))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: c.bg3,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _label(),
                  style: TextStyle(color: c.text3, fontSize: 12),
                ),
              ),
            ),
            Expanded(child: Divider(color: c.text3.withOpacity(0.3))),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Helpers
// ─────────────────────────────────────────────────────────────────────────────
String _fmtTime(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}';

Widget _sheetHandle(AppColors c) => Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: c.text3.withOpacity(0.3),
        borderRadius: BorderRadius.circular(2),
      ),
    );

Future<void> launchMeetLink(String urlString) async {
  // 1. Parse the string into a Uri object with a unique variable name
  final Uri launchUri = Uri.parse(urlString);

  // 2. Best practice: Check if the device is actually capable of opening the URI
  if (await canLaunchUrl(launchUri)) {
    if (!await launchUrl(
      launchUri,
      mode: LaunchMode
          .externalApplication, // Forces Android to hand it off to the OS
    )) {
      throw Exception('Could not launch $urlString');
    }
  } else {
    throw Exception('No application found that can handle $urlString');
  }
}
