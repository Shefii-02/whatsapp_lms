import 'package:flutter/material.dart';
import '../theme/app_theme_2.dart';
import '../widgets/widgets.dart';

class ContactProfileScreen extends StatefulWidget {
  const ContactProfileScreen({super.key});
  @override
  State<ContactProfileScreen> createState() => _ContactProfileScreenState();
}

class _ContactProfileScreenState extends State<ContactProfileScreen> {
  bool _muted = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).bg,
      body: CustomScrollView(
        slivers: [
          // ── Collapsible App Bar with avatar
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.of(context).bg2,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AppColors.of(context).text),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.of(context).bg4,
                      AppColors.of(context).bg,
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 60),
                    WAAvatar(
                      emoji: '🙎‍♀️',
                      size: 90,
                      isOnline: true,
                      showRing: true,
                      ringColor: AppColors.of(context).green,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Jenny ❤️',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.of(context).text,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '+1 323 555 0199',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.of(context).text3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              children: [
                // ── Action buttons row
                Container(
                  color: AppColors.of(context).bg2,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _actionBtn(Icons.call_outlined, 'Audio', () {}),
                      _actionBtn(Icons.videocam_outlined, 'Video', () {}),
                      _actionBtn(Icons.search, 'Search', () {}),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // ── About
                Container(
                  color: AppColors.of(context).bg2,
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'About',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.of(context).green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Living my best life 💫',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.of(context).text,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 0.5,
                  color: AppColors.of(context).divider,
                  indent: 16,
                ),
                Container(
                  color: AppColors.of(context).bg2,
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phone',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.of(context).green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '+1 323 555 0199',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.of(context).text,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Mobile · WhatsApp',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.of(context).text3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // ── Media strip
                Container(
                  color: AppColors.of(context).bg2,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Row(
                          children: [
                            Text(
                              'Media, links and docs',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.of(context).text,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '24 >',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.of(context).green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 110,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          children: ['🏙️', '⚡', '🚗', '🎸', '🌟']
                              .map(
                                (e) => Container(
                                  width: 100,
                                  height: 100,
                                  margin: const EdgeInsets.only(right: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.of(context).bg3,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    e,
                                    style: TextStyle(fontSize: 36),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // ── Settings rows
                Container(
                  color: AppColors.of(context).bg2,
                  child: Column(
                    children: [
                      SettingsRow(
                        leading: SettingsIcon(
                          Icons.notifications_outlined,
                          bg: AppColors.of(context).green.withOpacity(0.15),
                        ),
                        title: 'Mute Notifications',
                        trailing: WAToggle(
                          value: _muted,
                          onChanged: (v) => setState(() => _muted = v),
                        ),
                      ),
                      Divider(
                        height: 0.5,
                        color: AppColors.of(context).divider,
                        indent: 70,
                      ),
                      SettingsRow(
                        leading: SettingsIcon(
                          Icons.push_pin_outlined,
                          bg: AppColors.of(context).green.withOpacity(0.15),
                        ),
                        title: 'Pinned Messages',
                        subtitle: '1 message',
                        onTap: () {},
                      ),
                      Divider(
                        height: 0.5,
                        color: AppColors.of(context).divider,
                        indent: 70,
                      ),
                      SettingsRow(
                        leading: SettingsIcon(
                          Icons.star_outline,
                          bg: AppColors.of(context).green.withOpacity(0.15),
                        ),
                        title: 'Starred Messages',
                        onTap: () {},
                      ),
                      Divider(
                        height: 0.5,
                        color: AppColors.of(context).divider,
                        indent: 70,
                      ),
                      SettingsRow(
                        leading: SettingsIcon(
                          Icons.ios_share_outlined,
                          bg: AppColors.of(context).green.withOpacity(0.15),
                        ),
                        title: 'Export Chat',
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // ── Danger zone
                Container(
                  color: AppColors.of(context).bg2,
                  child: Column(
                    children: [
                      SettingsRow(
                        leading: SettingsIcon(
                          Icons.block,
                          bg: AppColors.of(context).red.withOpacity(0.15),
                          iconColor: AppColors.of(context).red,
                        ),
                        title: 'Block Jenny',
                        titleColor: AppColors.of(context).red,
                        trailing: const SizedBox.shrink(),
                        onTap: () => _confirmDialog(
                          context,
                          'Block Jenny',
                          'Blocked contacts can no longer call you or send you messages.',
                        ),
                      ),
                      Divider(
                        height: 0.5,
                        color: AppColors.of(context).divider,
                        indent: 70,
                      ),
                      SettingsRow(
                        leading: SettingsIcon(
                          Icons.flag_outlined,
                          bg: AppColors.of(context).red.withOpacity(0.15),
                          iconColor: AppColors.of(context).red,
                        ),
                        title: 'Report',
                        titleColor: AppColors.of(context).red,
                        trailing: const SizedBox.shrink(),
                        onTap: () => _confirmDialog(
                          context,
                          'Report Jenny',
                          'The last 5 messages from this contact will be forwarded to WhatsApp.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.of(context).bg3,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.of(context).green, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.of(context).green),
          ),
        ],
      ),
    );
  }

  void _confirmDialog(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.of(context).bg2,
        title: Text(title, style: TextStyle(color: AppColors.of(context).text)),
        content: Text(
          body,
          style: TextStyle(color: AppColors.of(context).text2),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.of(context).text2),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              title.split(' ').first,
              style: TextStyle(color: AppColors.of(context).red),
            ),
          ),
        ],
      ),
    );
  }
}
