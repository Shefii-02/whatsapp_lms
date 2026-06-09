// lib/features/payments/screens/teacher_payments_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/payment_models.dart';
import '../../services/payment_service.dart';
import '../../widgets/receipt_bottom_sheet.dart';

class TeacherPaymentsScreen extends StatefulWidget {
  final PaymentService service;
  const TeacherPaymentsScreen({super.key, required this.service});

  @override
  State<TeacherPaymentsScreen> createState() => _TeacherPaymentsScreenState();
}

class _TeacherPaymentsScreenState extends State<TeacherPaymentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late Future<TeacherPaymentsResponse> _future;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _future = widget.service.getTeacherPayments();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => _future = widget.service.getTeacherPayments());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Earnings'),
        surfaceTintColor: Colors.transparent,
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Pending Release'),
            Tab(text: 'Released'),
          ],
        ),
      ),
      body: FutureBuilder<TeacherPaymentsResponse>(
        future: _future,
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(snap.error.toString()),
                ElevatedButton(onPressed: _refresh, child: const Text('Retry')),
              ]),
            );
          }
          final data = snap.data!;
          return TabBarView(
            controller: _tabs,
            children: [
              _TeacherPaymentList(
                payments: data.pendingRelease,
                isPending: true,
                service: widget.service,
              ),
              _TeacherPaymentList(
                payments: data.released,
                isPending: false,
                service: widget.service,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TeacherPaymentList extends StatelessWidget {
  final List<TeacherPayment> payments;
  final bool isPending;
  final PaymentService service;

  const _TeacherPaymentList({
    required this.payments,
    required this.isPending,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return Center(
        child: Text(isPending ? 'No pending payments' : 'No released payments'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: payments.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 16),
      itemBuilder: (ctx, i) => _TeacherPaymentCard(
        payment: payments[i],
        isPending: isPending,
        onReceiptTap: isPending
            ? null
            : () => _showReceipt(ctx, payments[i].id, service),
      ),
    );
  }

  void _showReceipt(BuildContext context, int id, PaymentService service) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ReceiptBottomSheet(type: 'teacher', id: id, service: service),
    );
  }
}

class _TeacherPaymentCard extends StatelessWidget {
  final TeacherPayment payment;
  final bool isPending;
  final VoidCallback? onReceiptTap;

  const _TeacherPaymentCard({
    required this.payment,
    required this.isPending,
    this.onReceiptTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = isPending ? Colors.orange : cs.primary;

    return InkWell(
      onTap: () => _showDetail(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isPending ? Icons.hourglass_top_rounded : Icons.check_circle_outline,
                color: color,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _periodLabel(),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${payment.totalClasses ?? 0} classes · ${payment.items.length} course(s)',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${payment.amount.toStringAsFixed(0)}',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: color),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isPending ? 'Pending' : 'Released',
                    style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700, color: color),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _periodLabel() {
    if (payment.periodStart == null || payment.periodEnd == null) return 'Payment';
    return '${DateFormat('d MMM').format(payment.periodStart!)} – '
        '${DateFormat('d MMM yyyy').format(payment.periodEnd!)}';
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _TeacherDetailSheet(payment: payment, onReceiptTap: onReceiptTap),
    );
  }
}

class _TeacherDetailSheet extends StatelessWidget {
  final TeacherPayment payment;
  final VoidCallback? onReceiptTap;

  const _TeacherDetailSheet({required this.payment, this.onReceiptTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      expand: false,
      builder: (ctx, sc) => ListView(
        controller: sc,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(
            child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 20),
          Text('Payment Breakdown',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 16),

          // Amount summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(12)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Net Amount', style: TextStyle(color: cs.onPrimaryContainer)),
              Text('₹${payment.amount.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: cs.primary)),
            ]),
          ),
          const SizedBox(height: 12),

          _Row('Gross Amount', '₹${payment.grossAmount.toStringAsFixed(2)}'),
          if (payment.deductionAmount > 0)
            _Row('Deduction', '- ₹${payment.deductionAmount.toStringAsFixed(2)}'),
          if (payment.deductionReason != null && payment.deductionReason!.isNotEmpty)
            _Row('Deduction Note', payment.deductionReason!),
          _Row('Total Classes', '${payment.totalClasses ?? 0}'),
          if (payment.paymentMethod != null)
            _Row('Method', payment.paymentMethod!),
          if (payment.transactionNo != null)
            _Row('Transaction No.', payment.transactionNo!),
          if (payment.releasedByName != null)
            _Row('Released By', payment.releasedByName!),

          // Course items
          if (payment.items.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Courses', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            ...payment.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.courseName ?? 'Course',
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                    if (item.month != null)
                      Text(item.month!,
                          style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                  ]),
                ),
                Text('₹${item.amount.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ]),
            )),
          ],

          if (onReceiptTap != null) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.download_outlined),
                label: const Text('Download Receipt'),
                onPressed: () { Navigator.pop(context); onReceiptTap!(); },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _Row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
    ]),
  );
}
