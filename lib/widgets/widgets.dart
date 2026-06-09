// lib/widgets/widgets.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  WAAvatar  –  initials circle with optional online ring
// ─────────────────────────────────────────────────────────────────────────────
class WAAvatar extends StatelessWidget {
  final String  name;
  final String? imageUrl;
  final double  size;
  final bool    isOnline;
  final bool    showRing;
  final Color   ringColor;

  const WAAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size     = 52,
    this.isOnline = false,
    this.showRing = false,
    this.ringColor = AppColors.green_s,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Stack(
      children: [
        Container(
          width:  size,
          height: size,
          decoration: BoxDecoration(
            color:  c.bg4,
            shape:  BoxShape.circle,
            border: showRing
                ? Border.all(color: ringColor, width: 2.5)
                : null,
          ),
          child: ClipOval(
            child: imageUrl != null && imageUrl!.isNotEmpty
                ? Image.network(
                    imageUrl!,
                    fit:          BoxFit.cover,
                    errorBuilder: (_, __, ___) => _fallback(c),
                  )
                : _fallback(c),
          ),
        ),
        if (isOnline)
          Positioned(
            right: 2, bottom: 2,
            child: Container(
              width: size * 0.22, height: size * 0.22,
              decoration: BoxDecoration(
                color:  c.green,
                shape:  BoxShape.circle,
                border: Border.all(color: c.bg, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _fallback(AppColors c) => Center(
    child: Text(
      initials,
      style: TextStyle(
        color:      c.text,
        fontWeight: FontWeight.w700,
        fontSize:   size * 0.32,
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  StatusRing  –  arc progress ring for status/stories
// ─────────────────────────────────────────────────────────────────────────────
class StatusRing extends StatelessWidget {
  final String emoji;
  final double progress; // 0..1
  final double size;
  final bool   isMine;

  const StatusRing({
    super.key,
    required this.emoji,
    this.progress = 1.0,
    this.size     = 56,
    this.isMine   = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox(
      width: size, height: size,
      child: CustomPaint(
        painter: _RingPainter(progress: progress, isMine: isMine, green: c.green),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Container(
            decoration: BoxDecoration(color: c.bg4, shape: BoxShape.circle),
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
  final bool   isMine;
  final Color  green;
  _RingPainter({required this.progress, required this.isMine, required this.green});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    canvas.drawOval(rect,
      Paint()
        ..color       = const Color(0xFF3B4A54)
        ..strokeWidth = 2.5
        ..style       = PaintingStyle.stroke,
    );
    if (progress > 0) {
      canvas.drawArc(rect, -1.5708, 6.2832 * progress, false,
        Paint()
          ..color       = isMine ? const Color(0xFF8696A0) : green
          ..strokeWidth = 2.5
          ..style       = PaintingStyle.stroke
          ..strokeCap   = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.isMine != isMine;
}

// ─────────────────────────────────────────────────────────────────────────────
//  MessageTicks  —  FIX: all cases handled, no UnimplementedError
// ─────────────────────────────────────────────────────────────────────────────
class MessageTicks extends StatelessWidget {
  final MessageStatus status;
  const MessageTicks({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    switch (status) {
      case MessageStatus.sending:
        return SizedBox(
          width: 14, height: 14,
          child: CircularProgressIndicator(strokeWidth: 1.5, color: c.text3),
        );
      case MessageStatus.failed:
        return Icon(Icons.error_outline, size: 14, color: c.red);
      case MessageStatus.sent:
        return Icon(Icons.check, size: 14, color: c.text3);
      case MessageStatus.delivered:
        return Icon(Icons.done_all, size: 14, color: c.text3);
      case MessageStatus.read:
        return Icon(Icons.done_all, size: 14, color: c.blue);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  UnreadBadge
// ─────────────────────────────────────────────────────────────────────────────
class UnreadBadge extends StatelessWidget {
  final int  count;
  final bool muted;
  const UnreadBadge({super.key, required this.count, this.muted = false});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color:        muted ? c.text3 : c.green,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
            color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  WASearchBar  —  FIX: text color was AppColors.bg (invisible)
// ─────────────────────────────────────────────────────────────────────────────
class WASearchBar extends StatelessWidget {
  final String              hint;
  final ValueChanged<String>? onChanged;

  const WASearchBar({super.key, this.hint = 'Search', this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      height:  50,
      margin:  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color:        c.bg3,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 18, color: c.text3),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              // FIX: was AppColors.bg (same as background = invisible)
              style: TextStyle(color: c.text, fontSize: 15),
              decoration: InputDecoration(
                hintText:  hint,
                hintStyle: TextStyle(color: c.text3, fontSize: 15),
                border:    InputBorder.none,
                isDense:   true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  FilterChipRow
// ─────────────────────────────────────────────────────────────────────────────
class FilterChipRow extends StatelessWidget {
  final List<String>       labels;
  final String             active;
  final ValueChanged<String> onTap;

  const FilterChipRow({
    super.key,
    required this.labels,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: labels.map((label) {
          final isActive = label == active;
          return GestureDetector(
            onTap: () => onTap(label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin:   const EdgeInsets.only(right: 8),
              padding:  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color:        isActive ? c.green : c.bg3,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize:   13,
                  fontWeight: FontWeight.w600,
                  color:      isActive ? Colors.white : c.text,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SectionLabel
// ─────────────────────────────────────────────────────────────────────────────
class SectionLabel extends StatelessWidget {
  final String label;
  const SectionLabel(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      color: c.bg2,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize:    13,
          fontWeight:  FontWeight.w600,
          color:       c.green,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SettingsRow
// ─────────────────────────────────────────────────────────────────────────────
class SettingsRow extends StatelessWidget {
  final Widget     leading;
  final String     title;
  final String?    subtitle;
  final Widget?    trailing;
  final VoidCallback? onTap;
  final Color?     titleColor;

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
    final c = AppColors.of(context);
    return InkWell(
      onTap:           onTap,
      splashColor:     c.bg3,
      highlightColor:  c.bg3,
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
                  Text(title,
                      style: TextStyle(
                          fontSize: 16,
                          color:    titleColor ?? c.text)),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(subtitle!,
                          style: TextStyle(fontSize: 13, color: c.text3)),
                    ),
                ],
              ),
            ),
            trailing ??
                Icon(Icons.chevron_right, color: c.text3, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SettingsIcon
// ─────────────────────────────────────────────────────────────────────────────
class SettingsIcon extends StatelessWidget {
  final IconData icon;
  final Color    bg;
  final Color?   iconColor;

  const SettingsIcon(this.icon,
      {super.key, this.bg = const Color(0xFF2A3942), this.iconColor, Color? color});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      width: 38, height: 38,
      decoration:
          const BoxDecoration(color: Colors.white54, shape: BoxShape.circle),
      child: Icon(icon, size: 20, color: iconColor ?? c.text2),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  WAToggle  –  custom animated switch
// ─────────────────────────────────────────────────────────────────────────────
class WAToggle extends StatefulWidget {
  final bool              value;
  final ValueChanged<bool>? onChanged;
  const WAToggle({super.key, this.value = false, this.onChanged});

  @override
  State<WAToggle> createState() => _WAToggleState();
}

class _WAToggleState extends State<WAToggle>
    with SingleTickerProviderStateMixin {
  late bool               _val;
  late AnimationController _ctrl;
  late Animation<double>  _anim;

  @override
  void initState() {
    super.initState();
    _val  = widget.value;
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 200),
        value: _val ? 1 : 0);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _toggle() {
    setState(() => _val = !_val);
    _val ? _ctrl.forward() : _ctrl.reverse();
    widget.onChanged?.call(_val);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) {
          final color = Color.lerp(c.bg4, c.green, _anim.value)!;
          return Container(
            width: 48, height: 28,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Align(
                alignment: Alignment.lerp(
                    Alignment.centerLeft, Alignment.centerRight, _anim.value)!,
                child: Container(
                  width: 22, height: 22,
                  decoration: const BoxDecoration(
                    color:  Colors.white,
                    shape:  BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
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

// ─────────────────────────────────────────────────────────────────────────────
//  WABottomNav
// ─────────────────────────────────────────────────────────────────────────────
class WABottomNav extends StatelessWidget {
  final int              currentIndex;
  final ValueChanged<int> onTap;

  const WABottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap
  });

  static const _items = [
    {'icon': Icons.chat,             'label': 'Chats'},
    {'icon': Icons.update,           'label': 'Updates'},
    {'icon': Icons.money,            'label': 'Payments'},
    {'icon': Icons.settings_outlined,'label': 'Settings'},
  ];

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color:  c.bg2,
        border: Border(top: BorderSide(color: c.divider, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: List.generate(_items.length, (i) {
              final active = i == currentIndex;
              final item   = _items[i];
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item['icon'] as IconData,
                          size:  22,
                          color: active ? c.green : c.text3),
                      const SizedBox(height: 3),
                      Text(item['label'] as String,
                          style: TextStyle(
                            fontSize:   10,
                            color:      active ? c.green : c.text3,
                            fontWeight: active
                                ? FontWeight.w600
                                : FontWeight.normal,
                          )),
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

// ─────────────────────────────────────────────────────────────────────────────
//  AnnounceCard  (Updates screen)
// ─────────────────────────────────────────────────────────────────────────────
class AnnounceCard extends StatelessWidget {
  final String emoji;
  final String tag;
  final String title;
  final String desc;
  final String date;
  final Color  gradientStart;
  final Color  gradientEnd;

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
    final c = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
          color: c.bg2, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 110,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin:  Alignment.topLeft,
                end:    Alignment.bottomRight,
                colors: [gradientStart, gradientEnd],
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 48)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tag,
                    style: TextStyle(
                        fontSize:    11,
                        fontWeight:  FontWeight.w700,
                        color:       c.green,
                        letterSpacing: 0.8)),
                const SizedBox(height: 4),
                Text(title,
                    style: TextStyle(
                        fontSize:   17,
                        fontWeight: FontWeight.w700,
                        color:      c.text)),
                const SizedBox(height: 6),
                Text(desc,
                    style: TextStyle(
                        fontSize: 14, color: c.text2, height: 1.5)),
                const SizedBox(height: 8),
                Text(date,
                    style: TextStyle(fontSize: 12, color: c.text3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
