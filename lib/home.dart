import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_activity_recognition/flutter_activity_recognition.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- Tracking State ---
  bool _isTracking = false;
  Timer? _timer;
  int _secondsElapsed = 0;
  double _totalDistance = 0.0; // in meters
  double _currentSpeed = 0.0; // in km/h
  String _detectedActivity = "STATIONARY";
  
  // --- Map & Location State ---
  List<LatLng> _routePoints = [];
  Position? _lastPosition;
  GoogleMapController? _mapController;
  StreamSubscription<Position>? _positionStream;
  StreamSubscription<Activity>? _activityStream;

  @override
  void initState() {
    super.initState();
    _initActivityDetection();
  }

  // Requirement: Smart Detection (Automated Vibe Check)
  void _initActivityDetection() {
    _activityStream = FlutterActivityRecognition.instance.activityStream.listen((activity) {
      setState(() {
        _detectedActivity = activity.type.name.toUpperCase();
      });
    });
  }

  // Requirement: State Awareness (Capture Events)
  void _toggleTracking() async {
    if (_isTracking) {
      _stopTracking();
    } else {
      bool permission = await _handleLocationPermission();
      if (permission) _startTracking();
    }
  }


  Future<bool> _handleLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always || permission == LocationPermission.whileInUse;
  }

  void _startTracking() {
    setState(() {
      _isTracking = true;
      _totalDistance = 0.0;
      _secondsElapsed = 0;
      _routePoints.clear();
    });

    // 1. Start Clock
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsElapsed++);
    });

    // 2. Start Live GPS Stream (Live Stats & Route)
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, // Update every 5 meters
      ),
    ).listen((Position position) {
      if (_lastPosition != null) {
        double distance = Geolocator.distanceBetween(
          _lastPosition!.latitude, _lastPosition!.longitude,
          position.latitude, position.longitude,
        );
        _totalDistance += distance;
      }
      
      setState(() {
        _lastPosition = position;
        _currentSpeed = position.speed * 3.6; // Convert m/s to km/h
        _routePoints.add(LatLng(position.latitude, position.longitude));
      });

      // Move camera with user
      _mapController?.animateCamera(CameraUpdate.newLatLng(LatLng(position.latitude, position.longitude)));
    });
  }

  void _stopTracking() {
    _timer?.cancel();
    _positionStream?.cancel();
    setState(() => _isTracking = false);
    // TODO: Sync to Firebase/Hive here for "Don't Lose My Data"
  }

  String _formatTime(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$mins:$secs";
  }

  @override
  Widget build(BuildContext context) {
    double pace = (_totalDistance > 0) ? (_secondsElapsed / 60) / (_totalDistance / 1000) : 0.0;

    return Scaffold(
      body: Stack(
        children: [
          // A. THE MAP (Full Screen)
          GoogleMap(
            initialCameraPosition: const CameraPosition(target: LatLng(23.17, 88.59), zoom: 15),
            onMapCreated: (c) => _mapController = c,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            polylines: {
              Polyline(
                polylineId: const PolylineId("track"),
                points: _routePoints,
                color: Colors.cyanAccent,
                width: 6,
              ),
            },
          ),

          // B. TOP SECTION (Profile & Activity Detection)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(backgroundImage: NetworkImage(FirebaseAuth.instance.currentUser?.photoURL ?? '')),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      const Icon(Icons.bolt, color: Colors.cyanAccent, size: 18),
                      Text(" $_detectedActivity", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // C. THE "DETORY" PANEL (Stats & Start Button)
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 320,
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
              decoration: const BoxDecoration(
                color: Color(0xFF1B2631),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("${(_totalDistance / 1000).toStringAsFixed(2)} KM", 
                            style: const TextStyle(color: Colors.white, fontSize: 35, fontWeight: FontWeight.bold)),
                          Text("DURATION: ${_formatTime(_secondsElapsed)}", style: const TextStyle(color: Colors.white60)),
                        ],
                      ),
                      GestureDetector(
                        onTap: _toggleTracking,
                        child: Container(
                          height: 80, width: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isTracking ? Colors.redAccent : Colors.deepPurpleAccent,
                            boxShadow: [BoxShadow(color: Colors.cyanAccent.withOpacity(0.4), blurRadius: 15)],
                          ),
                          child: Center(child: Text(_isTracking ? "STOP" : "START", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statItem("SPEED", "${_currentSpeed.toStringAsFixed(1)} km/h"),
                      _statItem("PACE", "${pace.toStringAsFixed(2)} min/km"),
                      _statItem("AVG TIME", "${(_secondsElapsed ~/ 60)} m"),
                    ],
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.cyanAccent, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _positionStream?.cancel();
    _activityStream?.cancel();
    super.dispose();
  }
}