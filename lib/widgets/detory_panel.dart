import 'package:flutter/material.dart';

class DetoryPanel extends StatelessWidget {
  final bool isTracking;
  final String distance;
  final String duration;
  final String speed;
  final String pace;
  final VoidCallback onToggle;
  final VoidCallback onReset; // New parameter

  const DetoryPanel({
    super.key,
    required this.isTracking,
    required this.distance,
    required this.duration,
    required this.speed,
    required this.pace,
    required this.onToggle,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    double meters = double.tryParse(distance) ?? 0.0;
    String cmDisplay = "${(meters * 100).toStringAsFixed(0)} cm";

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Color(0xFF1B2631),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("$distance m", style: const TextStyle(color: Colors.white, fontSize: 35, fontWeight: FontWeight.bold)),
                  Text(cmDisplay, style: const TextStyle(color: Colors.cyanAccent, fontSize: 12)),
                  Text("TIME: $duration", style: const TextStyle(color: Colors.white60)),
                ],
              ),
              Row(
                children: [
                  // RESET BUTTON
                  IconButton(
                    onPressed: onReset,
                    icon: const Icon(Icons.refresh, color: Colors.white54, size: 30),
                  ),
                  const SizedBox(width: 10),
                  // START/STOP BUTTON
                  GestureDetector(
                    onTap: onToggle,
                    child: Container(
                      height: 70, width: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: isTracking ? [Colors.red, Colors.orange] : [Colors.cyanAccent, Colors.blueAccent],
                        ),
                      ),
                      child: Icon(isTracking ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 35),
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
              _statItem("STATE", isTracking ? "TRACKING" : "PAUSED"),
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