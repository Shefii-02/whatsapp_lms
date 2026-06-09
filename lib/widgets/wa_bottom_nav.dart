// // lib/widgets/wa_bottom_nav.dart
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../providers/auth_provider.dart';
// import '../theme/app_theme.dart';
//
// class WABottomNav extends ConsumerWidget {
//   final int currentIndex;
//   final ValueChanged<int> onTap;
//
//   const WABottomNav({
//     super.key,
//     required this.currentIndex,
//     required this.onTap,
//   });
//
//   static const _items = [
//     {'icon': Icons.chat,              'label': 'Chats'},
//     {'icon': Icons.update,            'label': 'Updates'},
//     {'icon': Icons.payment_outlined,  'label': 'Payments'}, // label overridden below
//     {'icon': Icons.settings_outlined, 'label': 'Settings'},
//   ];
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final c    = AppColors.of(context);
//     final role = ref.watch(authProvider).userRole;
//
//     // Label and icon change per role
//     final String paymentLabel = switch (role) {
//       'teacher' => 'Earnings',
//       'admin'   => 'Payments',
//       _         => 'Payments',
//     };
//
//     final IconData paymentIcon = switch (role) {
//       'teacher' => Icons.account_balance_wallet_outlined,
//       'admin'   => Icons.payments_outlined,
//       _         => Icons.payment_outlined,
//     };
//
//     return Container(
//       decoration: BoxDecoration(
//         color:  c.bg2,
//         border: Border(top: BorderSide(color: c.divider, width: 0.5)),
//       ),
//       child: SafeArea(
//         top: false,
//         child: SizedBox(
//           height: 56,
//           child: Row(
//             children: List.generate(_items.length, (i) {
//               final active = i == currentIndex;
//
//               // Resolve label and icon — override index 2 (Payments tab)
//               final String label = i == 2
//                   ? paymentLabel
//                   : _items[i]['label'] as String;
//               final IconData icon = i == 2
//                   ? paymentIcon
//                   : _items[i]['icon'] as IconData;
//
//               return Expanded(
//                 child: InkWell(
//                   onTap: () => onTap(i),
//                   borderRadius: BorderRadius.circular(8),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         icon,
//                         size:  22,
//                         color: active ? c.green : c.text3,
//                       ),
//                       const SizedBox(height: 3),
//                       Text(
//                         label,
//                         style: TextStyle(
//                           fontSize:   10,
//                           color:      active ? c.green : c.text3,
//                           fontWeight: active
//                               ? FontWeight.w600
//                               : FontWeight.normal,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             }),
//           ),
//         ),
//       ),
//     );
//   }
// }