import 'package:flutter/material.dart';

class ActivityChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;

  const ActivityChip({super.key, required this.icon, required this.label, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? Colors.deepPurpleAccent : Colors.white.withOpacity(0.1),
            border: isActive ? Border.all(color: Colors.cyanAccent, width: 2) : null,
          ),
          child: Icon(icon, color: Colors.white, size: 30),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: isActive ? Colors.cyanAccent : Colors.white70, fontSize: 12)),
      ],
    );
  }
}