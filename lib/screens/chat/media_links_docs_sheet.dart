// lib/screens/chat/media_links_docs_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/chat_api.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  MODEL  (returned by Laravel)
// ─────────────────────────────────────────────────────────────────────────────
//
//  GET /api/chat/conversations/{id}/shared-media?type=media|links|docs
//
//  { "data": [ { "id":1, "type":"image"|"video"|"link"|"file",
//    "media_url":"...", "thumb_url":"...",
//    "link_title":"...", "link_url":"...", "link_domain":"...",
//    "file_name":"...", "file_ext":"pdf", "file_size":204800,
//    "sent_at":"2025-06-01T10:30:00Z" } ] }

class SharedMediaItem {
  final int id;
  final String type;
  final String? mediaUrl;
  final String? thumbUrl;
  final String? linkTitle;
  final String? linkUrl;
  final String? linkDomain;
  final String? fileName;
  final String? fileExt;
  final int? fileSize;
  final String? sentAt;

  const SharedMediaItem({
    required this.id,
    required this.type,
    this.mediaUrl,
    this.thumbUrl,
    this.linkTitle,
    this.linkUrl,
    this.linkDomain,
    this.fileName,
    this.fileExt,
    this.fileSize,
    this.sentAt,
  });

  factory SharedMediaItem.fromJson(Map<String, dynamic> j) => SharedMediaItem(
    id: j['id'] as int,
    type: j['type'] as String,
    mediaUrl: j['media_url'] as String?,
    thumbUrl: j['thumb_url'] as String?,
    linkTitle: j['link_title'] as String?,
    linkUrl: j['link_url'] as String?,
    linkDomain: j['link_domain'] as String?,
    fileName: j['file_name'] as String?,
    fileExt: j['file_ext'] as String?,
    fileSize: j['file_size'] as int?,
    sentAt: j['sent_at'] as String?,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  PER-TAB LOAD STATE
// ─────────────────────────────────────────────────────────────────────────────
enum _LoadState { idle, loading, done, error }

class _TabData {
  _LoadState state = _LoadState.idle;
  List<SharedMediaItem> items = [];
  String? errorMsg;
}

// ─────────────────────────────────────────────────────────────────────────────
//  PUBLIC SHEET WIDGET
// ─────────────────────────────────────────────────────────────────────────────
//
//  Usage in chat_appbar.dart  (_showMediaSheet):
//
//    void _showMediaSheet(BuildContext ctx, WidgetRef ref, AppColors c) {
//      final conv = ref.read(chatProvider).activeConv;
//      if (conv == null) return;
//      showModalBottomSheet(
//        context: ctx,
//        backgroundColor: c.bg2,
//        isScrollControlled: true,
//        shape: const RoundedRectangleBorder(
//          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//        ),
//        builder: (_) => MediaLinksDocsSheet(conv: conv, c: c),
//      );
//    }

class MediaLinksDocsSheet extends ConsumerStatefulWidget {
  final Conversation conv;
  final AppColors c;

  const MediaLinksDocsSheet({
    super.key,
    required this.conv,
    required this.c,
  });

  @override
  ConsumerState<MediaLinksDocsSheet> createState() =>
      _MediaLinksDocsSheetState();
}

class _MediaLinksDocsSheetState extends ConsumerState<MediaLinksDocsSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  // index 0 = Media, 1 = Links, 2 = Docs
  final List<_TabData> _data = [_TabData(), _TabData(), _TabData()];

  // Maps tab index → ?type= value expected by Laravel
  static const _typeKeys = ['media', 'links', 'docs'];

  AppColors get c => widget.c;
  Conversation get conv => widget.conv;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _tabs.addListener(_onTabChanged);
    _loadTab(0); // pre-load first tab
  }

