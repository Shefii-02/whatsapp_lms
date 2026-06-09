// lib/screens/updates_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/announcement_provider.dart';
import '../theme/app_theme.dart';
import 'announcement_detail_screen.dart';

class UpdatesScreen extends ConsumerWidget {
  const UpdatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(announcementProvider);
    final unreadCount = state.items.where((e) => !e.isRead).length;

    return Scaffold(
      backgroundColor: AppColors.of(context).bg2,
      body: CustomScrollView(
        slivers: [
          // ── Sticky header
          SliverAppBar(
            backgroundColor: AppColors.of(context).bg2,
            elevation: 0,
            pinned: true,
            expandedHeight: 110,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              title: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ANNOUNCEMENTS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.5,
                          color: const Color(0xFF1A6B47),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Updates',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.of(context).text,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (unreadCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A6B47),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$unreadCount new',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded,
                    color: Color(0xFF0F1923)),
                onPressed: () =>
                    ref.read(announcementProvider.notifier).fetchAll(),
              ),
            ],
          ),

          // ── Body
          if (state.isLoading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF1A6B47),
                  strokeWidth: 2.5,
                ),
              ),
            )
          else if (state.error != null)
            SliverFillRemaining(
              child: _ErrorView(
                error: state.error!,
                onRetry: () =>
                    ref.read(announcementProvider.notifier).fetchAll(),
              ),
            )
          else if (state.items.isEmpty)
              const SliverFillRemaining(child: _EmptyView())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final item = state.items[index];
                      final isFirst = index == 0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: isFirst
                            ? _FeaturedCard(
                          item: item,
                          onTap: () =>
                              _openDetail(context, ref, item.id),
                        )
                            : _ListCard(
                          item: item,
                          onTap: () =>
                              _openDetail(context, ref, item.id),
                        ),
                      );
                    },
                    childCount: state.items.length,
                  ),
                ),
              ),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, WidgetRef ref, int id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnnouncementDetailScreen(announcementId: id),
      ),
    );
    ref.read(announcementProvider.notifier).refreshItem(id);
  }
}

// ─── Featured (first) card — big hero layout
class _FeaturedCard extends StatelessWidget {
  final dynamic item;
  final VoidCallback onTap;

  const _FeaturedCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image
            if (item.image != null && item.image!.isNotEmpty)
              Stack(
                children: [
                  Image.network(
                    item.image!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder(180),
                  ),
                  // Gradient overlay
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0x99000000)],
                          stops: [0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                  if (!item.isRead)
                    Positioned(
                      top: 14,
                      right: 14,
                      child: _NewBadge(),
                    ),
                  if (item.isPinned)
                    Positioned(
                      top: 14,
                      left: 14,
                      child: _PinBadge(),
                    ),
                ],
              )
            else
              _placeholder(180),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TagRow(isPinned: item.isPinned, isRead: item.isRead),
                  const SizedBox(height: 8),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F1923),
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.content,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF6B7280),
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  _DateRow(date: item.createdAt),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(double h) => Container(
    height: h,
    width: double.infinity,
    color: const Color(0xFFE8F5EE),
    child: const Center(
      child: Icon(Icons.campaign_rounded,
          color: Color(0xFF1A6B47), size: 44),
    ),
  );
}

// ─── Regular list card — compact horizontal layout
class _ListCard extends StatelessWidget {
  final dynamic item;
  final VoidCallback onTap;

  const _ListCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: item.isRead ? Colors.white : const Color(0xFFF0FAF5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.isRead
                ? Colors.transparent
                : const Color(0xFF1A6B47).withOpacity(0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFFE8F5EE),
                ),
                clipBehavior: Clip.hardEdge,
                child: item.image != null && item.image!.isNotEmpty
                    ? Image.network(item.image!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                        Icons.campaign_rounded,
                        color: Color(0xFF1A6B47),
                        size: 30))
                    : const Icon(Icons.campaign_rounded,
                    color: Color(0xFF1A6B47), size: 30),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: item.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                              color: const Color(0xFF0F1923),
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!item.isRead) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF1A6B47),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                        if (item.isPinned) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.push_pin,
                              size: 14, color: Color(0xFF1A6B47)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.content,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    _DateRow(date: item.createdAt),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shared small widgets
class _NewBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1A6B47),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text('NEW',
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 1.2)),
    );
  }
}

class _PinBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.push_pin, size: 12, color: Color(0xFF0F1923)),
        SizedBox(width: 3),
        Text('Pinned',
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F1923))),
      ]),
    );
  }
}

class _TagRow extends StatelessWidget {
  final bool isPinned;
  final bool isRead;
  const _TagRow({required this.isPinned, required this.isRead});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      children: [
        if (!isRead)
          _chip('● UNREAD', const Color(0xFF1A6B47)),
        if (isPinned)
          _chip('📌 PINNED', const Color(0xFF0F1923)),
      ],
    );
  }

  Widget _chip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withOpacity(0.2)),
    ),
    child: Text(label,
        style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.8)),
  );
}

class _DateRow extends StatelessWidget {
  final DateTime date;
  const _DateRow({required this.date});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.access_time_rounded,
            size: 12, color: Color(0xFF9CA3AF)),
        const SizedBox(width: 4),
        Text(
          _fmt(date),
          style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
        ),
      ],
    );
  }

  String _fmt(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 2) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    const m = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${m[dt.month - 1]} ${dt.day}';
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.wifi_off_rounded, size: 52, color: Color(0xFFD1D5DB)),
        const SizedBox(height: 12),
        Text(error,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF6B7280))),
        const SizedBox(height: 16),
        TextButton(
          onPressed: onRetry,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF1A6B47),
          ),
          child: const Text('Try again'),
        ),
      ]),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.notifications_none_rounded,
            size: 56, color: Color(0xFFD1D5DB)),
        SizedBox(height: 12),
        Text('No announcements yet',
            style: TextStyle(fontSize: 16, color: Color(0xFF9CA3AF))),
      ]),
    );
  }
}