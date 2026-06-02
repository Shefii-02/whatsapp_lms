import 'package:flutter/material.dart';
import '../theme/app_theme_2.dart';
import '../widgets/widgets.dart';

class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const calls = [
      _CallData('Jenny ❤️', '🙎‍♀️', 'Outgoing', '18:14', false, false),
      _CallData('Doc Brown ⚡', '👨‍🔬', 'Missed', 'Yesterday', true, false),
      _CallData('Daddy', '👨', 'Video', 'Monday', false, true),
      _CallData('Biff Tannen', '🧔', 'Incoming', 'Sunday', false, false),
      _CallData('Mom 💕', '🧑‍🦱', 'Outgoing', 'Last week', false, false),
    ];

    return Scaffold(
      backgroundColor: AppColors.of(context).bg,
      body: Column(
        children: [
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
                        'Calls',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).text,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.search,
                        color: AppColors.of(context).text2,
                      ),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.add_call,
                        color: AppColors.of(context).text2,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
          const WASearchBar(hint: 'Search calls'),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const SectionLabel('RECENT'),
                ...calls.asMap().entries.map(
                  (e) => Column(
                    children: [
                      _CallTile(call: e.value),
                      if (e.key < calls.length - 1)
                        Divider(
                          height: 0.5,
                          color: AppColors.of(context).divider,
                          indent: 80,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.of(context).green,
        child: Icon(Icons.add_call, color: Colors.white),
      ),
    );
  }
}

class _CallData {
  final String name;
  final String avatar;
  final String type;
  final String time;
  final bool isMissed;
  final bool isVideo;
  const _CallData(
    this.name,
    this.avatar,
    this.type,
    this.time,
    this.isMissed,
    this.isVideo,
  );
}

class _CallTile extends StatelessWidget {
  final _CallData call;
  const _CallTile({required this.call});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            WAAvatar(emoji: call.avatar),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    call.name,
                    style: TextStyle(
                      fontSize: 17,
                      color: call.isMissed
                          ? AppColors.of(context).red
                          : AppColors.of(context).text,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(
                        call.type == 'Outgoing'
                            ? Icons.call_made
                            : call.type == 'Missed'
                            ? Icons.call_missed
                            : call.type == 'Incoming'
                            ? Icons.call_received
                            : Icons.videocam_outlined,
                        size: 14,
                        color: call.isMissed
                            ? AppColors.of(context).red
                            : AppColors.of(context).text3,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${call.type} · ${call.time}',
                        style: TextStyle(
                          fontSize: 13,
                          color: call.isMissed
                              ? AppColors.of(context).red
                              : AppColors.of(context).text3,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                call.isVideo ? Icons.videocam_outlined : Icons.call_outlined,
                color: AppColors.of(context).green,
                size: 22,
              ),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