  @override
  void dispose() {
    _tabs.removeListener(_onTabChanged);
    _tabs.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabs.indexIsChanging) return;
    _loadTab(_tabs.index);
  }

  // ── API call (lazy, once per tab) ─────────────────────────────────────────
  // Uses ChatApi.getSharedMedia() which is added to chat_api.dart below.
  // ChatApi's Dio interceptor already injects the Bearer token.
  Future<void> _loadTab(int idx) async {
    if (_data[idx].state != _LoadState.idle) return;

    setState(() => _data[idx].state = _LoadState.loading);

    try {
      final api = ref.read(chatApiProvider);
      final items = await api.getSharedMedia(
        conversationId: conv.id,
        type: _typeKeys[idx],
      );

      if (!mounted) return;
      setState(() {
        _data[idx].items = items;
        _data[idx].state = _LoadState.done;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _data[idx].state = _LoadState.error;
        _data[idx].errorMsg = e.toString();
      });
    }
  }

  void _retryTab(int idx) {
    setState(() => _data[idx].state = _LoadState.idle);
    _loadTab(idx);
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (_, scroll) => Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                _sheetHandle(),
                const SizedBox(height: 12),
                Text(
                  'Media, Links & Docs',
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
                  indicatorSize: TabBarIndicatorSize.label,
                  tabs: [
                    _tabLabel('Media', Icons.perm_media_outlined, 0),
                    _tabLabel('Links', Icons.link_outlined, 1),
                    _tabLabel('Docs', Icons.insert_drive_file_outlined, 2),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _mediaTab(scroll),
                _linksTab(scroll),
                _docsTab(scroll),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab label with loaded-count badge ─────────────────────────────────────
  Widget _tabLabel(String label, IconData icon, int idx) {
    final count = _data[idx].state == _LoadState.done
        ? _data[idx].items.length
        : null;

    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15),
          const SizedBox(width: 5),
          Text(label),
          if (count != null) ...[
            const SizedBox(width: 4),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: c.green.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  color: c.green,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  TAB 0 – MEDIA  (3-col grid)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _mediaTab(ScrollController scroll) {
    final d = _data[0];
    if (d.state == _LoadState.loading) return _loadingView();
    if (d.state == _LoadState.error) return _errorView(d.errorMsg, () => _retryTab(0));
    if (d.state == _LoadState.done && d.items.isEmpty) {
      return _emptyView('No media shared yet', Icons.perm_media_outlined);
    }
    if (d.state == _LoadState.idle) return const SizedBox.shrink();

    return GridView.builder(
      controller: scroll,
      padding: const EdgeInsets.all(3),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
      ),
      itemCount: d.items.length,
      itemBuilder: (_, i) {
        final item = d.items[i];
        final isVideo = item.type == 'video';
        final thumb = item.thumbUrl ?? item.mediaUrl;

        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Stack(
            fit: StackFit.expand,
            children: [
              thumb != null
                  ? Image.network(
                thumb,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _mediaTilePlaceholder(isVideo),
              )
                  : _mediaTilePlaceholder(isVideo),

              if (isVideo)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.play_arrow,
                        color: Colors.white, size: 20),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _mediaTilePlaceholder(bool isVideo) => Container(
    color: c.bg3,
    child: Icon(
      isVideo ? Icons.videocam_outlined : Icons.image_outlined,
      color: c.text3,
      size: 28,
    ),
  );

  // ─────────────────────────────────────────────────────────────────────────
  //  TAB 1 – LINKS
  // ─────────────────────────────────────────────────────────────────────────
  Widget _linksTab(ScrollController scroll) {
    final d = _data[1];
    if (d.state == _LoadState.loading) return _loadingView();
    if (d.state == _LoadState.error) return _errorView(d.errorMsg, () => _retryTab(1));
    if (d.state == _LoadState.done && d.items.isEmpty) {
      return _emptyView('No links shared yet', Icons.link_off_outlined);
    }
    if (d.state == _LoadState.idle) return const SizedBox.shrink();

    return ListView.separated(
      controller: scroll,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: d.items.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: c.bg3),
      itemBuilder: (_, i) {
        final item = d.items[i];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c.bg3,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.green.withOpacity(0.3)),
                ),
                child: Icon(Icons.public, color: c.green, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.linkTitle ?? item.linkUrl ?? 'Link',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (item.linkDomain != null || item.linkUrl != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: c.green.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.linkDomain ?? item.linkUrl!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: c.green,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    if (item.sentAt != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _fmtDate(item.sentAt!),
                        style: TextStyle(color: c.text3, fontSize: 11),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: c.text3, size: 20),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  TAB 2 – DOCS
  // ─────────────────────────────────────────────────────────────────────────
  Widget _docsTab(ScrollController scroll) {
    final d = _data[2];
    if (d.state == _LoadState.loading) return _loadingView();
    if (d.state == _LoadState.error) return _errorView(d.errorMsg, () => _retryTab(2));
    if (d.state == _LoadState.done && d.items.isEmpty) {
      return _emptyView('No documents shared yet', Icons.folder_open_outlined);
    }
    if (d.state == _LoadState.idle) return const SizedBox.shrink();

    return ListView.separated(
      controller: scroll,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: d.items.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: c.bg3),
      itemBuilder: (_, i) {
        final item = d.items[i];
        final extColor = _fileExtColor(item.fileExt);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: extColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    (item.fileExt ?? 'FILE').toUpperCase(),
                    style: TextStyle(
                      color: extColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.fileName ?? 'Document',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (item.fileSize != null)
                          Text(_fmtSize(item.fileSize!),
                              style:
                              TextStyle(color: c.text3, fontSize: 12)),
                        if (item.fileSize != null && item.sentAt != null)
                          Text(' · ',
                              style:
                              TextStyle(color: c.text3, fontSize: 12)),
                        if (item.sentAt != null)
                          Text(_fmtDate(item.sentAt!),
                              style:
                              TextStyle(color: c.text3, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {/* TODO: open / download */},
                child: Icon(Icons.download_outlined,
                    color: c.green, size: 22),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  //  SHARED STATE VIEWS
  // ─────────────────────────────────────────────────────────────────────────
  Widget _loadingView() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(color: c.green, strokeWidth: 2.5),
        const SizedBox(height: 12),
        Text('Loading…',
            style: TextStyle(color: c.text3, fontSize: 13)),
      ],
    ),
  );

  Widget _errorView(String? msg, VoidCallback onRetry) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_outlined, color: c.text3, size: 40),
          const SizedBox(height: 10),
          Text('Failed to load',
              style: TextStyle(
                  color: c.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          if (msg != null) ...[
            const SizedBox(height: 4),
            Text(msg,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.text3, fontSize: 12)),
          ],
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: onRetry,
            icon: Icon(Icons.refresh, color: c.green, size: 18),
            label: Text('Retry',
                style: TextStyle(color: c.green)),
          ),
        ],
      ),
    ),
  );

  Widget _emptyView(String label, IconData icon) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: c.text3, size: 40),
        const SizedBox(height: 10),
        Text(label,
            style: TextStyle(color: c.text3, fontSize: 14)),
      ],
    ),
  );

  // ─────────────────────────────────────────────────────────────────────────
  //  HELPERS
  // ─────────────────────────────────────────────────────────────────────────
  Color _fileExtColor(String? ext) {
    switch (ext?.toLowerCase()) {
      case 'pdf':         return Colors.red;
      case 'doc':
      case 'docx':        return Colors.blue;
      case 'xls':
      case 'xlsx':        return Colors.green;
      case 'ppt':
      case 'pptx':        return Colors.orange;
      case 'zip':
      case 'rar':
      case '7z':          return Colors.purple;
      case 'mp3':
      case 'wav':
      case 'ogg':         return Colors.teal;
      default:            return Colors.blueGrey;
    }
  }

  String _fmtSize(int b) {
    if (b < 1024) return '$b B';
    if (b < 1048576) return '${(b / 1024).toStringAsFixed(1)} KB';
    return '${(b / 1048576).toStringAsFixed(1)} MB';
  }

  String _fmtDate(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inDays == 0) return 'Today';
      if (diff.inDays == 1) return 'Yesterday';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return iso;
    }
  }

  Widget _sheetHandle() => Container(
    width: 40,
    height: 4,
    decoration: BoxDecoration(
      color: c.text3.withOpacity(0.3),
      borderRadius: BorderRadius.circular(2),
    ),
  );
}