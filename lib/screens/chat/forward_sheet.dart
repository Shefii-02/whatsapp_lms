import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/widgets.dart';

class ForwardSheet extends ConsumerStatefulWidget {
  final ChatMessage msg;
  final AppColors c;

  const ForwardSheet({
    super.key,
    required this.msg,
    required this.c,
  });

  @override
  ConsumerState<ForwardSheet> createState() => _ForwardSheetState();
}

enum _ConvFilter { all, individual, group }

class _ForwardSheetState extends ConsumerState<ForwardSheet> {
  final Set<int> _selected = {};
  final _searchCtrl = TextEditingController();
  String _query = '';
  _ConvFilter _filter = _ConvFilter.all;

  AppColors get c => widget.c;
  ChatMessage get msg => widget.msg;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String get _preview {
    switch (msg.type) {
      case MessageType.image:
        return '🖼️ Photo';
      case MessageType.video:
        return '🎥 Video';
      case MessageType.audio:
      case MessageType.voice:
        return '🎤 Voice message';
      case MessageType.file:
        return '📎 ${msg.fileName ?? 'File'}';
      default:
        return msg.text.isEmpty ? '📎 Attachment' : msg.text;
    }
  }

  List<Conversation> _filtered(List<Conversation> convs) {
    var result = convs;

    // Apply individual/group filter
    if (_filter == _ConvFilter.individual) {
      result = result.where((conv) => !conv.isGroup).toList();
    } else if (_filter == _ConvFilter.group) {
      result = result.where((conv) => conv.isGroup).toList();
    }

    // Apply search query
    if (_query.trim().isNotEmpty) {
      final q = _query.toLowerCase().trim();
      result = result
          .where((conv) => conv.displayName.toLowerCase().contains(q))
          .toList();
    }

    return result;
  }

  Future<void> _forward() async {
    await ref
        .read(chatProvider.notifier)
        .forwardMessageToMany(msg, _selected.toList());

    if (!mounted) return;
    Navigator.pop(context);

    final names = ref
        .read(chatProvider)
        .conversations
        .where((conv) => _selected.contains(conv.id))
        .map((conv) => conv.displayName)
        .join(', ');

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Forwarded to $names', style: TextStyle(color: c.text)),
      backgroundColor: c.bg3,
      duration: const Duration(seconds: 2),
    ));
  }

  Widget _filterTab(_ConvFilter value, String label, IconData icon) {
    final isActive = _filter == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filter = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? c.green : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isActive ? Colors.white : c.text3,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? Colors.white : c.text3,
                  fontSize: 13,
                  fontWeight:
                  isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final convs = ref.watch(chatProvider).conversations;
    final filtered = _filtered(convs);
    final count = _selected.length;

    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        // ── Handle
        const SizedBox(height: 12),
        Center(child: _sheetHandle(c)),
        const SizedBox(height: 16),

        // ── Title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Forward to',
              style: TextStyle(
                color: c.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ── Message preview banner
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            width: double.infinity,
            padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.bg3,
              borderRadius: BorderRadius.circular(12),
              border: Border(left: BorderSide(color: c.green, width: 3)),
            ),
            child: Row(
              children: [
                Icon(Icons.reply, color: c.green, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.text2, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ── Search field
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: c.bg3,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              style: TextStyle(color: c.text, fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Search chats…',
                hintStyle: TextStyle(color: c.text3),
                prefixIcon: Icon(Icons.search, color: c.text3, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? GestureDetector(
                  onTap: () => setState(() {
                    _query = '';
                    _searchCtrl.clear();
                  }),
                  child: Icon(Icons.close, color: c.text3, size: 18),
                )
                    : null,
                border: InputBorder.none,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // ── Filter tabs (All / Individual / Group)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: c.bg3,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _filterTab(_ConvFilter.all, 'All', Icons.chat_bubble_outline),
                const SizedBox(width: 4),
                _filterTab(
                    _ConvFilter.individual, 'Individual', Icons.person_outline),
                const SizedBox(width: 4),
                _filterTab(_ConvFilter.group, 'Groups', Icons.group_outlined),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        const Divider(height: 1),

        // ── Conversation list
        Expanded(
          child: filtered.isEmpty
              ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _query.isNotEmpty
                      ? Icons.search_off
                      : Icons.chat_bubble_outline,
                  color: c.text3,
                  size: 36,
                ),
                const SizedBox(height: 8),
                Text(
                  _query.isNotEmpty
                      ? 'No results for "$_query"'
                      : 'No chats found',
                  style: TextStyle(color: c.text3, fontSize: 14),
                ),
              ],
            ),
          )
              : ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: filtered.length,
            itemBuilder: (_, i) {
              final conv = filtered[i];
              final isSelected = _selected.contains(conv.id);

              return InkWell(
                onTap: () => setState(() {
                  isSelected
                      ? _selected.remove(conv.id)
                      : _selected.add(conv.id);
                }),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      // Avatar with group indicator
                      Stack(
                        children: [
                          WAAvatar(
                            name: conv.displayName,
                            imageUrl: conv.displayAvatar,
                            isOnline: conv.otherUser?.online ?? false,
                          ),
                          if (conv.isGroup)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: c.bg,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.group,
                                  size: 11,
                                  color: c.green,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Highlight matching search text
                            _query.isNotEmpty
                                ? _HighlightText(
                              text: conv.displayName,
                              query: _query,
                              baseStyle: TextStyle(
                                color: c.text,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                              highlightStyle: TextStyle(
                                color: c.green,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                                : Text(
                              conv.displayName,
                              style: TextStyle(
                                color: c.text,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              conv.lastMsg,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.text3,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // ── Animated checkbox
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? c.green
                              : Colors.transparent,
                          border: Border.all(
                            color:
                            isSelected ? c.green : c.text3,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(Icons.check,
                            color: Colors.white, size: 16)
                            : null,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // ── Forward button
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: count == 0
              ? const SizedBox.shrink()
              : Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              MediaQuery.of(context).padding.bottom + 16,
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _forward,
                icon: const Icon(Icons.send, color: Colors.white),
                label: Text(
                  'Forward to $count ${count == 1 ? 'chat' : 'chats'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.green,
                  padding:
                  const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Helper widget: highlights matching query text in a string
class _HighlightText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle baseStyle;
  final TextStyle highlightStyle;

  const _HighlightText({
    required this.text,
    required this.query,
    required this.baseStyle,
    required this.highlightStyle,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) return Text(text, style: baseStyle);

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        spans.add(TextSpan(text: text.substring(start), style: baseStyle));
        break;
      }
      if (index > start) {
        spans.add(
            TextSpan(text: text.substring(start, index), style: baseStyle));
      }
      spans.add(TextSpan(
          text: text.substring(index, index + query.length),
          style: highlightStyle));
      start = index + query.length;
    }

    return RichText(text: TextSpan(children: spans));
  }
}


Widget _sheetHandle(AppColors c) => Container(
  width: 40,
  height: 4,
  decoration: BoxDecoration(
    color: c.text3.withOpacity(0.3),
    borderRadius: BorderRadius.circular(2),
  ),
);