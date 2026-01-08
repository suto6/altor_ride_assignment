import 'package:flutter/material.dart';

class ActivityIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const ActivityIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? Colors.cyanAccent : Colors.white.withOpacity(0.05),
              border: Border.all(
                color: isSelected ? Colors.cyanAccent : Colors.white24,
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isSelected ? Colors.black : Colors.white54,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 8)),
      ],
    );
  }
}