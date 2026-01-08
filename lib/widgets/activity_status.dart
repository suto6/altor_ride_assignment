import 'package:flutter/material.dart';

class ActivityStatus extends StatelessWidget {
  final String activity;
  const ActivityStatus({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    IconData iconData = Icons.accessibility_new;
    Color iconColor = Colors.cyanAccent;

    if (activity.contains("WALK")) { iconData = Icons.directions_walk; } 
    else if (activity.contains("RUN")) { iconData = Icons.directions_run; }
    else if (activity.contains("BIKE") || activity.contains("VEHICLE")) { iconData = Icons.directions_bike; }
    else { iconData = Icons.person_pin_circle; }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconData, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Text(
            activity,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
        ],
      ),
    );
  }
}