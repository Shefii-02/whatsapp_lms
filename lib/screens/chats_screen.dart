import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme_2.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import '../providers/theme_provider.dart';
import '../providers/chat_provider.dart';
import 'updates_screen.dart';
import 'chat_screen.dart';

class ChatsScreen extends ConsumerStatefulWidget {
  const ChatsScreen({super.key});

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final chats = ref.watch(chatsProvider);
    return Scaffold(
      backgroundColor: AppColors.of(context).bg2,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // ── App Bar
          Container(
            color: AppColors.of(context).bg2,
            child: SafeArea(
              bottom: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppTheme.appName,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.of(context).text,
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.of(context).bg3,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () =>
                                ref.read(themeModeProvider.notifier).toggleTheme(),
                            icon: Icon(
                              isDark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              color: AppColors.of(context).green,
                            ),
                            tooltip: isDark
                                ? 'Switch to Light'
                                : 'Switch to Dark',
                          ),
                        ),
                        // IconButton(
                        //   icon: Icon(Icons.photo_camera_outlined, color: AppColors.of(context).text2),
                        //   onPressed: () {},
                        // ),
                        SizedBox(width: 8,),
                        GestureDetector(
                          onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const UpdatesScreen())),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.of(context).bg3,
                              shape: BoxShape.circle,
                            ),
                            width: 50, height: 50,
                            child: Icon(Icons.notifications_active,
                              color: Colors.green),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                  const WASearchBar(hint: 'Search'),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
          // ── Filter Chips
          const FilterChipRow(
            labels: ['All', 'Unread', 'Groups','My Courses'],
          ),

          // ── List
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(height: 10),
                // Archived row
                // _ArchivedRow(),
                // Divider(height: 0.5, color: AppColors.of(context).divider, indent: 80),
                ...chats.asMap().entries.map((entry) {
                  final i = entry.key;
                  final chat = entry.value;
                  return Column(
                    children: [
                      _ChatTile(chat: chat, timeStr: _formatTime(chat.time)),
                      if (i < chats.length - 1) const SizedBox(height: 8),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
      // FAB
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () => Navigator.push(context,
      //     MaterialPageRoute(builder: (_) => const ChatScreen())),
      //   backgroundColor: AppColors.of(context).green,
      //   elevation: 4,
      //   child: Icon(Icons.chat_outlined, color: Colors.white),
      // ),
    );
  }
}

class _ArchivedRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.of(context).bg3,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.archive_outlined,
                color: AppColors.of(context).text2,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Archived',
                style: TextStyle(
                  fontSize: 17,
                  color: AppColors.of(context).text,
                ),
              ),
            ),
            Text(
              '3',
              style: TextStyle(
                color: AppColors.of(context).text3,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final Chat chat;
  final String timeStr;
  const _ChatTile({required this.chat, required this.timeStr});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/chat/${chat.id}'),
      splashColor: AppColors.of(context).bg3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            WAAvatar(emoji: chat.avatar, isOnline: chat.isOnline),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name row
                  Row(
                    children: [
                      if (chat.isPinned)
                        Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.push_pin,
                            size: 13,
                            color: AppColors.of(context).text3,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          chat.name,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            color: AppColors.of(context).text,
                          ),
                        ),
                      ),
                      Text(
                        timeStr,
                        style: TextStyle(
                          fontSize: 12,
                          color: chat.unread > 0
                              ? (chat.isMuted
                                    ? AppColors.of(context).text3
                                    : AppColors.of(context).green)
                              : AppColors.of(context).text3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  // Preview row
                  Row(
                    children: [
                      if (chat.isTyping)
                        Expanded(
                          child: Text(
                            'typing…',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.of(context).green,
                              fontStyle: FontStyle.italic,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                      else if (chat.isDeleted)
                        Expanded(
                          child: Text(
                            'This message was deleted',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.of(context).text3,
                              fontStyle: FontStyle.italic,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                      else
                        Expanded(
                          child: Text(
                            chat.lastMessage,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.of(context).text3,
                            ),
                          ),
                        ),
                      const SizedBox(width: 6),
                      if (chat.isMuted)
                        Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.volume_off,
                            size: 14,
                            color: AppColors.of(context).text3,
                          ),
                        ),
                      if (chat.unread > 0)
                        UnreadBadge(count: chat.unread, muted: chat.isMuted),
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
