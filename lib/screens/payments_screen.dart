import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sample_data.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});
  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).bg2,
      body: Column(
        children: [
          // ── App bar
          Container(
            color: AppColors.of(context).bg2,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    // IconButton(
                    //   icon: Icon(
                    //     Icons.arrow_back,
                    //     color: AppColors.of(context).text,
                    //   ),
                    //   onPressed: () => Navigator.pop(context),
                    // ),
                    Expanded(
                      child: Text(
                        'Payments',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).text,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.help_outline,
                        color: AppColors.of(context).text2,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Wallet hero card
          // _WalletHero(onAction: _handleAction),

          // ── Tabs
          Container(
            color: AppColors.of(context).bg2,
            child: TabBar(
              controller: _tabs,
              indicatorColor: AppColors.of(context).green,
              indicatorWeight: 2.5,
              labelColor: AppColors.of(context).green,
              unselectedLabelColor: AppColors.of(context).text3,
              labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              tabs: const [
                Tab(text: 'Paid'),
                Tab(text: 'Pending'),
              ],
            ),
          ),

          // ── Tab content
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _PaidList(records: SampleData.paidRecords),
                _PendingList(records: SampleData.pendingRecords),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleAction(String action) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.of(context).bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _PayActionSheet(action: action),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Wallet Hero
// ──────────────────────────────────────────────────────────────────────────────
class _WalletHero extends StatelessWidget {
  final ValueChanged<String> onAction;
  const _WalletHero({required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF003D30), Color(0xFF005C4B)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        children: [
          Text(
            'Wallet Balance',
            style: TextStyle(fontSize: 13, color: Colors.white60),
          ),
          const SizedBox(height: 4),
          Text(
            '₹ 2,450.00',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'UPI Linked · SBI •••• 4821',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _actionBtn('📤', 'Send', () => onAction('Send')),
              _actionBtn('📥', 'Receive', () => onAction('Receive')),
              _actionBtn('💳', 'Add Money', () => onAction('Add Money')),
              _actionBtn('🏦', 'Withdraw', () => onAction('Withdraw')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(String emoji, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: TextStyle(fontSize: 24)),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Paid list
// ──────────────────────────────────────────────────────────────────────────────
class _PaidList extends StatelessWidget {
  final List<PaymentRecord> records;
  const _PaidList({required this.records});

  @override
  Widget build(BuildContext context) {
    // Group by month-year
    final Map<String, List<PaymentRecord>> grouped = {};
    for (final r in records) {
      final key = DateFormat('MMMM yyyy').format(r.date);
      grouped.putIfAbsent(key, () => []).add(r);
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: grouped.entries.expand((entry) {
        return [
          SectionLabel(entry.key.toUpperCase()),
          ...entry.value.map(
            (r) => Column(
              children: [
                _PayTile(record: r),
                SizedBox(height: 8,),
                // Divider(
                //   height: 0.5,
                //   color: AppColors.of(context).divider,
                //   indent: 74,
                // ),
              ],
            ),
          ),
        ];
      }).toList(),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Pending list
// ──────────────────────────────────────────────────────────────────────────────
class _PendingList extends StatelessWidget {
  final List<PaymentRecord> records;
  const _PendingList({required this.records});

  @override
  Widget build(BuildContext context) {
    final youOwe = records.where((r) => !r.isIncoming).toList();
    final owedToYou = records.where((r) => r.isIncoming).toList();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        if (youOwe.isNotEmpty) ...[
          const SectionLabel('YOU OWE'),
          ...youOwe.map(
            (r) => Column(
              children: [
                _PayTile(record: r),
                Divider(
                  height: 0.5,
                  color: AppColors.of(context).divider,
                  indent: 74,
                ),
              ],
            ),
          ),
        ],
        if (owedToYou.isNotEmpty) ...[
          const SectionLabel('OTHERS OWE YOU'),
          ...owedToYou.map(
            (r) => Column(
              children: [
                _PayTile(record: r),
                Divider(
                  height: 0.5,
                  color: AppColors.of(context).divider,
                  indent: 74,
                ),
              ],
            ),
          ),
        ],
        // Reminder nudge
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.of(context).bg2,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              // Text(
              //   '💡 Remind friends about pending payments directly in chat',
              //   style: TextStyle(
              //     fontSize: 13,
              //     color: AppColors.of(context).text2,
              //   ),
              //   textAlign: TextAlign.center,
              // ),
              const SizedBox(height: 12),
              // SizedBox(
              //   width: double.infinity,
              //   child: ElevatedButton(
              //     onPressed: () {},
              //     style: ElevatedButton.styleFrom(
              //       backgroundColor: AppColors.of(context).green,
              //       foregroundColor: Colors.white,
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(20),
              //       ),
              //       padding: const EdgeInsets.symmetric(vertical: 10),
              //     ),
              //     child: Text(
              //       'Send Reminder',
              //       style: TextStyle(fontWeight: FontWeight.w600),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Single payment tile
// ──────────────────────────────────────────────────────────────────────────────
class _PayTile extends StatelessWidget {
  final PaymentRecord record;
  const _PayTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final amountStr = record.isIncoming
        ? '+ ₹${record.amount.toStringAsFixed(0)}'
        : '- ₹${record.amount.toStringAsFixed(0)}';
    final amountColor = record.isIncoming
        ? AppColors.of(context).green
        : AppColors.of(context).red;

    String statusLabel;
    Color statusBg;
    Color statusFg;
    if (record.isOverdue) {
      statusLabel = 'Overdue';
      statusBg = AppColors.of(context).red.withOpacity(0.15);
      statusFg = AppColors.of(context).red;
    } else if (record.isPending) {
      statusLabel = record.isIncoming ? 'Awaiting' : 'Pending';
      statusBg = Colors.yellow.withOpacity(0.15);
      statusFg = Colors.yellow;
    } else {
      statusLabel = record.isIncoming ? 'Received' : 'Paid';
      statusBg = AppColors.of(context).green.withOpacity(0.15);
      statusFg = AppColors.of(context).green;
    }

    return InkWell(
      onTap: () => _detailSheet(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // WAAvatar(emoji: record.avatar, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.contact,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.of(context).text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${DateFormat('MMM d').format(record.date)} · ${record.note}',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.of(context).text3,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  amountStr,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: amountColor,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statusFg,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _detailSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.of(context).bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.of(context).bg4,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            WAAvatar(name: record.avatar, size: 60),
            const SizedBox(height: 12),
            Text(
              record.contact,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.of(context).text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              record.note,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.of(context).text3,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.of(context).bg3,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Amount',
                    style: TextStyle(color: AppColors.of(context).text3),
                  ),
                  Text(
                    '${record.isIncoming ? "+" : "-"} ₹${record.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: record.isIncoming
                          ? AppColors.of(context).green
                          : AppColors.of(context).red,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _detailRow(
                context,'Date', DateFormat('MMMM d, yyyy').format(record.date)),
            _detailRow(
                context,'Status', record.isPending ? 'Pending' : 'Completed'),
            _detailRow(
                context,'Transaction ID', 'TXN${record.id.padLeft(8, '0')}'),
            const SizedBox(height: 16),
            if (record.isPending)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.of(context).green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Pay Now',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(BuildContext context,String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: AppColors.of(context).text3, fontSize: 14),
          ),
          Text(
            value,
            style: TextStyle(
              color: AppColors.of(context).text,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
//  Pay Action Sheet (Send / Receive / Add Money / Withdraw)
// ──────────────────────────────────────────────────────────────────────────────
class _PayActionSheet extends StatelessWidget {
  final String action;
  const _PayActionSheet({required this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 20,
        right: 20,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.of(context).bg4,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            action,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.of(context).text,
            ),
          ),
          const SizedBox(height: 20),

          if (action == 'Send' || action == 'Receive') ...[
            Text(
              'To / From',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.of(context).green,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.of(context).bg3,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    color: AppColors.of(context).text3,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      style: TextStyle(
                        color: AppColors.of(context).text,
                        fontSize: 15,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search contacts',
                        hintStyle: TextStyle(
                          color: AppColors.of(context).text3,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          Text(
            'Amount',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.of(context).green,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.of(context).bg3,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Text(
                  '₹ ',
                  style: TextStyle(
                    color: AppColors.of(context).text,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                      color: AppColors.of(context).text,
                      fontSize: 18,
                    ),
                    decoration: InputDecoration(
                      hintText: '0.00',
                      hintStyle: TextStyle(
                        color: AppColors.of(context).text3,
                        fontSize: 18,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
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
                backgroundColor: AppColors.of(context).green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                'Proceed to $action',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
