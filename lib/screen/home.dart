import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_activity_recognition/flutter_activity_recognition.dart';
import 'package:hive/hive.dart';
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
    _initApp();
  }

  // Request permissions and jump to live location immediately
  Future<void> _initApp() async {
    await [
      Permission.activityRecognition,
      Permission.locationWhenInUse,
      Permission.sensors,
    ].request();

    _initActivityDetection();
    
    // Get initial location to move camera to user instantly
    Position position = await Geolocator.getCurrentPosition();
    _updateCameraAndUserMarker(position);
  }

  void _initActivityDetection() {
    _activityStream = FlutterActivityRecognition.instance.activityStream.listen((activity) {
      if (mounted) {
        setState(() {
          _detectedActivity = activity.type.name.toUpperCase().replaceAll('_', ' ');
        });
      }
    });
  }

  void _updateCameraAndUserMarker(Position position) {
    LatLng currentPos = LatLng(position.latitude, position.longitude);
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId("user"),
          position: currentPos,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
        )
      };
    });
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(currentPos, 18.0));
  }

  void _startTracking() {
    setState(() => _isTracking = true);
    
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _secondsElapsed++);
    });

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 1, // Capture movement every 1 meter
      ),
    ).listen((Position position) {
      LatLng currentPos = LatLng(position.latitude, position.longitude);

      if (_isTracking) {
        if (_lastPosition != null) {
          double distanceBetween = Geolocator.distanceBetween(
            _lastPosition!.latitude, _lastPosition!.longitude,
            position.latitude, position.longitude,
          );

          // Threshold for home testing (0.5m)
          if (distanceBetween > 0.5) {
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
      }
    });
  }

  void _pauseTracking() {
    _timer?.cancel();
    _positionStream?.cancel();
    setState(() => _isTracking = false);
  }

  // THIS IS THE SAVE FUNCTION (Triggered by Reset Button)
  void _saveAndReset() async {
  _pauseTracking();
var box = await Hive.openBox("offline_trips");
  if (_totalDistance > 0.1) {
    // Save as a Map so the History Page can read it easily without TypeAdapters
    final Map<String, dynamic> tripData = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'distance': _totalDistance.toStringAsFixed(0),
      'duration': _secondsElapsed,
      'activity': _detectedActivity,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // final box = Hive.box("offline_trips");
    await box.add(tripData); // Saving a simple Map
    
    // Optional: Also sync the Trip object to Firestore
    _syncService.syncDataWithCloud(); 

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Journey Saved to Archive!")),
    );
  } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No movement detected to save.")),
      );
    }

  _resetTracking(); // Clear the UI
}
void _resetTracking() {
  _pauseTracking(); // Stop timers and GPS
  setState(() {
    _totalDistance = 0.0;
    _secondsElapsed = 0;
    _routePoints.clear();
    _markers.clear();
    _lastPosition = null;
    _detectedActivity = "STILL";
  });
}
  @override
  Widget build(BuildContext context) {
    // Current: Meters | Commented: Kilometers
    String displayDistance = (_totalDistance/10).toStringAsFixed(2); 
    // String displayDistance = (_totalDistance / 1000).toStringAsFixed(2); 

    double pace = (_totalDistance > 0) 
        ? (_secondsElapsed / 60) / (_totalDistance / 1000) 
        : 0.0;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const MainDrawer(),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(target: LatLng(0, 0), zoom: 2.0),
            onMapCreated: (c) {
              _mapController = c;
              if (_isDarkMode) _mapController!.setMapStyle(_darkMapStyle);
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            markers: _markers,
            polylines: {
              Polyline(
                polylineId: const PolylineId("path"),
                points: _routePoints,
                color: Colors.cyanAccent,
                width: 6,
                jointType: JointType.round,
              ),
            },
          ),

          // Top UI
          Positioned(
            top: 50, left: 20, right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                    child: const Icon(Icons.menu, color: Colors.cyanAccent, size: 28),
                  ),
                ),
                Row(
                  children: [
                    ThemeToggle(
                      isDarkMode: _isDarkMode,
                      onThemeChanged: (val) {
                        setState(() => _isDarkMode = val);
                        _mapController?.setMapStyle(val ? _darkMapStyle : "[]");
                      }
                    ),
                    const SizedBox(width: 10),
                    ActivityStatus(activity: _detectedActivity),
                  ],
                ),
              ],
            ),
          ),

          // Bottom Panel
          Align(
            alignment: Alignment.bottomCenter,
            child: DetoryPanel(
              isTracking: _isTracking,
              currentActivity: _detectedActivity,
              distance: "$displayDistance ", // Showing in Meters
              duration: "${(_secondsElapsed ~/ 60).toString().padLeft(2, '0')}:${(_secondsElapsed % 60).toString().padLeft(2, '0')}",
              speed: "${_currentSpeed.toStringAsFixed(1)} km/h",
              pace: "${pace.toStringAsFixed(1)} min/km",
              onToggle: _isTracking ? _pauseTracking : _startTracking,
              onReset: _saveAndReset, // Reset now saves the data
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