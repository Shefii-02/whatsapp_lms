// lib/screens/chat/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/chat_provider.dart';
import 'chat_appbar.dart';
import 'chat_input_bar.dart';
import 'forward_sheet.dart';
import 'message_bubble.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final Conversation conversation;

  const ChatScreen({super.key, required this.conversation});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  // ── Scroll ────────────────────────────────────────────────────────────────
  final ItemScrollController _itemScrollCtrl = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener =
  ItemPositionsListener.create();
  bool _showScrollBtn = false;

  // Debounce flag — prevent spamming loadMessages while scrolling
  bool _paginationScheduled = false;

  // ── Reply ─────────────────────────────────────────────────────────────────
  ChatMessage? _replyingTo;

  // ── Search ────────────────────────────────────────────────────────────────
  bool _searchOpen = false;
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();
  List<int> _searchHits = [];
  int _searchIndex = 0;

  // ── Pin bar ───────────────────────────────────────────────────────────────
  bool _showPinBar = true;

  // ─────────────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _itemPositionsListener.itemPositions.addListener(_onPositionsChanged);
    Future.microtask(() {
      ref.read(chatProvider.notifier).openConversation(widget.conversation);
    });
  }

  @override
  void dispose() {
    _itemPositionsListener.itemPositions.removeListener(_onPositionsChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ChatScreen old) {
    super.didUpdateWidget(old);
    if (widget.conversation.id != old.conversation.id) {
      setState(() {
        _showPinBar = true;
        _replyingTo = null;
        _searchOpen = false;
        _searchHits = [];
        _paginationScheduled = false;
      });
      Future.microtask(() {
        ref.read(chatProvider.notifier).openConversation(widget.conversation);
      });
    }
  }

  // ── Position listener ─────────────────────────────────────────────────────
  void _onPositionsChanged() {
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    final state = ref.read(chatProvider);
    final msgs  = state.messages;
    if (msgs.isEmpty) return;

    final indices = positions.map((p) => p.index).toList();
    final maxIndex = indices.reduce((a, b) => a > b ? a : b);
    final minIndex = indices.reduce((a, b) => a < b ? a : b);

    // ── Pagination: user scrolled up near oldest messages ──────────────────
    // reversed list: index 0 = newest (bottom), maxIndex = oldest (top)
    if (!_paginationScheduled &&
        state.hasMore &&
        !state.loadingMsgs &&
        maxIndex >= msgs.length - 5) {
      _paginationScheduled = true;
      ref.read(chatProvider.notifier).loadMessages().then((_) {
        _paginationScheduled = false;
      });
    }

    // ── Scroll-to-bottom FAB ───────────────────────────────────────────────
    final show = minIndex > 5;
    if (show != _showScrollBtn) setState(() => _showScrollBtn = show);
  }

  // ── Scroll helpers ────────────────────────────────────────────────────────
  void _scrollToBottom() {
    if (_itemScrollCtrl.isAttached) {
      _itemScrollCtrl.scrollTo(
        index: 0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _scrollToMsg(int msgId) {
    final msgs = ref.read(chatProvider).messages;
    final index = msgs.indexWhere((m) => m.id == msgId);
    if (index == -1 || !_itemScrollCtrl.isAttached) return;
    _itemScrollCtrl.scrollTo(
      index: index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      alignment: 0.3,
    );
  }

  void _scrollToReply(ChatMessage original) => _scrollToMsg(original.id);

  // ── Reply ─────────────────────────────────────────────────────────────────
  void _startReply(ChatMessage msg) => setState(() => _replyingTo = msg);
  void _cancelReply() => setState(() => _replyingTo = null);

  // ── Forward ───────────────────────────────────────────────────────────────
  void _openForwardSheet(ChatMessage msg) {
    final c = AppColors.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ForwardSheet(msg: msg, c: c,),
    );
  }

  // ── Search ────────────────────────────────────────────────────────────────
  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _searchQuery = '';
        _searchCtrl.clear();
        _searchHits = [];
        _searchIndex = 0;
      }
    });
  }

  void _runSearch(String q, List<ChatMessage> msgs) {
    if (q.trim().isEmpty) {
      setState(() { _searchHits = []; _searchIndex = 0; });
      return;
    }
    final hits = <int>[];
    for (int i = 0; i < msgs.length; i++) {
      if (msgs[i].text.toLowerCase().contains(q.toLowerCase())) hits.add(i);
    }
    setState(() { _searchHits = hits; _searchIndex = 0; });
    if (hits.isNotEmpty) _scrollToMsg(msgs[hits[0]].id);
  }

  void _nextHit(List<ChatMessage> msgs) {
    if (_searchHits.isEmpty) return;
    final next = (_searchIndex + 1) % _searchHits.length;
    setState(() => _searchIndex = next);
    _scrollToMsg(msgs[_searchHits[next]].id);
  }

  void _prevHit(List<ChatMessage> msgs) {
    if (_searchHits.isEmpty) return;
    final prev = (_searchIndex - 1 + _searchHits.length) % _searchHits.length;
    setState(() => _searchIndex = prev);
    _scrollToMsg(msgs[_searchHits[prev]].id);
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatProvider);
    final conv  = state.activeConv;
    final msgs  = state.messages;
    final c     = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      appBar: _searchOpen
          ? _searchBar(c, msgs)
          : ChatAppBar(
        conv: conv ?? widget.conversation,
        state: state,
        searchActive: _searchOpen,
        onSearchToggle: _toggleSearch,
        onBack: () {
          ref.read(chatProvider.notifier).closeConversation();
          Navigator.pop(context);
        },
      ),
      body: Column(
        children: [
          _buildPinBar(msgs, c),
          Expanded(
            child: Stack(
              children: [
                _buildMessageList(msgs, state, c),
                if (_showScrollBtn)
                  Positioned(
                    bottom: 8,
                    right: 16,
                    child: FloatingActionButton.small(
                      backgroundColor: c.bg2,
                      onPressed: _scrollToBottom,
                      child: Icon(Icons.keyboard_arrow_down, color: c.text),
                    ),
                  ),
              ],
            ),
          ),
          if (_replyingTo != null)
            _ReplyPreviewBar(msg: _replyingTo!, c: c, onCancel: _cancelReply),
          if (!_searchOpen)
            ChatInputBar(replyingTo: _replyingTo, onReplySent: _cancelReply),
        ],
      ),
    );
  }

  // ── Search AppBar ──────────────────────────────────────────────────────────
  PreferredSizeWidget _searchBar(AppColors c, List<ChatMessage> msgs) {
    return AppBar(
      backgroundColor: c.bg2,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.close, color: c.text),
        onPressed: _toggleSearch,
      ),
      title: TextField(
        controller: _searchCtrl,
        autofocus: true,
        style: TextStyle(color: c.text),
        onChanged: (q) {
          setState(() => _searchQuery = q);
          _runSearch(q, ref.read(chatProvider).messages);
        },
        decoration: InputDecoration(
          hintText:  'Search messages…',
          hintStyle: TextStyle(color: c.text3),
          border:    InputBorder.none,
        ),
      ),
      actions: [
        if (_searchHits.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              '${_searchIndex + 1}/${_searchHits.length}',
              style: TextStyle(color: c.text3, fontSize: 13),
            ),
          ),
        IconButton(
          icon: Icon(Icons.keyboard_arrow_up, color: c.text2),
          onPressed: () => _prevHit(ref.read(chatProvider).messages),
        ),
        IconButton(
          icon: Icon(Icons.keyboard_arrow_down, color: c.text2),
          onPressed: () => _nextHit(ref.read(chatProvider).messages),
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
    if (state.loadingMsgs && msgs.isEmpty) {
      return Center(child: CircularProgressIndicator(color: c.green));
    }
    if (msgs.isEmpty) {
      return Center(
        child: Text(
          'No messages yet.\nSay hello! 👋',
          textAlign: TextAlign.center,
          style: TextStyle(color: c.text3, fontSize: 15),
        ),
      );
    }

    // Total item count: messages + optional top loader
    final itemCount = msgs.length + (state.hasMore ? 1 : 0);

    return ScrollablePositionedList.builder(
      itemScrollController: _itemScrollCtrl,
      itemPositionsListener: _itemPositionsListener,
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: itemCount,
      itemBuilder: (_, i) {
        // ── Pagination loader (shown at the top = highest index in reversed list)
        if (i == msgs.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: state.loadingMsgs
                  ? CircularProgressIndicator(color: c.green, strokeWidth: 2)
                  : const SizedBox.shrink(),
            ),
          );
        }

        final msg  = msgs[i];
        // In reversed list: prev in time = higher index, next in time = lower index
        final prev = i < msgs.length - 1 ? msgs[i + 1] : null;
        final next = i > 0 ? msgs[i - 1] : null;

        final showAvatar =
            !msg.isMe && (next == null || next.senderId != msg.senderId);
        final showSender = state.activeConv?.type == 'group' &&
            !msg.isMe &&
            (prev == null || prev.senderId != msg.senderId);
        final showDateSep = prev == null || !_sameDay(msg.time, prev.time);
        final isHit = _searchHits.isNotEmpty && _searchHits[_searchIndex] == i;

        return AnimatedContainer(
          key: ValueKey(msg.id),
          duration: const Duration(milliseconds: 200),
          color: isHit ? c.green.withOpacity(0.12) : Colors.transparent,
          child: Column(
            children: [
              if (showDateSep) DateSeparator(date: msg.time, c: c),
              MessageBubble(
                msg: msg,
                showAvatar: showAvatar,
                showSender: showSender,
                c: c,
                onReply: _startReply,
                onForward: _openForwardSheet,
                onScrollToReply: _scrollToReply,
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Pin bar ────────────────────────────────────────────────────────────────
  Widget _buildPinBar(List<ChatMessage> msgs, AppColors c) {
    final pinned = msgs.where((m) => m.isPinned && !m.isDeleted).toList();
    if (pinned.isEmpty || !_showPinBar) return const SizedBox.shrink();

    final latest = pinned.first;
    String preview;
    switch (latest.type) {
      case MessageType.image:  preview = '📷 Photo'; break;
      case MessageType.video:  preview = '🎥 Video'; break;
      case MessageType.audio:
      case MessageType.voice:  preview = '🎤 Voice message'; break;
      case MessageType.file:   preview = '📎 ${latest.fileName ?? 'File'}'; break;
      default:                 preview = latest.text;
    }

    return GestureDetector(
      onTap: () => _scrollToMsg(latest.id),
      child: Container(
        color: c.bg2,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(Icons.push_pin, size: 16, color: c.green),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pinned message',
                    style: TextStyle(
                      fontSize: 11, color: c.green, fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: c.text),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _showPinBar = false),
              child: Container(
                width: 28, height: 28,
                decoration: BoxDecoration(color: c.bg3, shape: BoxShape.circle),
                child: Icon(Icons.close, size: 16, color: c.text2),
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
//  Reply preview bar
// ─────────────────────────────────────────────────────────────────────────────
class _ReplyPreviewBar extends StatelessWidget {
  final ChatMessage msg;
  final AppColors c;
  final VoidCallback onCancel;

  const _ReplyPreviewBar({
    required this.msg,
    required this.c,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color:  c.bg2,
      border: Border(top: BorderSide(color: c.bg3)),
    ),
    child: Row(
      children: [
        Container(width: 3, height: 36, color: c.green),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                msg.isMe ? 'You' : msg.senderName,
                style: TextStyle(
                  color: c.green, fontSize: 12, fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                msg.text.isEmpty ? '📎 Attachment' : msg.text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: c.text3, fontSize: 13),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onCancel,
          child: Container(
            width: 28, height: 28,
            decoration: BoxDecoration(color: c.bg3, shape: BoxShape.circle),
            child: Icon(Icons.close, size: 16, color: c.text2),
          ),
        ),
      ],
    ),
  );
}