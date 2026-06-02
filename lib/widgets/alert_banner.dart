import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/theme.dart';
import '../models2/models.dart';
import '../services/alert_service.dart';
import '../screens/student_alert_screen.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  InAppAlertBanner
//
//  A sliding banner that appears at the TOP of the screen when the app is
//  open and a class alert is received.  Mirrors the "APP OPEN — IN-APP BANNER"
//  panel shown in screen 3 of the design.
//
//  Usage — wrap your root Scaffold with AlertBannerWrapper:
//
//    AlertBannerWrapper(child: YourScaffold())
//
// ══════════════════════════════════════════════════════════════════════════════
class AlertBannerWrapper extends ConsumerStatefulWidget {
  final Widget child;
  const AlertBannerWrapper({super.key, required this.child});

  @override
  ConsumerState<AlertBannerWrapper> createState() => _AlertBannerWrapperState();
}

class _AlertBannerWrapperState extends ConsumerState<AlertBannerWrapper> {
  late final NexusAlertService alertService;

  @override
  void initState() {
    super.initState();
    alertService = NexusAlertService();
    alertService.addListener(_onAlertChanged);
  }

  @override
  void dispose() {
    alertService.removeListener(_onAlertChanged);
    super.dispose();
  }

  void _onAlertChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        // Listen to service and conditionally show banner
        AnimatedSlide(
          offset: alertService.showInAppBanner ? Offset.zero : const Offset(0, -1),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          child: alertService.activeAlert != null
              ? _InAppBanner(alert: alertService.activeAlert!)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _InAppBanner extends StatelessWidget {
  final ClassAlert alert;
  const _InAppBanner({required this.alert});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: GestureDetector(
        onTap: () {
          NexusAlertService().dismissBanner();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => StudentAlertScreen(alert: alert)),
          );
        },
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3F3),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: NexusColors.red.withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: NexusColors.red.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Animated pulse dot
              _PulseDot(),
              const SizedBox(width: 4),
              Text('⚠️', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'URGENT CLASS ALERT',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: NexusColors.red,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Join ${alert.subject} · ${alert.teacher} is live!',
                      style: TextStyle(
                        fontSize: 13,
                        color: NexusColors.TextMid,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  NexusAlertService().dismissBanner();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StudentAlertScreen(alert: alert),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: NexusColors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'JOIN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward, color: Colors.white, size: 13),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => NexusAlertService().dismissBanner(),
                child: Icon(
                  Icons.close,
                  size: 18,
                  color: NexusColors.TextLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Pulsing red circle indicator
class _PulseDot extends StatefulWidget {
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Opacity(
        opacity: _anim.value,
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: NexusColors.red,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
