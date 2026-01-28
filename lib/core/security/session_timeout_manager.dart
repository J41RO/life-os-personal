import 'dart:async';
import 'package:flutter/material.dart';

class SessionTimeoutManager extends StatefulWidget {
  final Widget child;
  final Duration timeout;
  final GlobalKey<NavigatorState> navigatorKey;

  const SessionTimeoutManager({
    super.key,
    required this.child,
    required this.navigatorKey,
    this.timeout = const Duration(minutes: 5),
  });

  @override
  State<SessionTimeoutManager> createState() => _SessionTimeoutManagerState();
}

class _SessionTimeoutManagerState extends State<SessionTimeoutManager>
    with WidgetsBindingObserver {
  Timer? _timer;
  DateTime? _backgroundTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resetTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _backgroundTime = DateTime.now();
      _timer?.cancel();
    } else if (state == AppLifecycleState.resumed) {
      if (_backgroundTime != null) {
        final duration = DateTime.now().difference(_backgroundTime!);
        if (duration > widget.timeout) {
          _lockApp();
        } else {
          _resetTimer();
        }
      }
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    _timer = Timer(widget.timeout, _lockApp);
  }

  void _lockApp() {
    if (widget.navigatorKey.currentState != null) {
      debugPrint("[SessionManager] Timeout Reached. Locking App.");
      widget.navigatorKey.currentState!
          .pushNamedAndRemoveUntil('/lock-verify', (route) => false);
    }
  }

  void _handleUserInteraction([_]) {
    _resetTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handleUserInteraction,
      onPointerMove: _handleUserInteraction,
      onPointerUp: _handleUserInteraction,
      child: widget.child,
    );
  }
}
