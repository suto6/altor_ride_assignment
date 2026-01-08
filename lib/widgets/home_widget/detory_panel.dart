import 'package:flutter/material.dart';
import 'activity_icon_button.dart';

class DetoryPanel extends StatelessWidget {
  final bool isTracking;
  final String distance, duration, speed, pace, currentActivity;
  final VoidCallback onToggle, onReset;
  final Function(String) onActivityManualSelect;

  const DetoryPanel({
    super.key,
    required this.isTracking,
    required this.distance,
    required this.duration,
    required this.speed,
    required this.pace,
    required this.currentActivity,
    required this.onToggle,
    required this.onReset,
    required this.onActivityManualSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 20, 25, 30),
      decoration: const BoxDecoration(
        color: Color(0xFF1B2631),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // --- NEW: MANUAL ACTIVITY SYMBOLS ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ActivityIconButton(
                icon: Icons.directions_walk, label: "WALK",
                isSelected: currentActivity == "WALKING",
                onTap: () => onActivityManualSelect("WALKING"),
              ),
              ActivityIconButton(
                icon: Icons.directions_run, label: "RUN",
                isSelected: currentActivity == "RUNNING",
                onTap: () => onActivityManualSelect("RUNNING"),
              ),
              ActivityIconButton(
                icon: Icons.directions_bike, label: "CYCLE",
                isSelected: currentActivity == "CYCLING",
                onTap: () => onActivityManualSelect("CYCLING"),
              ),
              ActivityIconButton(
                icon: Icons.directions_car, label: "DRIVE",
                isSelected: currentActivity == "DRIVING",
                onTap: () => onActivityManualSelect("DRIVING"),
              ),
            ],
          ),
          const Divider(color: Colors.white10, height: 30),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("$distance m", style: const TextStyle(color: Colors.white, fontSize: 35, fontWeight: FontWeight.bold)),
                  Text("TIME: $duration", style: const TextStyle(color: Colors.white60)),
                ],
              ),
              Row(
                children: [
                  IconButton(onPressed: onReset, icon: const Icon(Icons.refresh, color: Colors.white54, size: 28)),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: onToggle,
                    child: Container(
                      height: 65, width: 65,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: isTracking ? [Colors.red, Colors.orange] : [Colors.cyanAccent, Colors.blueAccent],
                        ),
                      ),
                      child: Icon(isTracking ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 30),
                    ),
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statItem("SPEED", speed),
              _statItem("PACE", pace),
              _statItem("ACTIVITY", currentActivity),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.cyanAccent, fontSize: 10, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}