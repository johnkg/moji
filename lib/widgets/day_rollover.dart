import 'dart:async';

import 'package:flutter/widgets.dart';

/// Calls [onNewDay] when the calendar day changes while the app is open: at
/// midnight, and when the app comes back to the front after being away.
/// Screens that show "today" use it to redraw, since nothing else would.
class DayRollover extends StatefulWidget {
  const DayRollover({super.key, required this.onNewDay, required this.child, this.clock = DateTime.now});

  final VoidCallback onNewDay;
  final Widget child;

  /// The current time. Replaced in tests.
  final DateTime Function() clock;

  @override
  State<DayRollover> createState() => _DayRolloverState();
}

class _DayRolloverState extends State<DayRollover> with WidgetsBindingObserver {
  late DateTime _day;
  Timer? _timer;

  static DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

  @override
  void initState() {
    super.initState();
    _day = _dayOf(widget.clock());
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    final now = widget.clock();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    // A second past midnight, so the clock has certainly moved on.
    _timer = Timer(nextMidnight.difference(now) + const Duration(seconds: 1), _check);
  }

  void _check() {
    final today = _dayOf(widget.clock());
    if (today != _day) {
      _day = today;
      widget.onNewDay();
    }
    _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Timers can be paused while the app is in the background.
    if (state == AppLifecycleState.resumed) _check();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
