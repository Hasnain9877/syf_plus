import 'package:flutter/material.dart';

class TrendMovementBadge extends StatelessWidget {
  final int position;
  final int? movement;
  final String status;
  final bool compact;

  const TrendMovementBadge({super.key, required this.position, this.movement, required this.status, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final icon = normalized == 'up' ? Icons.arrow_upward_rounded : normalized == 'down' ? Icons.arrow_downward_rounded : normalized == 'same' ? Icons.remove_rounded : Icons.fiber_new_rounded;
    final color = normalized == 'up' ? const Color(0xff35c76f) : normalized == 'down' ? const Color(0xffff4d5f) : normalized == 'same' ? Colors.white60 : const Color(0xffffb000);
    final label = normalized == 'new' ? 'NEW' : normalized == 'same' ? '—' : '${(movement ?? 0).abs()}';
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8, vertical: compact ? 4 : 5),
      decoration: BoxDecoration(color: Colors.black.withOpacity(.82), borderRadius: BorderRadius.circular(18), border: Border.all(color: color.withOpacity(.45))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text('#$position', style: TextStyle(color: Colors.white, fontSize: compact ? 10 : 12, fontWeight: FontWeight.w900)),
        const SizedBox(width: 4),
        Icon(icon, size: compact ? 12 : 14, color: color),
        if (label.isNotEmpty) ...[const SizedBox(width: 2), Text(label, style: TextStyle(color: color, fontSize: compact ? 9 : 11, fontWeight: FontWeight.w900))],
      ]),
    );
  }
}
