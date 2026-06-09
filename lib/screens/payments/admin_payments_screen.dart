// lib/features/payments/screens/admin_payments_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/payment_models.dart';
import '../../services/payment_service.dart';
import '../../widgets/receipt_bottom_sheet.dart';
import '../../widgets/release_dialog.dart';

class AdminPaymentsScreen extends StatefulWidget {
  final PaymentService service;
  const AdminPaymentsScreen({super.key, required this.service});

  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late Future<AdminPaymentsResponse> _future;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _future = widget.service.getAdminPayments();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => _future = widget.service.getAdminPayments());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Pending Collection'),
            Tab(text: 'Pending Release'),
            Tab(text: 'Released'),
            Tab(text: 'Collected'),
          ],
        ),
      ),
      body: FutureBuilder<AdminPaymentsResponse>(
        future: _future,
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(snap.error.toString()),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _refresh, child: const Text('Retry')),
              ]),
            );
          }
          final data = snap.data!;
          return TabBarView(
            controller: _tabs,
            children: [
              // Tab 1 — Pending Collection
              _PendingCollectionTab(renewals: data.pendingCollection),

              // Tab 2 — Pending Release (teachers + staff)
              _PendingReleaseTab(
                teachers: data.pendingTeacherRelease,
                staff: data.pendingStaffRelease,
                service: widget.service,
                onRefresh: _refresh,
              ),

              // Tab 3 — Released
              _ReleasedTab(
                teachers: data.releasedTeachers,
                staff: data.releasedStaff,
                service: widget.service,
              ),

              // Tab 4 — Collected
              _CollectedTab(
                payments: data.collected,
                service: widget.service,
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Tab 1: Pending Collection ─────────────────────────────────────────────────

class _PendingCollectionTab extends StatelessWidget {
  final List<AdmissionRenewal> renewals;
  const _PendingCollectionTab({required this.renewals});

  @override
  Widget build(BuildContext context) {
    if (renewals.isEmpty) return const Center(child: Text('No pending collections'));
    return ListView.builder(
      itemCount: renewals.length,
      itemBuilder: (ctx, i) => _RenewalCollectionTile(renewal: renewals[i]),
    );
  }
}

class _RenewalCollectionTile extends StatelessWidget {
  final AdmissionRenewal renewal;
  const _RenewalCollectionTile({required this.renewal});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isOverdue = renewal.isOverdue;
    final Color accent = isOverdue ? cs.error : Colors.orange;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: accent.withOpacity(0.1),
        child: Icon(Icons.person_outline, color: accent, size: 20),
      ),
      title: Text(renewal.studentName ?? 'Student',
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        '${renewal.courseName ?? '—'} · Due ${renewal.renewalTo != null
            ? DateFormat('d MMM yyyy').format(renewal.renewalTo!)
            : '—'}',
        style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('₹${renewal.finalAmount.toStringAsFixed(0)}',
              style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 15, color: accent)),
          _Badge(label: isOverdue ? 'Overdue' : 'Pending', color: accent),
        ],
      ),
    );
  }
}

// ── Tab 2: Pending Release ─────────────────────────────────────────────────────

class _PendingReleaseTab extends StatelessWidget {
  final List<TeacherPayment> teachers;
  final List<StaffPayment> staff;
  final PaymentService service;
  final VoidCallback onRefresh;

  const _PendingReleaseTab({
    required this.teachers,
    required this.staff,
    required this.service,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (teachers.isEmpty && staff.isEmpty) {
      return const Center(child: Text('Nothing to release'));
    }
    return ListView(
      children: [
        if (teachers.isNotEmpty) ...[
          _SectionHeader('TEACHER PAYMENTS'),
          ...teachers.map((t) => _TeacherReleaseTile(
                payment: t,
                service: service,
                onReleased: onRefresh,
              )),
        ],
        if (staff.isNotEmpty) ...[
          _SectionHeader('STAFF SALARIES'),
          ...staff.map((s) => _StaffReleaseTile(
                payment: s,
                service: service,
                onReleased: onRefresh,
              )),
        ],
      ],
    );
  }
}

class _TeacherReleaseTile extends StatelessWidget {
  final TeacherPayment payment;
  final PaymentService service;
  final VoidCallback onReleased;
  const _TeacherReleaseTile(
      {required this.payment, required this.service, required this.onReleased});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.school_outlined, size: 18)),
      title: Text(payment.teacherName ?? 'Teacher',
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        '${payment.totalClasses ?? 0} classes · ${_period()}',
        style: const TextStyle(fontSize: 12),
      ),
      trailing: _ReleaseButton(
        amount: payment.amount,
        onTap: () => _release(context),
      ),
    );
  }

  String _period() {
    if (payment.periodStart == null) return '';
    return DateFormat('MMM d').format(payment.periodStart!) +
        ' – ' +
        DateFormat('MMM d').format(payment.periodEnd!);
  }

  Future<void> _release(BuildContext context) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const ReleaseDialog(type: 'teacher'),
    );
    if (result == null) return;
    try {
      await service.releaseTeacherPayment(
        payment.id,
        paymentMethod: result['method'],
        transactionNo: result['txn'],
        remarks: result['remarks'],
      );
      onReleased();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Payment released!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}

