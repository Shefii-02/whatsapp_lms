import 'package:flutter/material.dart';
import '../theme/app_theme_2.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class UpdatesScreen extends StatelessWidget {
  const UpdatesScreen({super.key});

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 2) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
    if (diff.inHours < 24)
      return '${diff.inHours} hour${diff.inHours > 1 ? "s" : ""} ago';
    return 'Yesterday';
  }

  @override
  Widget build(BuildContext context) {
    final statuses = SampleData.statuses;
    final mine = statuses.firstWhere((s) => s.isMine);
    final others = statuses.where((s) => !s.isMine).toList();

    return Scaffold(
      backgroundColor: AppColors.of(context).bg2,
      body: Column(
        children: [
          // ── App Bar
          Container(
            color: AppColors.of(context).bg2,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Updates',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).text,
                        ),
                      ),
                    ),
                    // IconButton(
                    //   icon: Icon(
                    //     Icons.photo_camera_outlined,
                    //     color: AppColors.of(context).text2,
                    //   ),
                    //   onPressed: () => _addStatusSheet(context),
                    // ),
                    // IconButton(
                    //   icon: Icon(
                    //     Icons.edit_outlined,
                    //     color: AppColors.of(context).text2,
                    //   ),
                    //   onPressed: () => _addStatusSheet(context),
                    // ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // ── My Status
                // const SectionLabel('MY STATUS'),
                // _MyStatusTile(
                //   status: mine,
                //   onTap: () => _addStatusSheet(context),
                // ),
                // const SizedBox(height: 8),

                // ── Recent Updates
                // const SectionLabel('RECENT UPDATES'),
                // ...others.map(
                //   (s) => Column(
                //     children: [
                //       _StatusTile(status: s, relTime: _relativeTime(s.time)),
                //       Divider(
                //         height: 0.5,
                //         color: AppColors.of(context).divider,
                //         indent: 80,
                //       ),
                //     ],
                //   ),
                // ),
                // const SizedBox(height: 8),

                // ── What's New section
                const SectionLabel('🆕  WHAT\'S NEW IN WHATSAPP'),
                const SizedBox(height: 8),

                const AnnounceCard(
                  emoji: '🤖',
                  tag: 'NEW FEATURE',
                  title: 'Meta AI is now in WhatsApp',
                  desc:
                      'Ask Meta AI anything right inside your chats. '
                      'Get help planning trips, writing messages, and more '
                      '— all without leaving the app.',
                  date: 'May 2025',
                  gradientStart: Color(0xFF003D30),
                  gradientEnd: Color(0xFF005C4B),
                ),

                const AnnounceCard(
                  emoji: '📌',
                  tag: 'IMPROVEMENT',
                  title: 'Pin up to 3 messages per chat',
                  desc:
                      'You can now pin important messages in any chat. '
                      'Everyone in the chat can see what\'s been pinned '
                      '— great for group decisions.',
                  date: 'April 2025',
                  gradientStart: Color(0xFF0A2A4A),
                  gradientEnd: Color(0xFF1A4A7A),
                ),

                const AnnounceCard(
                  emoji: '🎨',
                  tag: 'FEATURE',
                  title: 'Custom chat backgrounds',
                  desc:
                      'Personalize each chat with a unique background. '
                      'Choose from our gallery or use your own photos.',
                  date: 'March 2025',
                  gradientStart: Color(0xFF2D1A4A),
                  gradientEnd: Color(0xFF4A2A7A),
                ),

                const AnnounceCard(
                  emoji: '🔒',
                  tag: 'PRIVACY',
                  title: 'Advanced Privacy Mode',
                  desc:
                      'Hide your online status from specific contacts. '
                      'Control who can see when you were last online.',
                  date: 'February 2025',
                  gradientStart: Color(0xFF1A2A1A),
                  gradientEnd: Color(0xFF2A4A2A),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () => _addStatusSheet(context),
      //   backgroundColor: AppColors.of(context).green,
      //   child: Icon(Icons.camera_alt_outlined, color: Colors.white),
      // ),
    );
  }

  void _addStatusSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.of(context).bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.of(context).bg4,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              'Add to Status',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.of(context).text,
              ),
            ),
          ),
          _sheetItem(context,Icons.photo_camera_outlined, 'Take Photo', 'Use camera'),
          _sheetItem(context,Icons.videocam_outlined, 'Record Video', 'Short clip'),
          _sheetItem(context,
            Icons.photo_library_outlined,
            'Choose from Gallery',
            'Pick existing photo or video',
          ),
          _sheetItem(context,
            Icons.text_fields_outlined,
            'Text Status',
            'Share a thought',
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sheetItem(BuildContext context,IconData icon, String title, String sub) {
    return ListTile(
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.of(context).bg3,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.of(context).text2, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(color: AppColors.of(context).text, fontSize: 16),
      ),
      subtitle: Text(
        sub,
        style: TextStyle(color: AppColors.of(context).text3, fontSize: 13),
      ),
      onTap: () {},
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  My Status Tile
// ──────────────────────────────────────────────────────────────────────────────
class _MyStatusTile extends StatelessWidget {
  final StatusUpdate status;
  final VoidCallback onTap;
  const _MyStatusTile({required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.of(context).bg4,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text('🦸‍♂️', style: TextStyle(fontSize: 26)),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: AppColors.of(context).green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.of(context).bg,
                        width: 2,
                      ),
                    ),
                    child: Icon(Icons.add, color: Colors.white, size: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Status',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.of(context).text,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Tap to add status update',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.of(context).text3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.photo_camera_outlined,
              color: AppColors.of(context).text2,
              size: 22,
            ),
            const SizedBox(width: 16),
            Icon(
              Icons.edit_outlined,
              color: AppColors.of(context).text2,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Status Tile (others)
// ──────────────────────────────────────────────────────────────────────────────
class _StatusTile extends StatelessWidget {
  final StatusUpdate status;
  final String relTime;
  const _StatusTile({required this.status, required this.relTime});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _viewStatus(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            StatusRing(
              emoji: status.avatar,
              progress: status.progress,
              size: 56,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.of(context).text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$relTime · ${status.count} update${status.count > 1 ? "s" : ""}',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.of(context).text3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _viewStatus(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => _StatusViewDialog(status: status),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Status View Dialog (full screen viewer)
// ──────────────────────────────────────────────────────────────────────────────
class _StatusViewDialog extends StatelessWidget {
  final StatusUpdate status;
  const _StatusViewDialog({required this.status});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        children: [
          Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            color: Colors.black,
            child: Column(
              children: [
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        // Progress bars
                        ...List.generate(
                          status.count,
                          (i) => Expanded(
                            child: Container(
                              height: 2,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: i == 0 ? Colors.white : Colors.white38,
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      WAAvatar(emoji: status.avatar, size: 36),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              status.name,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '2 minutes ago',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.more_vert, color: Colors.white),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(status.avatar, style: TextStyle(fontSize: 100)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white38),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Row(
                            children: [
                              Text(
                                'Reply…',
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.emoji_emotions_outlined,
                        color: Colors.white70,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.forward, color: Colors.white70, size: 28),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
