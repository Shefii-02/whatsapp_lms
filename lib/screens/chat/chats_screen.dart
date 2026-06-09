// lib/screens/chats_screen.dart
import 'package:shared_preferences/shared_preferences.dart';

import '../../screens/courses/courses_screen.dart';
import '../../screens/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/widgets.dart';
import '../../providers/theme_provider.dart';
import '../../providers/chat_provider.dart';
import '../classes/today_classes_screen.dart';
import '../updates_screen.dart';
import 'chat_screen.dart';

class ChatsScreen extends ConsumerStatefulWidget {
  const ChatsScreen({super.key});

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  String _searchQuery  = '';
  String _activeFilter = 'All';
  final  _searchCtrl   = TextEditingController();
  bool   _searchOpen   = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showSafetyAlertOncePerDay(context);
    });

    Future.microtask(() async {
      await ref.read(chatProvider.notifier).init();
      await ref.read(chatProvider.notifier).loadConversations();
    });
  }

  Future<void> showSafetyAlertOncePerDay(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    // ✅ Check if user disabled alert permanently
    final isDisabled = prefs.getBool('chat_alert_disabled') ?? false;
    if (isDisabled) return;

    // ✅ Check daily logic
    final today = DateTime.now().toIso8601String().split('T')[0];
    final lastShownDate = prefs.getString('chat_alert_date');

    if (lastShownDate == today) return;

    bool dontShowAgain = false;

    // ✅ Show dialog
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("⚠️ Safety Alert"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "For app verification, never share your login details, OTP, or personal information with anyone.",
                  ),
                  const SizedBox(height: 12),

                  // ✅ Checkbox
                  Row(
                    children: [
                      Checkbox(
                        value: dontShowAgain,
                        onChanged: (val) {
                          setState(() {
                            dontShowAgain = val ?? false;
                          });
                        },
                      ),
                      const Expanded(
                        child: Text(
                          "Don't show again",
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    Navigator.pop(context);

                    // ✅ Save today's date
                    await prefs.setString('chat_alert_date', today);

                    // ✅ Save permanent disable
                    if (dontShowAgain) {
                      await prefs.setBool('chat_alert_disabled', true);
                    }
                  },
                  child: const Text("OK"),
                ),
              ],
            );
          },
        );
      },
    );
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
        case 'Groups':     return matchSearch && conv.isGroup;
        case 'My Courses': return matchSearch && conv.isCourse;
        default:           return matchSearch;
      }
    }).toList();
  }

  // Pass the full Conversation object so ChatScreen can call openConversation
  // on init — no partial state bleed during the push animation.
  void _openChat(Conversation conv) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(conversation: conv),
      ),
    ).then((_) {
      // Refresh conversation list when returning from chat
      if (mounted) {
        ref.read(chatProvider.notifier).loadConversations();
      }
    });
  }

  void _showConversationMenu(BuildContext context, Conversation conv) {
    final c = AppColors.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(width: 40, height: 4, color: Colors.grey),
              const SizedBox(height: 16),

              ListTile(
                leading: Icon(
                  conv.isPinned
                      ? Icons.push_pin
                      : Icons.push_pin_outlined,
                  color: c.text2,
                ),
                title: Text(
                  conv.isPinned ? 'Unpin' : 'Pin',
                  style: TextStyle(color: c.text),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ref
                      .read(chatProvider.notifier)
                      .togglePinConversation(conv.id);
                },
              ),

              ListTile(
                leading: Icon(
                  conv.isMuted ? Icons.volume_up : Icons.volume_off,
                  color: c.text2,
                ),
                title: Text(
                  conv.isMuted ? 'Unmute' : 'Mute',
                  style: TextStyle(color: c.text),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ref
                      .read(chatProvider.notifier)
                      .toggleMute(conv.id);
                },
              ),

              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: Text(
                  conv.isGroup ? 'Leave Group' : 'Delete Chat',
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);

                  if (conv.isGroup) {
                    ref.read(chatProvider.notifier).leaveGroup(conv.id);
                  } else {
                    ref
                        .read(chatProvider.notifier)
                        .deleteConversation(conv.id);
                  }
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode    = ref.watch(themeModeProvider);
    final isDark       = themeMode == ThemeMode.dark;
    final chatState    = ref.watch(chatProvider);
    final filteredList = _filtered(chatState.conversations);
    final c            = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.bg2,
      appBar: AppBar(
        backgroundColor: c.bg2,
        elevation: 0,
        title: _searchOpen
            ? TextField(
          controller: _searchCtrl,
          autofocus:  true,
          style:      TextStyle(color: c.text),
          onChanged:  (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(
            hintText:  'Search…',
            hintStyle: TextStyle(color: c.text3),
            border:    InputBorder.none,
          ),
        )
            : Text(
          AppTheme.appName,
          style: TextStyle(
            color:      c.text,
            fontSize:   22,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          // Search toggle
          IconButton(
            icon: Icon(
              _searchOpen ? Icons.close : Icons.search,
              color: c.text2,
            ),
            onPressed: () => setState(() {
              _searchOpen = !_searchOpen;
              if (!_searchOpen) {
                _searchQuery = '';
                _searchCtrl.clear();
              }
            }),
          ),
          // Theme toggle
          Container(
            margin:     const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: c.bg3, shape: BoxShape.circle),
            child: IconButton(
              onPressed: () =>
                  ref.read(themeModeProvider.notifier).toggleTheme(),
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                color: c.green,
              ),
              tooltip: isDark ? 'Switch to Light' : 'Switch to Dark',
            ),
          ),
          const SizedBox(width: 8),
          // Notifications
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UpdatesScreen()),
            ),
            child: Container(
              margin:     const EdgeInsets.symmetric(vertical: 8),
              width:      40,
              height:     40,
              decoration: BoxDecoration(color: c.bg3, shape: BoxShape.circle),
              child: const Icon(Icons.notifications_active, color: Colors.green),
            ),
          ),
          const SizedBox(width: 8),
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
              color:     c.green,
              onRefresh: () =>
                  ref.read(chatProvider.notifier).loadConversations(),
              child: ListView.builder(
                padding:   EdgeInsets.zero,
                itemCount: filteredList.length,
                itemBuilder: (_, i) {
                  final conv = filteredList[i];
                  return Column(
                    children: [
                      if (i == 0) const SizedBox(height: 10),
                      _ConversationTile(
                        onLongPress: () =>
                            _showConversationMenu(context, conv),
                        conversation: conv,
                        timeStr: _formatTime(
                          conv.lastMessage?.time ?? conv.updatedAt,
                        ),
                        onTap: () => _openChat(conv),
                      ),
                      if (i < filteredList.length - 1)
                        const SizedBox(height: 8),
                    ],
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
    const tags = ['All', 'Unread', 'Groups','Today Classes', 'My Courses'];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        padding:         const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount:       tags.length,
        itemBuilder: (_, i) {
          final active = _activeFilter == tags[i];
          return GestureDetector(
            onTap: () {
              if (tags[i] == 'Today Classes') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TodayClassesScreen()),
                );
                return;
              }

              if (tags[i] == 'My Courses') {          // ✅ no leading space
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CoursesScreen()),
                );
                return;                                // ✅ return so setState isn't called
              }

              setState(() => _activeFilter = tags[i]);
            },
            // onTap: () => setState(() => _activeFilter = tags[i]),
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
  final VoidCallback? onLongPress;


  const _ConversationTile({
    required this.onLongPress,
    required this.conversation,
    required this.timeStr,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c    = AppColors.of(context);
    final conv = conversation;

    return InkWell(
      onLongPress: onLongPress,
      onTap:       onTap,
      splashColor: c.bg3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            WAAvatar(
              name:     conv.displayName,
              imageUrl: conv.displayAvatar,
              isOnline: conv.otherUser?.online ?? false,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Name row
                  Row(
                    children: [
                      if (conv.isPinned)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(Icons.push_pin, size: 13, color: c.text3),
                        ),
                      Expanded(
                        child: Text(
                          conv.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize:   17,
                            fontWeight: FontWeight.w600,
                            color:      c.text,
                          ),
                        ),
                      ),
                      Text(
                        timeStr,
                        style: TextStyle(
                          fontSize: 12,
                          color: conv.unreadCount > 0
                              ? (conv.isMuted ? c.text3 : c.green)
                              : c.text3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  // ── Preview row
                  Row(
                    children: [
                      if (conv.isTyping)
                        Expanded(
                          child: Text(
                            'typing…',
                            overflow:  TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize:  14,
                              color:     c.green,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        )
                      else if (conv.isDeleted)
                        Expanded(
                          child: Text(
                            'This message was deleted',
                            overflow:  TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize:  14,
                              color:     c.text3,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: Text(
                            conv.lastMsg,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, color: c.text3),
                          ),
                        ),
                      const SizedBox(width: 6),
                      if (conv.isMuted)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(Icons.volume_off, size: 14, color: c.text3),
                        ),
                      if (conv.unreadCount > 0)
                        UnreadBadge(
                          count: conv.unreadCount,
                          muted: conv.isMuted,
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
