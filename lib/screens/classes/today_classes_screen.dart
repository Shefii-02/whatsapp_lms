// lib/screens/classes/today_classes_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/app_config.dart';
import '../../models/class_model.dart';
import '../../providers/class_provider.dart';
import '../../theme/app_theme.dart';

class TodayClassesScreen extends ConsumerStatefulWidget {
  const TodayClassesScreen({super.key});

  @override
  ConsumerState<TodayClassesScreen> createState() => _TodayClassesScreenState();
}

class _TodayClassesScreenState extends ConsumerState<TodayClassesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    Future.microtask(() => ref.read(classProvider.notifier).load());
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final state = ref.watch(classProvider);

    return Scaffold(
      backgroundColor: c.bg2,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 150,
            floating: false,
            pinned: true,
            backgroundColor: c.bg2,        // ← pinned bar colour
            surfaceTintColor: Colors.transparent, // ← kills M3 tint on scroll
            shadowColor: Colors.transparent,
            forceElevated: false,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: c.green),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.refresh_rounded, color: c.text2),
                onPressed: () => ref.read(classProvider.notifier).load(),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _AppBarBackground(c: c),
              collapseMode: CollapseMode.pin,  // ← prevents white flash while collapsing
            ),
            bottom: TabBar(
              controller: _tabs,
              indicatorColor: c.green,
              indicatorWeight: 3,
              labelColor: c.green,
              unselectedLabelColor: Colors.black,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.play_circle_outline, size: 16),
                      const SizedBox(width: 6),
                      const Text('Upcoming / Live'),
                      if (state.upcoming.isNotEmpty)
                        _Badge(count: state.upcoming.length, c: c),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle_outline, size: 16),
                      const SizedBox(width: 6),
                      const Text('Completed'),
                      if (state.completed.isNotEmpty)
                        _Badge(count: state.completed.length, c: c),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        body: ColoredBox(
          color: c.bg2,
          child: state.loading && state.classes.isEmpty
              ? Center(child: CircularProgressIndicator(color: c.green))
              : state.error != null && state.classes.isEmpty
              ? _ErrorView(
            error: state.error!,
            c: c,
            onRetry: () => ref.read(classProvider.notifier).load(),
          )
              : TabBarView(
            controller: _tabs,
            children: [
              _ClassList(
                classes: state.upcoming,
                emptyMsg: 'No upcoming classes today',
                emptyIcon: Icons.event_available_outlined,
                c: c,
              ),
              _ClassList(
                classes: state.completed,
                emptyMsg: 'No completed classes yet',
                emptyIcon: Icons.history_edu_outlined,
                c: c,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  App bar background
// ─────────────────────────────────────────────────────────────────────────────
class _AppBarBackground extends StatelessWidget {
  final AppColors c;
  const _AppBarBackground({required this.c});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xE6000000), // black 90%
            Color(0xFF4CAF50), // replace with c.green equivalent if needed
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 50),
                const Text(
                  "Today's Classes",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, d MMMM yyyy').format(now),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 50),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('hh:mm a').format(now),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Tab badge
// ─────────────────────────────────────────────────────────────────────────────
class _Badge extends StatelessWidget {
  final int count;
  final AppColors c;
  const _Badge({required this.count, required this.c});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.25),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Class list
// ─────────────────────────────────────────────────────────────────────────────
class _ClassList extends StatelessWidget {
  final List<ClassModel> classes;
  final String emptyMsg;
  final IconData emptyIcon;
  final AppColors c;

  const _ClassList({
    required this.classes,
    required this.emptyMsg,
    required this.emptyIcon,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    if (classes.isEmpty) {
      return _EmptyView(msg: emptyMsg, icon: emptyIcon, c: c);
    }
    return RefreshIndicator(
      color: c.green,
      onRefresh: () => ProviderScope.containerOf(context)
          .read(classProvider.notifier)
          .refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: classes.length,
        itemBuilder: (_, i) => _ClassCard(cls: classes[i], c: c),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Class card
// ─────────────────────────────────────────────────────────────────────────────
class _ClassCard extends StatelessWidget {
  final ClassModel cls;
  final AppColors c;

  const _ClassCard({required this.cls, required this.c});

  String _formatTime(DateTime t) => DateFormat('hh:mm a').format(t);

  String _duration() {
    final mins = cls.endTime.difference(cls.startTime).inMinutes;
    if (mins < 60) return '${mins}m';
    final h = mins ~/ 60;
    final m = mins % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final isLive = cls.isLive;
    final isCompleted = cls.isCompleted;

    final statusColor = isLive
        ? Colors.green
        : isCompleted
            ? c.text3
            : const Color(0xFF4A90D9);

    final statusLabel = isLive
        ? 'LIVE'
        : isCompleted
            ? 'COMPLETED'
            : 'UPCOMING';

    final statusBg = isLive
        ? Colors.green.withOpacity(0.12)
        : isCompleted
            ? c.bg3
            : const Color(0xFF4A90D9).withOpacity(0.12);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: c.bg2,
        borderRadius: BorderRadius.circular(16),
        border: isLive
            ? Border.all(
                color: Colors.green.withOpacity(0.5),
                width: 1.5,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _handleTap(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Status badge + duration ───────────────────────────
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isLive) ...[
                            _PulsingDot(color: Colors.green),
                            const SizedBox(width: 5),
                          ],
                          Text(
                            statusLabel,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: c.bg3,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.timer_outlined, size: 12, color: c.text3),
                          const SizedBox(width: 4),
                          Text(
                            _duration(),
                            style: TextStyle(color: c.text3, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Title ─────────────────────────────────────────────
                Text(
                  cls.title,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                // ── Description ───────────────────────────────────────
                if (cls.description != null && cls.description!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    cls.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.text2, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 14),

                // ── Time ──────────────────────────────────────────────
                Row(
                  children: [
                    Icon(Icons.schedule_outlined, size: 14, color: c.text3),
                    const SizedBox(width: 5),
                    Text(
                      '${_formatTime(cls.startTime)} – '
                      '${_formatTime(cls.endTime)}',
                      style: TextStyle(color: c.text2, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // ── Teacher ───────────────────────────────────────────
                if (cls.teacherName != null)
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: c.green.withOpacity(0.15),
                        child: Text(
                          cls.teacherName![0].toUpperCase(),
                          style: TextStyle(
                            color: c.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        cls.teacherName!,
                        style: TextStyle(
                          color: c.text2,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 14),

                // ── Action button ─────────────────────────────────────
                _ActionButton(cls: cls, c: c),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Tap logic ──────────────────────────────────────────────────────────────
  void _handleTap(BuildContext context) {
    if (cls.isLive) {
      _launchUrl(context, cls.classLink, 'Class link not available.');
    } else if (cls.isCompleted) {
      if (cls.recordLink != null && cls.recordLink!.isNotEmpty) {
        _launchUrl(context, cls.recordLink, 'Recording link not available.');
      } else {
        _showRecordingNotAvailable(context);
      }
    } else {
      _showNotStarted(context);
    }
  }

  Future<void> _launchUrl(
      BuildContext context, String? url, String fallback) async {
    if (url == null || url.isEmpty) {
      _showAlert(context, 'Unavailable', fallback);
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) _showAlert(context, 'Error', fallback);
    }
  }

  void _showNotStarted(BuildContext context) {
    final c = AppColors.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NotStartedSheet(cls: cls, c: c),
    );
  }

  void _showRecordingNotAvailable(BuildContext context) {
    final c = AppColors.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RecordingNotAvailableSheet(cls: cls, c: c),
    );
  }

  void _showAlert(BuildContext ctx, String title, String msg) {
    final c = AppColors.of(ctx);
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: c.bg2,
        title: Text(title, style: TextStyle(color: c.text)),
        content: Text(msg, style: TextStyle(color: c.text2)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('OK', style: TextStyle(color: c.green)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Action button
// ─────────────────────────────────────────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final ClassModel cls;
  final AppColors c;
  const _ActionButton({required this.cls, required this.c});

  @override
  Widget build(BuildContext context) {
    if (cls.isLive) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _ClassCard(cls: cls, c: c)._handleTap(context),
          icon: const Icon(Icons.video_call_outlined,
              color: Colors.white, size: 18),
          label: const Text(
            'Join Class',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
    }

    if (cls.isCompleted) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => _ClassCard(cls: cls, c: c)._handleTap(context),
          icon: Icon(Icons.play_circle_outline, color: c.text2, size: 18),
          label: Text(
            'Watch Recording',
            style: TextStyle(
              color: c.text2,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: c.bg3),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
    }

    // Upcoming
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF4A90D9).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF4A90D9).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.schedule, size: 16, color: Color(0xFF4A90D9)),
          const SizedBox(width: 8),
          Text(
            'Starts at ${DateFormat('hh:mm a').format(cls.startTime)}',
            style: const TextStyle(
              color: Color(0xFF4A90D9),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Not started sheet
// ─────────────────────────────────────────────────────────────────────────────
class _NotStartedSheet extends StatelessWidget {
  final ClassModel cls;
  final AppColors c;
  const _NotStartedSheet({required this.cls, required this.c});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diff = cls.startTime.difference(now);
    final hoursLeft = diff.inHours;
    final minsLeft = diff.inMinutes % 60;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _sheetHandle(c),
          const SizedBox(height: 24),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF4A90D9).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.schedule_outlined,
                color: Color(0xFF4A90D9), size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            'Class Not Started Yet',
            style: TextStyle(
              color: c.text,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            cls.title,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.text2, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.bg3,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _TimeChip(
                  label: 'Starts At',
                  value: DateFormat('hh:mm a').format(cls.startTime),
                  c: c,
                ),
                Container(width: 1, height: 40, color: c.bg2),
                _TimeChip(
                  label: 'Time Left',
                  value: hoursLeft > 0
                      ? '${hoursLeft}h ${minsLeft}m'
                      : '${minsLeft}m',
                  c: c,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: c.green,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Got it',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Recording not available sheet
// ─────────────────────────────────────────────────────────────────────────────
class _RecordingNotAvailableSheet extends StatelessWidget {
  final ClassModel cls;
  final AppColors c;
  const _RecordingNotAvailableSheet({required this.cls, required this.c});

  Future<void> _openWhatsApp(BuildContext context) async {
    final number = AppConfig.supportWhatsApp.replaceAll('+', '');
    final msg = Uri.encodeComponent(
      'Hello, the recording for "${cls.title}" class is not yet available. '
      'Please upload it. Thank you!',
    );
    final uri = Uri.parse('https://wa.me/$number?text=$msg');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _sheetHandle(c),
          const SizedBox(height: 24),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.videocam_off_outlined,
                color: Colors.orange, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            'Recording Not Available',
            style: TextStyle(
              color: c.text,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'The recording for "${cls.title}" hasn\'t been uploaded yet.',
            textAlign: TextAlign.center,
            style: TextStyle(color: c.text2, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            'Please contact the support team to request the recording.',
            textAlign: TextAlign.center,
            style: TextStyle(color: c.text3, fontSize: 13),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _openWhatsApp(context);
              },
              icon: Image.asset(
                'assets/images/whatsapp.png',
                width: 20,
                height: 20,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.chat_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              label: const Text(
                'Message Support Team',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close', style: TextStyle(color: c.text3)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Time chip
// ─────────────────────────────────────────────────────────────────────────────
class _TimeChip extends StatelessWidget {
  final String label, value;
  final AppColors c;
  const _TimeChip({
    required this.label,
    required this.value,
    required this.c,
  });

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label, style: TextStyle(color: c.text3, fontSize: 11)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: c.text,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Pulsing live dot
// ─────────────────────────────────────────────────────────────────────────────
class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _ctrl,
        child: Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
          ),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Empty view
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyView extends StatelessWidget {
  final String msg;
  final IconData icon;
  final AppColors c;
  const _EmptyView({
    required this.msg,
    required this.icon,
    required this.c,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: c.text3.withOpacity(0.4)),
            const SizedBox(height: 14),
            Text(msg, style: TextStyle(color: c.text3, fontSize: 15)),
          ],
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Error view
// ─────────────────────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String error;
  final AppColors c;
  final VoidCallback onRetry;
  const _ErrorView({
    required this.error,
    required this.c,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_outlined,
                  size: 48, color: c.text3.withOpacity(0.5)),
              const SizedBox(height: 16),
              Text(
                'Could not load classes',
                style: TextStyle(
                  color: c.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.text3, fontSize: 13),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, color: Colors.white),
                label:
                    const Text('Retry', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

Widget _sheetHandle(AppColors c) => Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: c.text3.withOpacity(0.3),
        borderRadius: BorderRadius.circular(2),
      ),
    );
