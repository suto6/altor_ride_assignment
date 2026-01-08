class Trip {
  final String id;
  final double distance;
  final int duration;
  final String activity;
  final DateTime timestamp;
  bool isSynced;

  Trip({
    required this.id,
    required this.distance,
    required this.duration,
    required this.activity,
    required this.timestamp,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'distance': distance,
    'duration': duration,
    'activity': activity,
    'timestamp': timestamp.toIso8601String(),
  };
}