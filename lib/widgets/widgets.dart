import 'package:flutter/material.dart';
import '../theme/app_theme_2.dart';
import '../models/models.dart';

// ──────────────────────────────────────────────────────────────────────────────
//  WA Avatar  –  emoji circle with optional online ring
// ──────────────────────────────────────────────────────────────────────────────
class WAAvatar extends StatelessWidget {
  final String emoji;
  final double size;
  final bool isOnline;
  final bool showRing;
  final Color ringColor;

  const WAAvatar({
    super.key,
    required this.emoji,
    this.size = 52,
    this.isOnline = false,
    this.showRing = false,
    this.ringColor = AppColors.green,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.of(context).bg4,
            shape: BoxShape.circle,
            border: showRing ? Border.all(color: ringColor, width: 2.5) : null,
          ),
          alignment: Alignment.center,
          child: Text(emoji, style: TextStyle(fontSize: size * 0.42)),
        ),
        if (isOnline)
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              width: size * 0.22,
              height: size * 0.22,
              decoration: BoxDecoration(
                color: AppColors.of(context).green,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.of(context).bg, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Status Ring  –  arc progress ring for status updates
// ──────────────────────────────────────────────────────────────────────────────
class StatusRing extends StatelessWidget {
  final String emoji;
  final double progress; // 0..1
  final double size;
  final bool isMine;

  const StatusRing({
    super.key,
    required this.emoji,
    this.progress = 1.0,
    this.size = 56,
    this.isMine = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(progress: progress, isMine: isMine),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.of(context).bg4,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(emoji, style: TextStyle(fontSize: size * 0.38)),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final bool isMine;
  _RingPainter({required this.progress, required this.isMine});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    final bg = Paint()
      ..color = const Color(0xFF3B4A54)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawOval(rect, bg);
    if (progress > 0) {
      final fg = Paint()
        ..color = isMine ? const Color(0xFF8696A0) : AppColors.green
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, -1.5708, 6.2832 * progress, false, fg);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.isMine != isMine;
}

// ──────────────────────────────────────────────────────────────────────────────
//  Tick Widget  –  ✓ / ✓✓ / ✓✓ (blue)
// ──────────────────────────────────────────────────────────────────────────────
class MessageTicks extends StatelessWidget {
  final MessageStatus status;
  const MessageTicks({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MessageStatus.sent:
        return Icon(Icons.check, size: 14, color: AppColors.of(context).text3);
      case MessageStatus.delivered:
        return Icon(
          Icons.done_all,
          size: 14,
          color: AppColors.of(context).text3,
        );
      case MessageStatus.read:
        return Icon(Icons.done_all, size: 14, color: Color(0xFF53BDEB));
    }
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Unread Badge
// ──────────────────────────────────────────────────────────────────────────────
class UnreadBadge extends StatelessWidget {
  final int count;
  final bool muted;
  const UnreadBadge({super.key, required this.count, this.muted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: muted
            ? AppColors.of(context).text3
            : AppColors.of(context).green,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Search Bar
// ──────────────────────────────────────────────────────────────────────────────

class WASearchBar extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;

  const WASearchBar({super.key, this.hint = 'Search', this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.of(context).bg,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
           Icon(Icons.search, size: 18, color: AppColors.of(context).text3),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(

              onChanged: onChanged,
              style:  TextStyle(color: AppColors.of(context).bg, fontSize: 15),
              decoration: InputDecoration(
                fillColor: AppColors.of(context).bg,
                hintText: hint,
                hintStyle:  TextStyle(color: AppColors.of(context).text3, fontSize: 15),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// ──────────────────────────────────────────────────────────────────────────────
//  Filter Chip Row
// ──────────────────────────────────────────────────────────────────────────────
class FilterChipRow extends StatefulWidget {
  final List<String> labels;
  const FilterChipRow({super.key, required this.labels});

  @override
  State<FilterChipRow> createState() => _FilterChipRowState();
}

class _FilterChipRowState extends State<FilterChipRow> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...List.generate(widget.labels.length, (i) {
            final active = i == _selected;
            return GestureDetector(
              onTap: () => setState(() => _selected = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.of(context).greenDark
                      : AppColors.of(context).bg3,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.labels[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active
                        ? Colors.white
                        : AppColors.of(context).text,
                  ),
                ),
              ),
            );
          }),
          // GestureDetector(
          //   child: Container(
          //     width: 32,
          //     height: 32,
          //     decoration: BoxDecoration(
          //       color: AppColors.of(context).bg3,
          //       shape: BoxShape.circle,
          //     ),
          //     child: Icon(
          //       Icons.add,
          //       size: 18,
          //       color: AppColors.of(context).text2,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Section Label
// ──────────────────────────────────────────────────────────────────────────────
class SectionLabel extends StatelessWidget {
  final String label;
  const SectionLabel(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.of(context).bg2,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.of(context).green,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Settings Row
// ──────────────────────────────────────────────────────────────────────────────
class SettingsRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  const SettingsRow({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.of(context).bg3,
      highlightColor: AppColors.of(context).bg3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      color: titleColor ?? AppColors.of(context).text,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.of(context).text3,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else
              Icon(
                Icons.chevron_right,
                color: AppColors.of(context).text3,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Settings Icon Circle
// ──────────────────────────────────────────────────────────────────────────────
class SettingsIcon extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color? iconColor;
  const SettingsIcon(
    this.icon, {
    super.key,
    this.bg = const Color(0xFF2A3942),
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(color: Colors.white54, shape: BoxShape.circle),
    child: Icon(
      icon,
      size: 20,
      color: iconColor ?? AppColors.of(context).text2,
    ),
  );
}

// ──────────────────────────────────────────────────────────────────────────────
//  WA Toggle (custom switch)
// ──────────────────────────────────────────────────────────────────────────────
class WAToggle extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const WAToggle({super.key, this.value = false, this.onChanged});

  @override
  State<WAToggle> createState() => _WAToggleState();
}

class _WAToggleState extends State<WAToggle>
    with SingleTickerProviderStateMixin {
  late bool _val;
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _val = widget.value;
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: _val ? 1 : 0,
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _val = !_val);
    _val ? _ctrl.forward() : _ctrl.reverse();
    widget.onChanged?.call(_val);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) {
          final color = Color.lerp(
            AppColors.of(context).bg4,
            AppColors.of(context).green,
            _anim.value,
          )!;
          return Container(
            width: 48,
            height: 28,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Align(
                alignment: Alignment.lerp(
                  Alignment.centerLeft,
                  Alignment.centerRight,
                  _anim.value,
                )!,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  WA Bottom Nav Bar
// ──────────────────────────────────────────────────────────────────────────────
class WABottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const WABottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    {'icon': Icons.chat, 'label': 'Chats'},
    {'icon': Icons.update, 'label': 'Updates'},
    // {'icon': Icons.call_outlined,'label': 'Calls'},
    {'icon': Icons.money, 'label': 'Payments'},
    // {'icon': Icons.video_collection_outlined,'label': 'My Course'},
    {'icon': Icons.settings_outlined, 'label': 'Settings'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.of(context).bg2,
        border: Border(
          top: BorderSide(color: AppColors.of(context).divider, width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: List.generate(_items.length, (i) {
              final active = i == currentIndex;
              final item = _items[i];
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item['icon'] as IconData,
                            size: 22,
                            color: active
                                ? AppColors.of(context).green
                                : AppColors.of(context).text3,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item['label'] as String,
                            style: TextStyle(
                              fontSize: 10,
                              color: active
                                  ? AppColors.of(context).green
                                  : AppColors.of(context).text3,
                              fontWeight: active
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                      // badge on Chats tab
                      // if (i == 3)
                      // Positioned(
                      //   top: 6,
                      //   right: 18,
                      //   child: Container(
                      //     padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      //     decoration: BoxDecoration(
                      //       color: AppColors.of(context).green,
                      //       borderRadius: BorderRadius.circular(8),
                      //     ),
                      //     child: Text('7',
                      //       style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Announce Card  (Updates screen)
// ──────────────────────────────────────────────────────────────────────────────
class AnnounceCard extends StatelessWidget {
  final String emoji;
  final String tag;
  final String title;
  final String desc;
  final String date;
  final Color gradientStart;
  final Color gradientEnd;

  const AnnounceCard({
    super.key,
    required this.emoji,
    required this.tag,
    required this.title,
    required this.desc,
    required this.date,
    required this.gradientStart,
    required this.gradientEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.of(context).bg2,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 110,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [gradientStart, gradientEnd],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: TextStyle(fontSize: 48)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tag,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.of(context).green,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.of(context).text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.of(context).text2,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.of(context).text3,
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
