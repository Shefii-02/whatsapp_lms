// lib/features/payments/widgets/receipt_bottom_sheet.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/payment_models.dart';
import '../services/payment_service.dart';

class ReceiptBottomSheet extends StatefulWidget {
  final String type; // admission | renewal | teacher | staff
  final int id;
  final PaymentService service;

  const ReceiptBottomSheet({
    super.key,
    required this.type,
    required this.id,
    required this.service,
  });

  @override
  State<ReceiptBottomSheet> createState() => _ReceiptBottomSheetState();
}

class _ReceiptBottomSheetState extends State<ReceiptBottomSheet> {
  late Future<PaymentReceipt> _future;
  bool _downloading = false;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _future = widget.service.getReceipt(widget.type, widget.id);
  }

  Future<void> _download(PaymentReceipt receipt) async {
    setState(() => _downloading = true);
    try {
      final file = await widget.service.downloadReceiptFile(receipt);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved to ${file.path}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Download failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _shareWhatsApp(PaymentReceipt receipt) async {
    setState(() => _sharing = true);
    try {
      // Opens WhatsApp with pre-filled message + receipt link.
      // User selects contact manually — no Meta API or API key needed.
      await widget.service.shareViaWhatsApp(receipt);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _openInBrowser(PaymentReceipt receipt) async {
    final uri = Uri.parse(receipt.receiptUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 20, right: 20, top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 36, height: 4,
            decoration: BoxDecoration(
              color: cs.outlineVariant, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          Text('Receipt',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 20),

          FutureBuilder<PaymentReceipt>(
            future: _future,
            builder: (ctx, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Could not load receipt: ${snap.error}',
                      textAlign: TextAlign.center),
                );
              }
              final receipt = snap.data!;
              return Column(
                children: [
                  // Info row
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cs.surfaceVariant.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(children: [
                      const Icon(Icons.picture_as_pdf_outlined, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(receipt.filename,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Text('PDF Receipt', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11)),
                        ]),
                      ),
                      IconButton(
                        icon: const Icon(Icons.open_in_new_rounded, size: 20),
                        onPressed: () => _openInBrowser(receipt),
                        tooltip: 'Open in browser',
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  // Download button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: _downloading
                          ? const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.download_rounded),
                      label: Text(_downloading ? 'Downloading…' : 'Download PDF'),
                      onPressed: _downloading ? null : () => _download(receipt),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // WhatsApp share button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: _sharing
                          ? const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.chat_rounded, size: 20),
                      label: Text(_sharing ? 'Opening WhatsApp…' : 'Share via WhatsApp'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _sharing ? null : () => _shareWhatsApp(receipt),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Opens WhatsApp — you choose the recipient',
                    style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
