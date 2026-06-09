// lib/screens/announcement_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/announcement.dart';
import '../providers/announcement_provider.dart';

// ── Config — change to your support contact
const String _kSupportPhone = '+919876543210';
const String _kSupportName  = 'Support Team';

class AnnouncementDetailScreen extends ConsumerStatefulWidget {
  final int announcementId;

  const AnnouncementDetailScreen({
    super.key,
    required this.announcementId,
  });

  @override
  ConsumerState<AnnouncementDetailScreen> createState() =>
      _AnnouncementDetailScreenState();
}

class _AnnouncementDetailScreenState
    extends ConsumerState<AnnouncementDetailScreen>
    with SingleTickerProviderStateMixin {
  Announcement? _item;
  bool _loading = true;
  late AnimationController _anim;
  late Animation<double> _fadeSlide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _fadeSlide = CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic);
    _load();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final item = await ref
        .read(announcementProvider.notifier)
        .fetchSingle(widget.announcementId);
    if (mounted) {
      setState(() {
        _item = item;
        _loading = false;
      });
      _anim.forward();
    }
  }

  // ── Actions
  Future<void> _call() async {
    await ref
        .read(announcementProvider.notifier)
        .markClicked(widget.announcementId);
    final uri = Uri(scheme: 'tel', path: _kSupportPhone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _whatsapp() async {
    await ref
        .read(announcementProvider.notifier)
        .markClicked(widget.announcementId);
    final number = _kSupportPhone.replaceAll(RegExp(r'[^\d]'), '');
    final uri = Uri.parse('https://wa.me/$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F0),
      body: _loading
          ? const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF1A6B47),
          strokeWidth: 2.5,
        ),
      )
          : _item == null
          ? _NotFound()
          : _DetailBody(
        item: _item!,
        fadeAnim: _fadeSlide,
        onCall: _call,
        onWhatsApp: _whatsapp,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Detail Body
// ─────────────────────────────────────────────────────────────────────────────
class _DetailBody extends StatelessWidget {
  final Announcement item;
  final Animation<double> fadeAnim;
  final VoidCallback onCall;
  final VoidCallback onWhatsApp;

  const _DetailBody({
    required this.item,
    required this.fadeAnim,
    required this.onCall,
    required this.onWhatsApp,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ── Sliver app bar with hero image
        SliverAppBar(
          expandedHeight: item.image != null && item.image!.isNotEmpty
              ? 280
              : 120,
          pinned: true,
          backgroundColor: const Color(0xFF0F1923),
          iconTheme: const IconThemeData(color: Colors.white),
          flexibleSpace: FlexibleSpaceBar(
            background: item.image != null && item.image!.isNotEmpty
                ? _HeroImage(url: item.image!)
                : _HeroPlaceholder(),
          ),
        ),

        // ── Content
        SliverToBoxAdapter(
          child: FadeTransition(
            opacity: fadeAnim,
            child: SlideTransition(
              position: Tween<Offset>(
                  begin: const Offset(0, 0.06), end: Offset.zero)
                  .animate(fadeAnim),
              child: Column(
                children: [
                  // ── White card — title section
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badges
                        _BadgesRow(item: item),
                        const SizedBox(height: 12),

                        // Title
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F1923),
                            height: 1.25,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Meta row
                        Row(
                          children: [
                            const Icon(Icons.access_time_rounded,
                                size: 14, color: Color(0xFF9CA3AF)),
                            const SizedBox(width: 4),
                            Text(
                              _formatDate(item.createdAt),
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF9CA3AF)),
                            ),
                            if (item.startDate != null ||
                                item.endDate != null) ...[
                              const SizedBox(width: 12),
                              const Icon(Icons.date_range_rounded,
                                  size: 14, color: Color(0xFF9CA3AF)),
                              const SizedBox(width: 4),
                              Text(
                                '${item.startDate ?? '—'} → ${item.endDate ?? '—'}',
                                style: const TextStyle(
                                    fontSize: 12, color: Color(0xFF9CA3AF)),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ── Content card
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section label
                        Row(
                          children: [
                            Container(
                              width: 3,
                              height: 16,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A6B47),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'DETAILS',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A6B47),
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Body text
                        Text(
                          item.content,
                          style: const TextStyle(
                            fontSize: 15.5,
                            color: Color(0xFF374151),
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ── Contact card
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 3,
                              height: 16,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A6B47),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'CONTACT SUPPORT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A6B47),
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Support info row
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5EE),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Icon(
                                Icons.support_agent_rounded,
                                color: Color(0xFF1A6B47),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  _kSupportName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F1923),
                                  ),
                                ),
                                Text(
                                  _kSupportPhone,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6B7280)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // ── Buttons
                        Row(
                          children: [
                            Expanded(
                              child: _CallButton(onTap: onCall),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _WhatsAppButton(onTap: onWhatsApp),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'January','February','March','April','May','June',
      'July','August','September','October','November','December'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Hero image / placeholder
// ─────────────────────────────────────────────────────────────────────────────
class _HeroImage extends StatelessWidget {
  final String url;
  const _HeroImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(url,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _HeroPlaceholder()),
        // bottom gradient so app bar text is readable
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0xCC000000)],
                stops: [0.4, 1.0],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F3D28), Color(0xFF1A6B47)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.campaign_rounded, size: 64, color: Colors.white24),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Badges row
// ─────────────────────────────────────────────────────────────────────────────
class _BadgesRow extends StatelessWidget {
  final Announcement item;
  const _BadgesRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final badges = <Widget>[];

    if (!item.isRead) {
      badges.add(_Chip(label: '✦ NEW', bg: const Color(0xFFE8F5EE),
          fg: const Color(0xFF1A6B47)));
    }
    if (item.isPinned) {
      badges.add(_Chip(label: '📌 PINNED', bg: const Color(0xFFFFF7ED),
          fg: const Color(0xFFB45309)));
    }
    if ((item.priority) >= 2) {
      badges.add(_Chip(label: '🔥 IMPORTANT', bg: const Color(0xFFFEF2F2),
          fg: const Color(0xFFDC2626)));
    }

    if (badges.isEmpty) return const SizedBox.shrink();

    return Wrap(spacing: 8, runSpacing: 6, children: badges);
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const _Chip({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: fg,
              letterSpacing: 0.8)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Action buttons
// ─────────────────────────────────────────────────────────────────────────────
class _CallButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CallButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF0F1923),
        side: const BorderSide(color: Color(0xFF0F1923), width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: onTap,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.call_rounded, size: 18),
          SizedBox(width: 8),
          Text('Call',
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _WhatsAppButton extends StatelessWidget {
  final VoidCallback onTap;
  const _WhatsAppButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF25D366),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: onTap,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_rounded, size: 18),
          SizedBox(width: 8),
          Text('WhatsApp',
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Not found
// ─────────────────────────────────────────────────────────────────────────────
class _NotFound extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F0),
      appBar: AppBar(backgroundColor: const Color(0xFFF5F4F0), elevation: 0),
      body: const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.search_off_rounded, size: 56, color: Color(0xFFD1D5DB)),
          SizedBox(height: 12),
          Text('Announcement not found',
              style: TextStyle(fontSize: 15, color: Color(0xFF9CA3AF))),
        ]),
      ),
    );
  }
}