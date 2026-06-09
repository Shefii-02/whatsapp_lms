// lib/screens/chat/chat_appbar.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../router/app_router.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/widgets.dart';
import 'call_students_bottom_sheet.dart';
import 'chats_screen.dart';
import 'media_links_docs_sheet.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Chat AppBar
// ─────────────────────────────────────────────────────────────────────────────
class ChatAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final Conversation? conv;
  final ChatState state;
  final VoidCallback onBack;
  final VoidCallback onSearchToggle;
  final bool searchActive;

  const ChatAppBar({
    super.key,
    required this.conv,
    required this.state,
    required this.onBack,
    required this.onSearchToggle,
    this.searchActive = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final isGroup = conv?.isGroup ?? false;
    final typingCount = state.typingStates.entries
        .where((e) => e.value && e.key != state.me?.id)
        .length;
    final userRole = ref.watch(authProvider).userRole;
    return AppBar(
      backgroundColor: c.bg2,
      elevation: 0,
      titleSpacing: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: c.text),
        onPressed: onBack,
      ),
      title: conv == null
          ? const SizedBox.shrink()
          : GestureDetector(
              onTap: () => _showProfileSheet(context, conv!, c, isGroup),
              child: Row(
                children: [
                  WAAvatar(
                    name: conv!.displayName,
                    imageUrl: conv!.displayAvatar,
                    isOnline: conv!.otherUser?.online ?? false,
                    showRing: true,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          conv!.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: c.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (typingCount > 0)
                          Text(
                            typingCount == 1
                                ? 'typing…'
                                : '$typingCount typing…',
                            style: TextStyle(color: c.green, fontSize: 12),
                          )
                        else if (!isGroup && conv!.otherUser?.online == true)
                          Text(
                            'online',
                            style: TextStyle(color: c.green, fontSize: 12),
                          )
                        else if (isGroup)
                          Text(
                            'Group',
                            style: TextStyle(color: c.text3, fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      actions: [
        const SizedBox(width: 4),
        _CircleIconBtn(
          icon: Icons.call_outlined,
          color: c.text2,
          onTap: () => userRole == 'student'
              ? _handleCall(context, conv, isGroup, isVideo: false)
              : CallStudentsBottomSheet.show(
                  context,
                  courseId: conv!.moduleId,
                  conversationId: conv!.id,
                  mode: BottomSheetMode.call,
                ),
        ),
        const SizedBox(width: 4),
        if (userRole != 'student')
        _CircleIconBtn(
          icon: conv?.isMuted == true
              ? Icons.notifications_off_outlined
              : Icons.notifications_active_outlined,
          color: conv?.isMuted == true ? c.text3 : Colors.green,
          onTap: () => CallStudentsBottomSheet.show(
            context,
            courseId:       conv!.moduleId,
            conversationId: conv!.id,
            mode:           BottomSheetMode.notification,
          ),
        ),
        const SizedBox(width: 4),
        _CircleIconBtn(
          icon: Icons.more_vert,
          color: c.text2,
          onTap: () => _showMoreMenu(context, conv, isGroup, c, ref),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ── Call ─────────────────────────────────────────────────────────────────
  void _handleCall(
    BuildContext ctx,
    Conversation? conv,
    bool isGroup, {
    required bool isVideo,
  }) {
    if (conv == null) return;
    if (isGroup) {
      _showGroupCallPicker(ctx, conv, isVideo);
    } else {
      _launchCall(
        ctx,
        conv.displayName,
        conv.displayAvatar ?? '',
        isVideo: isVideo,
      );
    }
  }

  void _launchCall(
    BuildContext ctx,
    String name,
    String avatar, {
    required bool isVideo,
  }) {
    showGeneralDialog(
      context: ctx,
      barrierDismissible: false,
      pageBuilder: (_, __, ___) =>
          _CallingOverlay(name: name, avatar: avatar, isVideo: isVideo),
    );
  }

  void _showGroupCallPicker(
    BuildContext ctx,
    Conversation conv,
    bool isVideo,
  ) {
    final c = AppColors.of(ctx);
    showModalBottomSheet(
      context: ctx,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _GroupCallPicker(
        conv: conv,
        isVideo: isVideo,
        c: c,
        onCall: (name, av) {
          Navigator.pop(ctx);
          _launchCall(ctx, name, av, isVideo: isVideo);
        },
      ),
    );
  }

  // ── Notification ──────────────────────────────────────────────────────────
  // FIX: added WidgetRef ref parameter so the sheet can call toggleMute()
  void _showNotificationSheet(
    BuildContext ctx,
    Conversation? conv,
    bool isGroup,
    AppColors c,
    WidgetRef ref,
  ) {
    if (conv == null) return;
    showModalBottomSheet(
      context: ctx,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NotificationSheet(
        conv: conv,
        isGroup: isGroup,
        c: c,
        ref: ref,
      ),
    );
  }

  // ── More menu ─────────────────────────────────────────────────────────────
  void _showMoreMenu(
    BuildContext ctx,
    Conversation? conv,
    bool isGroup,
    AppColors c,
    WidgetRef ref,
  ) {
    if (conv == null) return;
    showModalBottomSheet(
      context: ctx,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _MoreMenuSheet(
        conv: conv,
        isGroup: isGroup,
        c: c,
        ref: ref,
        onSearchTap: () {
          Navigator.pop(ctx);
          onSearchToggle();
        },
        onPinnedTap: () {
          Navigator.pop(ctx);
          _showPinnedMessages(ctx, ref, c);
        },
        onMediaTap: () {
          Navigator.pop(ctx);
          _showMediaSheet(ctx, ref, c);
        },
      ),
    );
  }

  // ── Pinned messages viewer ────────────────────────────────────────────────
  void _showPinnedMessages(BuildContext ctx, WidgetRef ref, AppColors c) {
    final pinned =
        ref.read(chatProvider).messages.where((m) => m.isPinned).toList();
    showModalBottomSheet(
      context: ctx,
      backgroundColor: c.bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _PinnedMessagesSheet(pinned: pinned, c: c),
    );
  }

  // ── Media / links / docs viewer ───────────────────────────────────────────
  void _showMediaSheet(BuildContext ctx, WidgetRef ref, AppColors c) {
    // Use activeConv from provider — conv id is what the sheet needs
    final conv = ref.read(chatProvider).activeConv;
    if (conv == null) return;

    showModalBottomSheet(
      context: ctx,
      backgroundColor: c.bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      // Pass Conversation object; sheet reads conv.id for the API call
      builder: (_) => MediaLinksDocsSheet(conv: conv, c: c),
    );
  }

  // ── Profile sheet ─────────────────────────────────────────────────────────
  void _showProfileSheet(
    BuildContext ctx,
    Conversation conv,
    AppColors c,
    bool isGroup,
  ) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: c.bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ProfileSheet(conv: conv, c: c, isGroup: isGroup),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Circle icon button
// ─────────────────────────────────────────────────────────────────────────────
class _CircleIconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleIconBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: c.bg3, shape: BoxShape.circle),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Calling overlay
// ─────────────────────────────────────────────────────────────────────────────
class _CallingOverlay extends StatelessWidget {
  final String name;
  final String avatar;
  final bool isVideo;

  const _CallingOverlay({
    required this.name,
    required this.avatar,
    required this.isVideo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.white12,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: const TextStyle(fontSize: 48, color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isVideo ? 'Video calling…' : 'Calling…',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 15,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CallBtn(
                    icon: Icons.mic_off,
                    label: 'Mute',
                    color: Colors.white24,
                    onTap: () {},
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.call_end,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                  _CallBtn(
                    icon: isVideo ? Icons.videocam_off : Icons.volume_up,
                    label: isVideo ? 'Camera' : 'Speaker',
                    color: Colors.white24,
                    onTap: () {},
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

class _CallBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _CallBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Group call picker
// ─────────────────────────────────────────────────────────────────────────────
class _GroupCallPicker extends StatelessWidget {
  final Conversation conv;
  final bool isVideo;
  final AppColors c;
  final void Function(String name, String avatar) onCall;

  const _GroupCallPicker({
    required this.conv,
    required this.isVideo,
    required this.c,
    required this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    final members = [
      {'name': 'All members', 'avatar': ''},
      if (conv.otherUser != null)
        {
          'name': conv.otherUser!.name,
          'avatar': conv.otherUser!.avatar ?? '',
        },
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        _appbarSheetHandle(c),
        const SizedBox(height: 16),
        Text(
          isVideo ? 'Video call with…' : 'Call…',
          style: TextStyle(
            color: c.text,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ...members.map(
          (m) => ListTile(
            leading: CircleAvatar(
              backgroundColor: c.bg3,
              child: Text(
                (m['name'] as String)[0].toUpperCase(),
                style: TextStyle(color: c.green),
              ),
            ),
            title: Text(
              m['name'] as String,
              style: TextStyle(color: c.text, fontSize: 15),
            ),
            trailing: Icon(
              isVideo ? Icons.videocam : Icons.call,
              color: c.green,
            ),
            onTap: () => onCall(m['name'] as String, m['avatar'] as String),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Notification sheet
// ─────────────────────────────────────────────────────────────────────────────
class _NotificationSheet extends StatefulWidget {
  final Conversation conv;
  final bool isGroup;
  final AppColors c;
  // FIX: added ref so toggleMute() can be called from the sheet
  final WidgetRef ref;

  const _NotificationSheet({
    required this.conv,
    required this.isGroup,
    required this.c,
    required this.ref,
  });

  @override
  State<_NotificationSheet> createState() => _NotificationSheetState();
}

class _NotificationSheetState extends State<_NotificationSheet> {
  late bool _muted;

  @override
  void initState() {
    super.initState();
    _muted = widget.conv.isMuted;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: _appbarSheetHandle(c)),
          const SizedBox(height: 16),
          Text(
            'Notifications',
            style: TextStyle(
              color: c.text,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _SheetTile(
            icon: _muted
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
            iconColor: _muted ? c.green : c.text3,
            label: _muted ? 'Unmute notifications' : 'Mute notifications',
            c: c,
            // FIX: was only toggling local _muted state but never calling
            // toggleMute() — now calls the notifier so state + API are updated
            onTap: () {
              setState(() => _muted = !_muted);
              widget.ref.read(chatProvider.notifier).toggleMute(widget.conv.id);
            },
          ),
          if (!_muted) ...[
            const SizedBox(height: 8),
            Text(
              'Mute for…',
              style: TextStyle(color: c.text3, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['8 hours', '1 week', 'Always']
                  .map(
                    (d) => ActionChip(
                      label: Text(d),
                      backgroundColor: c.bg3,
                      labelStyle: TextStyle(color: c.text2),
                      onPressed: () {
                        setState(() => _muted = true);
                        widget.ref
                            .read(chatProvider.notifier)
                            .toggleMute(widget.conv.id);
                        Navigator.pop(context);
                      },
                    ),
                  )
                  .toList(),
            ),
          ],
          if (widget.isGroup) ...[
            const Divider(height: 24),
            Text(
              'Call alerts',
              style: TextStyle(color: c.text3, fontSize: 13),
            ),
            const SizedBox(height: 8),
            _SheetTile(
              icon: Icons.person_outline,
              iconColor: c.green,
              label: 'Alert when a specific student calls',
              c: c,
              onTap: () => Navigator.pop(context),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  More menu sheet
// ─────────────────────────────────────────────────────────────────────────────
class _MoreMenuSheet extends StatelessWidget {
  final Conversation conv;
  final bool isGroup;
  final AppColors c;
  final WidgetRef ref;
  final VoidCallback onSearchTap;
  final VoidCallback onPinnedTap;
  final VoidCallback onMediaTap;

  const _MoreMenuSheet({
    required this.conv,
    required this.isGroup,
    required this.c,
    required this.ref,
    required this.onSearchTap,
    required this.onPinnedTap,
    required this.onMediaTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: _appbarSheetHandle(c)),
          const SizedBox(height: 12),
          _SheetTile(
            icon: Icons.search,
            iconColor: c.text2,
            label: 'Search messages',
            c: c,
            onTap: onSearchTap,
          ),
          _SheetTile(
            icon: Icons.push_pin_outlined,
            iconColor: c.text2,
            label: 'Pinned messages',
            c: c,
            onTap: onPinnedTap,
          ),
          _SheetTile(
            icon: conv.isMuted
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
            iconColor: c.text2,
            label: conv.isMuted ? 'Unmute notifications' : 'Mute notifications',
            c: c,
            // FIX: was only calling Navigator.pop without toggling mute
            onTap: () {
              Navigator.pop(context);
              ref.read(chatProvider.notifier).toggleMute(conv.id);
            },
          ),
          _SheetTile(
            icon: Icons.perm_media_outlined,
            iconColor: c.text2,
            label: 'Media, links & docs',
            c: c,
            onTap: onMediaTap,
          ),
          _SheetTile(
            icon: Icons.flag_outlined,
            iconColor: Colors.orange,
            label: 'Report conversation',
            c: c,
            onTap: () {
              Navigator.pop(context);
              _reportConversationSheet(context);
            },
          ),
          if (isGroup) ...[
            const Divider(height: 8),
            _SheetTile(
              icon: Icons.exit_to_app,
              iconColor: Colors.red,
              label: 'Leave group',
              c: c,
              onTap: () {
                Navigator.pop(context);
                _confirmLeave(context);
              },
            ),
          ],
        ],
      ),
    );
  }

  void _reportConversationSheet(BuildContext context) {
    const reasons = [
      'Spam',
      'Inappropriate content',
      'Harassment or bullying',
      'False information',
      // 'Other',
    ];
    String? selected;
    final TextEditingController otherCtrl = TextEditingController();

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(child: _appbarSheetHandle(c)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.flag_outlined, color: Colors.orange),
                    const SizedBox(width: 10),
                    Text(
                      'Report conversation',
                      style: TextStyle(
                        color: c.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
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
                                borderSide: BorderSide(
                                  color: Colors.orange,
                                  width: 1.5,
                                ),
                              ),
                              counterStyle:
                                  TextStyle(color: c.text3, fontSize: 11),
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
                            ref
                                .read(chatProvider.notifier)
                                .reportConversation(conv.id, reason);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Conversation reported',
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
          );
        },
      ),
    ).whenComplete(() => otherCtrl.dispose());
  }

  Future<void> _confirmLeave(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: c.bg2,
        title: Text('Leave group?', style: TextStyle(color: c.text)),
        content: Text(
          "You won't receive messages from this group.",
          style: TextStyle(color: c.text2),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: TextStyle(color: c.text2)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Leave', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (result != true) return;

    await ref.read(chatProvider.notifier).leaveGroup(conv.id);

    // ✅ GLOBAL SNACKBAR (NO CONTEXT CRASH EVER)
    // scaffoldMessengerKey.currentState?.showSnackBar(
    //   const SnackBar(content: Text('Left group')),
    // );

    // ✅ SAFE NAVIGATION (GO ROUTER FIX)
    rootNavigatorKey.currentContext?.go('/chats');
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Pinned messages sheet
// ─────────────────────────────────────────────────────────────────────────────
class _PinnedMessagesSheet extends StatelessWidget {
  final List<ChatMessage> pinned;
  final AppColors c;

  const _PinnedMessagesSheet({required this.pinned, required this.c});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (_, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                _appbarSheetHandle(c),
                const Spacer(),
                Text(
                  'Pinned Messages',
                  style: TextStyle(
                    color: c.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          if (pinned.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                'No pinned messages',
                style: TextStyle(color: c.text3, fontSize: 14),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                controller: scroll,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: pinned.length,
                separatorBuilder: (_, __) => Divider(color: c.bg3),
                itemBuilder: (_, i) {
                  final m = pinned[i];
                  final t = m.time;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Icon(Icons.push_pin, size: 16, color: c.green),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.text.isEmpty ? '📎 Attachment' : m.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: c.text, fontSize: 14),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${t.day}/${t.month}/${t.year}  '
                                '${t.hour.toString().padLeft(2, '0')}:'
                                '${t.minute.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: c.text3,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Media / Links / Docs sheet
// ─────────────────────────────────────────────────────────────────────────────
class _MediaLinksDocsSheet extends StatefulWidget {
  final List<ChatMessage> messages;
  final AppColors c;

  const _MediaLinksDocsSheet({required this.messages, required this.c});

  @override
  State<_MediaLinksDocsSheet> createState() => _MediaLinksDocsSheetState();
}

class _MediaLinksDocsSheetState extends State<_MediaLinksDocsSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final media = widget.messages
        .where(
          (m) => m.type == MessageType.image || m.type == MessageType.video,
        )
        .toList();
    final links =
        widget.messages.where((m) => m.type == MessageType.link).toList();
    final docs =
        widget.messages.where((m) => m.type == MessageType.file).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (_, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                _appbarSheetHandle(c),
                const SizedBox(height: 12),
                Text(
                  'Media, links & docs',
                  style: TextStyle(
                    color: c.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TabBar(
                  controller: _tabs,
                  indicatorColor: c.green,
                  labelColor: c.green,
                  unselectedLabelColor: c.text3,
                  tabs: const [
                    Tab(text: 'Media'),
                    Tab(text: 'Links'),
                    Tab(text: 'Docs'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                // Media grid
                media.isEmpty
                    ? _emptyTab('No media', c)
                    : GridView.builder(
                        controller: scroll,
                        padding: const EdgeInsets.all(4),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 2,
                          crossAxisSpacing: 2,
                        ),
                        itemCount: media.length,
                        itemBuilder: (_, i) => Container(
                          color: c.bg3,
                          child: Icon(
                            media[i].type == MessageType.video
                                ? Icons.play_circle_outline
                                : Icons.image_outlined,
                            color: c.text3,
                          ),
                        ),
                      ),
                // Links
                links.isEmpty
                    ? _emptyTab('No links', c)
                    : ListView.builder(
                        controller: scroll,
                        itemCount: links.length,
                        itemBuilder: (_, i) => ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: c.bg3,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.link, color: c.green),
                          ),
                          title: Text(
                            links[i].linkTitle ?? links[i].text,
                            style: TextStyle(color: c.text, fontSize: 14),
                          ),
                          subtitle: Text(
                            links[i].linkUrl ?? '',
                            style: TextStyle(
                              color: c.green,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                // Docs
                docs.isEmpty
                    ? _emptyTab('No documents', c)
                    : ListView.builder(
                        controller: scroll,
                        itemCount: docs.length,
                        itemBuilder: (_, i) => ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: c.bg3,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.insert_drive_file_outlined,
                              color: c.green,
                            ),
                          ),
                          title: Text(
                            docs[i].fileName ?? 'Document',
                            style: TextStyle(color: c.text, fontSize: 14),
                          ),
                          subtitle: docs[i].fileSize != null
                              ? Text(
                                  _fmtSize(docs[i].fileSize!),
                                  style: TextStyle(
                                    color: c.text3,
                                    fontSize: 12,
                                  ),
                                )
                              : null,
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyTab(String label, AppColors c) => Center(
        child: Text(
          label,
          style: TextStyle(color: c.text3, fontSize: 14),
        ),
      );

  String _fmtSize(int b) {
    if (b < 1024) return '${b}B';
    if (b < 1048576) return '${(b / 1024).toStringAsFixed(1)}KB';
    return '${(b / 1048576).toStringAsFixed(1)}MB';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Profile sheet
// ─────────────────────────────────────────────────────────────────────────────
class _ProfileSheet extends StatelessWidget {
  final Conversation conv;
  final AppColors c;
  final bool isGroup;

  const _ProfileSheet({
    required this.conv,
    required this.c,
    required this.isGroup,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.55,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, scroll) => SingleChildScrollView(
        controller: scroll,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            children: [
              _appbarSheetHandle(c),
              const SizedBox(height: 20),
              CircleAvatar(
                radius: 42,
                backgroundColor: c.bg3,
                child: Text(
                  conv.displayName.isNotEmpty
                      ? conv.displayName[0].toUpperCase()
                      : '?',
                  style: TextStyle(fontSize: 36, color: c.green),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                conv.displayName,
                style: TextStyle(
                  color: c.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!isGroup && conv.otherUser?.online == true)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Online',
                    style: TextStyle(color: c.green, fontSize: 13),
                  ),
                ),
              const SizedBox(height: 24),
              if (!isGroup && conv.otherUser?.email != null)
                _InfoRow(
                  label: 'Email',
                  value: conv.otherUser!.email!,
                  c: c,
                ),
              _InfoRow(label: 'Type', value: conv.type, c: c),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  final AppColors c;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.c,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 90,
              child: Text(
                label,
                style: TextStyle(color: c.text3, fontSize: 13),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(color: c.text, fontSize: 15),
              ),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Shared handle widget — named _appbarSheetHandle to avoid collision with
//  the _bubbleSheetHandle in message_bubble.dart
// ─────────────────────────────────────────────────────────────────────────────
Widget _appbarSheetHandle(AppColors c) => Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: c.text3.withOpacity(0.3),
        borderRadius: BorderRadius.circular(2),
      ),
    );

class _SheetTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final AppColors c;
  final VoidCallback onTap;

  const _SheetTile({
    required this.icon,
    required this.iconColor,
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
            color: iconColor.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(label, style: TextStyle(color: c.text, fontSize: 15)),
        onTap: onTap,
      );
}
