// lib/screens/chat/chats_screen.dart new file
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/widgets.dart';
import 'chat_screen.dart';

class ChatsScreen extends ConsumerStatefulWidget {
  const ChatsScreen({super.key});

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  String _searchQuery  = '';
  String _activeFilter = 'All';
  final _searchCtrl    = TextEditingController();
  bool   _searchOpen   = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(chatProvider.notifier).init();
      await ref.read(chatProvider.notifier).loadConversations();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _formatTime(DateTime dt) {
    final now  = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${dt.day}/${dt.month}/${dt.year % 100}';
    }
  }

  List<Conversation> _filtered(List<Conversation> list) {
    return list.where((conv) {
      final q           = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          conv.displayName.toLowerCase().contains(q) ||
          conv.lastMsg.toLowerCase().contains(q);

      switch (_activeFilter) {
        case 'Unread':     return matchSearch && conv.unreadCount > 0;
        case 'Favourites': return matchSearch && conv.isPinned;
        case 'Groups':     return matchSearch && conv.type == 'group';
        default:           return matchSearch;
      }
    }).toList();
  }

  Future<void> _openChat(Conversation conv) async {
    ref.read(chatProvider.notifier).openConversation(conv);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChatScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatState    = ref.watch(chatProvider);
    final filteredList = _filtered(chatState.conversations);
    final c            = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg2,
        title: _searchOpen
            ? TextField(
          controller:  _searchCtrl,
          autofocus:   true,
          style:       TextStyle(color: c.text),
          onChanged:   (v) => setState(() => _searchQuery = v),
          decoration:  InputDecoration(
            hintText:  'Search…',
            hintStyle: TextStyle(color: c.text3),
            border:    InputBorder.none,
          ),
        )
            : Text(
          'Chats',
          style: TextStyle(color: c.text, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(_searchOpen ? Icons.close : Icons.search, color: c.text2),
            onPressed: () => setState(() {
              _searchOpen = !_searchOpen;
              if (!_searchOpen) {
                _searchQuery = '';
                _searchCtrl.clear();
              }
            }),
          ),
          IconButton(
            icon:      Icon(Icons.more_vert, color: c.text2),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(c),
          Expanded(
            child: chatState.loadingConvs && filteredList.isEmpty
                ? Center(child: CircularProgressIndicator(color: c.green))
                : filteredList.isEmpty
                ? Center(
              child: Text(
                'No conversations yet.',
                style: TextStyle(color: c.text3),
              ),
            )
                : RefreshIndicator(
              color: c.green,
              onRefresh: () =>
                  ref.read(chatProvider.notifier).loadConversations(),
              child: ListView.builder(
                itemCount: filteredList.length,
                itemBuilder: (_, i) {
                  final conv = filteredList[i];
                  return _ConversationTile(
                    conversation: conv,
                    timeStr: _formatTime(
                      conv.lastMessage?.time ?? conv.updatedAt,
                    ),
                    onTap: () => _openChat(conv),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(AppColors c) {
    const tags = ['All', 'Unread', 'Favourites', 'Groups'];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        padding:         const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount:       tags.length,
        itemBuilder: (_, i) {
          final active = _activeFilter == tags[i];
          return GestureDetector(
            onTap: () => setState(() => _activeFilter = tags[i]),
            child: Container(
              margin:     const EdgeInsets.only(right: 8),
              padding:    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color:        active ? c.green.withOpacity(0.2) : c.bg3,
                borderRadius: BorderRadius.circular(16),
                border:       active ? Border.all(color: c.green) : null,
              ),
              child: Text(
                tags[i],
                style: TextStyle(
                  color:      active ? c.green : c.text2,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Conversation Tile
// ─────────────────────────────────────────────────────────────────────────────
class _ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final String       timeStr;
  final VoidCallback onTap;

  const _ConversationTile({
    required this.conversation,
    required this.timeStr,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            WAAvatar(
              name:     conversation.displayName,
              imageUrl: conversation.displayAvatar,
              isOnline: conversation.otherUser?.online ?? false,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          conversation.displayName,
                          overflow:   TextOverflow.ellipsis,
                          style: TextStyle(
                            color:      c.text,
                            fontSize:   16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        timeStr,
                        style: TextStyle(
                          color:    conversation.unreadCount > 0 ? c.green : c.text3,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.isTyping ? 'typing…' : conversation.lastMsg,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color:    conversation.isTyping ? c.green : c.text2,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (conversation.isMuted)
                        Icon(Icons.volume_off, size: 16, color: c.text3),
                      if (conversation.unreadCount > 0)
                        Container(
                          margin:     const EdgeInsets.only(left: 4),
                          padding:    const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: c.green,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${conversation.unreadCount}',
                            style: const TextStyle(
                              color:    Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}