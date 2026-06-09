// lib/features/payments/widgets/release_dialog.dart

import 'package:flutter/material.dart';

/// Shown when admin taps "Release" on a teacher or staff payment.
/// Returns Map<String, String> with keys: method, txn, remarks
/// Returns null if dismissed.
class ReleaseDialog extends StatefulWidget {
  final String type; // 'teacher' | 'staff'
  const ReleaseDialog({super.key, required this.type});

  @override
  State<ReleaseDialog> createState() => _ReleaseDialogState();
}

class _ReleaseDialogState extends State<ReleaseDialog> {
  String _method = 'bank_transfer';
  final _txnCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  static const _methods = [
    ('bank_transfer', 'Bank Transfer'),
    ('cash', 'Cash'),
    ('upi', 'UPI'),
    ('cheque', 'Cheque'),
  ];

  @override
  void dispose() {
    _txnCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.type == 'teacher' ? 'Release Salary' : 'Pay Salary';
    return AlertDialog(
      title: Text(label),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            value: _method,
            decoration: const InputDecoration(labelText: 'Payment Method'),
            items: _methods
                .map((m) => DropdownMenuItem(value: m.$1, child: Text(m.$2)))
                .toList(),
            onChanged: (v) => setState(() => _method = v ?? 'bank_transfer'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _txnCtrl,
            decoration: const InputDecoration(
              labelText: 'Transaction / Reference No.',
              hintText: 'Optional',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _remarksCtrl,
            decoration: const InputDecoration(
              labelText: 'Remarks',
              hintText: 'Optional',
            ),
            maxLines: 2,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, {
            'method': _method,
            'txn': _txnCtrl.text.trim(),
            'remarks': _remarksCtrl.text.trim(),
          }),
          child: Text(label),
        ),
      ],
    );
  }
}
