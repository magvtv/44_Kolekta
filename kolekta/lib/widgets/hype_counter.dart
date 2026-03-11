import 'package:flutter/material.dart';
import 'dart:async';
import '../utils/hype_manager.dart';

class HypeCounter extends StatefulWidget {
  final DateTime? endDate;

  const HypeCounter({super.key, this.endDate});

  @override
  State<HypeCounter> createState() => _HypeCounterState();
}

class _HypeCounterState extends State<HypeCounter> {
  Timer? _timer;
  String _timeRemaining = '';

  @override
  void initState() {
    super.initState();
    _updateCounter();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateCounter());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateCounter() {
    if (widget.endDate == null) {
      setState(() => _timeRemaining = 'LIVE NOW');
      return;
    }

    setState(() {
      _timeRemaining = HypeManager.getHypeMessage(widget.endDate!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFD50000).withValues(alpha: 0.2),
        border: Border.all(color: const Color(0xFFD50000), width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer, color: Color(0xFFD50000), size: 14),
          const SizedBox(width: 6),
          Text(
            _timeRemaining,
            style: const TextStyle(
              color: Color(0xFFD50000),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}