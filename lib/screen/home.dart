import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_activity_recognition/flutter_activity_recognition.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/trip.dart';
import '../services/sycn_service.dart';
import '../widgets/drawer.dart';
import '../widgets/home_widget/activity_status.dart';
import '../widgets/home_widget/detory_panel.dart';
import '../widgets/theme_toggle.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Use this key to control the drawer from a custom button
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Tracking & Stats
  bool _isTracking = false;
  Timer? _timer;
  int _secondsElapsed = 0;
  double _totalDistance = 0.0;
  double _currentSpeed = 0.0;
  String _detectedActivity = "STILL";

  // Map & Theme
  bool _isDarkMode = true;
  final String _darkMapStyle = '''[{"elementType":"geometry","stylers":[{"color":"#242f3e"}]},{"elementType":"labels.text.fill","stylers":[{"color":"#746855"}]},{"elementType":"labels.text.stroke","stylers":[{"color":"#242f3e"}]}]''';

  List<LatLng> _routePoints = [];
  Set<Marker> _markers = {};
  GoogleMapController? _mapController;
  StreamSubscription<Position>? _positionStream;
  StreamSubscription<Activity>? _activityStream;
  Position? _lastPosition;

  final SyncService _syncService = SyncService();

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _initActivityDetection();
  }

  void _requestPermissions() async {
    await [
      Permission.activityRecognition,
      Permission.locationAlways,
      Permission.sensors,
    ].request();
  }

  void _initActivityDetection() {
    _activityStream = FlutterActivityRecognition.instance.activityStream.listen((activity) {
      setState(() {
        _detectedActivity = activity.type.name.toUpperCase().replaceAll('_', ' ');
      });
    });
  }

  void _startTracking() {
    setState(() => _isTracking = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _secondsElapsed++);
    });

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 0,
      ),
    ).listen((Position position) {
      LatLng currentPos = LatLng(position.latitude, position.longitude);

      if (_lastPosition != null && _isTracking) {
        double distanceBetween = Geolocator.distanceBetween(
          _lastPosition!.latitude, _lastPosition!.longitude,
          position.latitude, position.longitude,
        );

        if (distanceBetween > 1.2) {
          setState(() {
            _totalDistance += distanceBetween;
            _routePoints.add(currentPos);
          });
        }
      }

      setState(() {
        _lastPosition = position;
        _currentSpeed = position.speed * 3.6;
        _markers = {
          Marker(
            markerId: const MarkerId("user"),
            position: currentPos,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
          )
        };
      });
      _mapController?.animateCamera(CameraUpdate.newLatLng(currentPos));
    });
  }

  void _pauseTracking() {
    _timer?.cancel();
    _positionStream?.cancel();
    setState(() {
      _isTracking = false;
      _detectedActivity = "STILL";
    });
  }

  void _resetTracking() {
    _pauseTracking();
    setState(() {
      _totalDistance = 0.0;
      _secondsElapsed = 0;
      _routePoints.clear();
      _markers.clear();
      _lastPosition = null;
    });
  }

  void _stopAndSaveTrip() async {
    _pauseTracking();
    final newTrip = Trip(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      distance: _totalDistance,
      duration: _secondsElapsed,
      activity: _detectedActivity,
      timestamp: DateTime.now(),
    );

    await _syncService.saveTripLocally(newTrip);
    _resetTracking();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Trip saved! Syncing to cloud...")),
    );
  }

  @override
  Widget build(BuildContext context) {
    double pace = (_totalDistance > 0) ? (_secondsElapsed / 60) / (_totalDistance / 1000) : 0.0;

    return Scaffold(
      key: _scaffoldKey, // Correct place for the key
      drawer: const MainDrawer(), // Correct place for the drawer
      body: Stack(
        children: [
          // 1. Map Layer
          GoogleMap(
            initialCameraPosition: const CameraPosition(target: LatLng(23.17, 88.59), zoom: 20.0),
            onMapCreated: (c) {
              _mapController = c;
              if (_isDarkMode) _mapController!.setMapStyle(_darkMapStyle);
            },
            myLocationEnabled: true,
            markers: _markers,
            polylines: {
              Polyline(
                polylineId: const PolylineId("path"),
                points: _routePoints,
                color: Colors.cyanAccent,
                width: 8,
                jointType: JointType.round,
              ),
            },
          ),

          // 2. Custom Top UI
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Hamburger Icon to open Drawer
                GestureDetector(
                  onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Colors.black45,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.menu, color: Colors.cyanAccent, size: 28),
                  ),
                ),

                // Theme Toggle and Status
                Row(
                  children: [
                    ThemeToggle(
                        isDarkMode: _isDarkMode,
                        onThemeChanged: (val) {
                          setState(() => _isDarkMode = val);
                          _mapController?.setMapStyle(val ? _darkMapStyle : "[]");
                        }),
                    const SizedBox(width: 10),
                    ActivityStatus(activity: _detectedActivity),
                  ],
                ),
              ],
            ),
          ),

          // 3. Bottom Panel
          Align(
            alignment: Alignment.bottomCenter,
            child: DetoryPanel(
              isTracking: _isTracking,
              currentActivity: _detectedActivity,
              distance: _totalDistance.toStringAsFixed(2),
              duration: "${(_secondsElapsed ~/ 60)}:${(_secondsElapsed % 60).toString().padLeft(2, '0')}",
              speed: "${_currentSpeed.toStringAsFixed(1)} km/h",
              pace: "${pace.toStringAsFixed(1)} m/k",
              onToggle: _isTracking ? _stopAndSaveTrip : _startTracking, // Use save function when stopping
              onReset: _resetTracking,
              onActivityManualSelect: (newActivity) {
                setState(() => _detectedActivity = newActivity);
              },
            ),
          )
        ],
      ),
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