import 'package:flutter/material.dart';

class PlayerAvatar extends StatelessWidget {
  final Color color;
  final int avatarIndex;
  final bool isBot;
  final double size;

  const PlayerAvatar({
    super.key,
    required this.color,
    this.avatarIndex = 0,
    this.isBot = false,
    this.size = 44,
  });

  static const List<IconData> avatarIcons = [
    Icons.person_rounded,
    Icons.explore_rounded,
    Icons.rocket_launch_rounded,
    Icons.auto_awesome_rounded,
    Icons.shield_rounded,
    Icons.pets_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final icon = isBot
        ? Icons.smart_toy_rounded
        : avatarIcons[avatarIndex.clamp(0, avatarIcons.length - 1)];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: size * 0.54,
      ),
    );
  }
}
