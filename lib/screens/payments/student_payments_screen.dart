// lib/features/payments/screens/student_payments_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/payment_models.dart';
import '../../services/payment_service.dart';
import '../../widgets/receipt_bottom_sheet.dart';

class StudentPaymentsScreen extends StatefulWidget {
  final PaymentService service;
  const StudentPaymentsScreen({super.key, required this.service});

  @override
  State<StudentPaymentsScreen> createState() => _StudentPaymentsScreenState();
}

class _StudentPaymentsScreenState extends State<StudentPaymentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late Future<StudentPaymentsResponse> _future;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _future = widget.service.getStudentPayments();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => _future = widget.service.getStudentPayments());

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text('My Payments'),
        surfaceTintColor: Colors.transparent,
        bottom: TabBar(
          controller: _tabs,
          tabs: const [Tab(text: 'Paid'), Tab(text: 'Pending')],
        ),
      ),
      body: FutureBuilder<StudentPaymentsResponse>(
        future: _future,
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return _ErrorView(error: snap.error.toString(), onRetry: _refresh);
          }
          final data = snap.data!;
          return TabBarView(
            controller: _tabs,
            children: [
              _PaidTab(payments: data.paid, service: widget.service),
              _PendingTab(renewals: data.pending, service: widget.service),
            ],
          );
        },
      ),
    );
  }
}

// ── Paid tab ──────────────────────────────────────────────────────────────────

class _PaidTab extends StatelessWidget {
  final List<AdmissionPayment> payments;
  final PaymentService service;
  const _PaidTab({required this.payments, required this.service});

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) return const _EmptyState(label: 'No paid payments yet');

    // Group by month
    final grouped = <String, List<AdmissionPayment>>{};
    for (final p in payments) {
      final k = p.paidAt != null ? DateFormat('MMMM yyyy').format(p.paidAt!) : 'Unknown';
      grouped.putIfAbsent(k, () => []).add(p);
    }

    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView(
        padding: EdgeInsets.zero,
        children: grouped.entries.expand((e) => [
          _SectionHeader(e.key.toUpperCase()),
          ...e.value.map((p) => _AdmissionTile(
                payment: p,
                onReceiptTap: () => _showReceipt(context, 'admission', p.id, service),
              )),
        ]).toList(),
      ),
    );
  }
}

// ── Pending tab ───────────────────────────────────────────────────────────────

class _PendingTab extends StatelessWidget {
  final List<AdmissionRenewal> renewals;
  final PaymentService service;
  const _PendingTab({required this.renewals, required this.service});

  @override
  Widget build(BuildContext context) {
    if (renewals.isEmpty) return const _EmptyState(label: 'No pending payments');
    return RefreshIndicator(
      onRefresh: () async {},
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: renewals.map((r) => _RenewalTile(renewal: r)).toList(),
      ),
    );
  }
}

// ── Tiles ─────────────────────────────────────────────────────────────────────

class _AdmissionTile extends StatelessWidget {
  final AdmissionPayment payment;
  final VoidCallback onReceiptTap;
  const _AdmissionTile({required this.payment, required this.onReceiptTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: Text(payment.courseName ?? 'Payment',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      subtitle: Text(
        payment.paidAt != null
            ? DateFormat('MMM d, yyyy').format(payment.paidAt!)
            : '—',
        style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '₹${payment.amount.toStringAsFixed(0)}',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: cs.primary),
          ),
          const SizedBox(height: 4),
          _StatusBadge(label: 'Paid', color: cs.primary),
        ],
      ),
      onTap: onReceiptTap,
    );
  }
}

class _RenewalTile extends StatelessWidget {
  final AdmissionRenewal renewal;
  const _RenewalTile({required this.renewal});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isOverdue = renewal.isOverdue;
    final Color accent = isOverdue ? cs.error : Colors.orange;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(renewal.courseName ?? 'Course',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
                _StatusBadge(
                    label: isOverdue ? 'Overdue' : 'Due',
                    color: accent),
              ],
            ),
            const SizedBox(height: 6),
            if (renewal.renewalTo != null)
              Text(
                'Due by ${DateFormat('dd MMM yyyy').format(renewal.renewalTo!)}',
                style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Amount', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                  Text('₹${renewal.finalAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface)),
                ]),
                if (renewal.discountAmount > 0)
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('Discount', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                    Text('- ₹${renewal.discountAmount.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600, color: Colors.green)),
                  ]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

void _showReceipt(BuildContext context, String type, int id, PaymentService service) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => ReceiptBottomSheet(type: type, id: id, service: service),
  );
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader(this.label);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
        child: Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      );
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      );
}

class _EmptyState extends StatelessWidget {
  final String label;
  const _EmptyState({required this.label});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.receipt_long_outlined,
              size: 48, color: Theme.of(context).colorScheme.outlineVariant),
          const SizedBox(height: 12),
          Text(label,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14)),
        ]),
      );
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.error_outline, size: 40),
          const SizedBox(height: 8),
          Text(error, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ]),
      );
}