class _StaffReleaseTile extends StatelessWidget {
  final StaffPayment payment;
  final PaymentService service;
  final VoidCallback onReleased;
  const _StaffReleaseTile(
      {required this.payment, required this.service, required this.onReleased});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading:
          const CircleAvatar(child: Icon(Icons.badge_outlined, size: 18)),
      title: Text(payment.staffName ?? 'Staff',
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(payment.salaryMonth ?? payment.month ?? '—',
          style: const TextStyle(fontSize: 12)),
      trailing: _ReleaseButton(
        amount: payment.finalAmount,
        onTap: () => _release(context),
      ),
    );
  }

  Future<void> _release(BuildContext context) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const ReleaseDialog(type: 'staff'),
    );
    if (result == null) return;
    try {
      await service.releaseStaffPayment(
        payment.id,
        paymentMethod: result['method'],
        transactionNo: result['txn'],
        remarks: result['remarks'],
      );
      onReleased();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Salary paid!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}

class _ReleaseButton extends StatelessWidget {
  final double amount;
  final VoidCallback onTap;
  const _ReleaseButton({required this.amount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('₹${amount.toStringAsFixed(0)}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 4),
        SizedBox(
          height: 28,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
            child: const Text('Release'),
          ),
        ),
      ],
    );
  }
}

// ── Tab 3: Released ───────────────────────────────────────────────────────────

class _ReleasedTab extends StatelessWidget {
  final List<TeacherPayment> teachers;
  final List<StaffPayment> staff;
  final PaymentService service;
  const _ReleasedTab({required this.teachers, required this.staff, required this.service});

  @override
  Widget build(BuildContext context) {
    if (teachers.isEmpty && staff.isEmpty) return const Center(child: Text('No released payments'));
    return ListView(
      children: [
        if (teachers.isNotEmpty) ...[
          _SectionHeader('TEACHERS'),
          ...teachers.map((t) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.school_outlined, size: 18)),
                title: Text(t.teacherName ?? 'Teacher',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(t.paidAt != null
                    ? DateFormat('d MMM yyyy').format(t.paidAt!)
                    : '—', style: const TextStyle(fontSize: 12)),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('₹${t.amount.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    _Badge(label: 'Released', color: Colors.green),
                  ],
                ),
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ReceiptBottomSheet(type: 'teacher', id: t.id, service: service),
                ),
              )),
        ],
        if (staff.isNotEmpty) ...[
          _SectionHeader('STAFF'),
          ...staff.map((s) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.badge_outlined, size: 18)),
                title: Text(s.staffName ?? 'Staff',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(s.salaryMonth ?? '—', style: const TextStyle(fontSize: 12)),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('₹${s.finalAmount.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    _Badge(label: 'Paid', color: Colors.green),
                  ],
                ),
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ReceiptBottomSheet(type: 'staff', id: s.id, service: service),
                ),
              )),
        ],
      ],
    );
  }
}

// ── Tab 4: Collected ──────────────────────────────────────────────────────────

class _CollectedTab extends StatelessWidget {
  final List<AdmissionPayment> payments;
  final PaymentService service;
  const _CollectedTab({required this.payments, required this.service});

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) return const Center(child: Text('No collected payments'));

    final grouped = <String, List<AdmissionPayment>>{};
    for (final p in payments) {
      final k = p.paidAt != null ? DateFormat('MMMM yyyy').format(p.paidAt!) : 'Unknown';
      grouped.putIfAbsent(k, () => []).add(p);
    }

    return ListView(
      children: grouped.entries.expand((e) => [
        _SectionHeader(e.key.toUpperCase()),
        ...e.value.map((p) => ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.green.withOpacity(0.1),
                child: const Icon(Icons.arrow_downward, color: Colors.green, size: 18),
              ),
              title: Text(p.studentName ?? 'Student',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${p.courseName ?? '—'} · ${p.paidAt != null
                    ? DateFormat('d MMM').format(p.paidAt!)
                    : '—'}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('₹${p.amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15, color: Colors.green)),
                  _Badge(label: 'Collected', color: Colors.green),
                ],
              ),
              onTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => ReceiptBottomSheet(type: 'admission', id: p.id, service: service),
              ),
            )),
      ]).toList(),
    );
  }
}

// ── Shared helpers ─────────────────────────────────────────────────────────────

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

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8)),
        child: Text(label,
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w700, color: color)),
      );
}
