import 'package:flutter/material.dart';

class ReactionBar extends StatelessWidget {
  const ReactionBar({
    super.key,
    required this.actions,
    required this.trailing,
  });

  final List<Widget> actions;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 14,
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 14,
            children: actions,
          ),
        ),
        trailing,
      ],
    );
  }
}
