import 'dart:async';

import 'package:flutter/material.dart';

import '../core/arabic_date.dart';
import '../core/system_stats.dart';
import '../core/theme.dart';

/// Fiber's page-one widget: a big thin clock, the date and the battery.
class FiberClock extends StatefulWidget {
  const FiberClock({super.key, required this.stats, required this.accent});

  final SystemStats stats;
  final Color accent;

  @override
  State<FiberClock> createState() => _FiberClockState();
}

class _FiberClockState extends State<FiberClock> {
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final n = DateTime.now();
      if (n.minute != _now.minute) setState(() => _now = n);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${two(_now.hour)}:${two(_now.minute)}',
                  textDirection: TextDirection.ltr,
                  style: skin.t(88, weight: FontWeight.w200, height: 1, spacing: -3)),
              const SizedBox(height: 8),
              Text(arabicDate(_now), style: skin.t(16, weight: FontWeight.w500)),
              const SizedBox(height: 2),
              ListenableBuilder(
                listenable: widget.stats,
                builder: (_, __) => Text(
                  widget.stats.charging
                      ? 'يشحن · ${arabicDigits(widget.stats.battery)}٪'
                      : 'البطارية ${arabicDigits(widget.stats.battery)}٪',
                  style: skin.t(14, color: skin.dim),
                ),
              ),
              const SizedBox(height: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 72,
                height: 2,
                decoration: BoxDecoration(
                  color: widget.accent,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
