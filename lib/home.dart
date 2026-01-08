import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_activity_recognition/flutter_activity_recognition.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart'; // Add this package to pubspec
import 'widgets/activity_status.dart';
import 'widgets/detory_panel.dart';
import 'widgets/theme_toggle.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isTracking = false;
  Timer? _timer;
  int _secondsElapsed = 0;
  double _totalDistance = 0.0; 
  double _currentSpeed = 0.0;
  String _detectedActivity = "STILL";

  bool _isDarkMode = true;
  final String _darkMapStyle = '''[{"elementType":"geometry","stylers":[{"color":"#242f3e"}]},{"elementType":"labels.text.fill","stylers":[{"color":"#746855"}]},{"elementType":"labels.text.stroke","stylers":[{"color":"#242f3e"}]}]''';
  
  List<LatLng> _routePoints = [];
  Set<Marker> _markers = {};
  GoogleMapController? _mapController;
  StreamSubscription<Position>? _positionStream;
  Position? _lastPosition;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _initActivityDetection();
  }

  // FORCE PERMISSIONS: This is why it shows "STILL" - it needs physical sensor permission
  void _requestPermissions() async {
    await Permission.activityRecognition.request();
    await Permission.locationAlways.request();
    await Permission.sensors.request();
  }

  void _initActivityDetection() {
    // We use a high-priority listener
    FlutterActivityRecognition.instance.activityStream.listen((activity) {
      print("Activity Detected: ${activity.type.name}"); // Debugging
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
          _totalDistance += distanceBetween;
          _routePoints.add(currentPos);
        }
        _totalDistance += distanceBetween;
        _routePoints.add(currentPos);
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

      _mapController?.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: currentPos, zoom: 20.0),
      ));
    });
  }

  void _pauseTracking() {
    _timer?.cancel();
    _positionStream?.cancel();
    setState(() => _isTracking = false);
    // Data stays in _totalDistance and _secondsElapsed!
  }

  void _resetTracking() {
    _pauseTracking();
    setState(() {
      _totalDistance = 0.0;
      _secondsElapsed = 0;
      _routePoints.clear();
      _markers.clear();
      _detectedActivity = "STILL";
    });
  }

  @override
  Widget build(BuildContext context) {
    double pace = (_totalDistance > 0) ? (_secondsElapsed / 60) / (_totalDistance / 1000) : 0.0;

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(target: LatLng(23.17, 88.59), zoom: 20.0),
            onMapCreated: (c) {
              _mapController = c;
              if (_isDarkMode) _mapController!.setMapStyle(_darkMapStyle);
            },
            myLocationEnabled: true,
            markers: _markers,
            polylines: {
              Polyline(polylineId: const PolylineId("path"), points: _routePoints, color: Colors.cyanAccent, width: 8, jointType: JointType.round),
            },
          ),
          
          // TOP UI SECTION
          Positioned(
            top: 50, left: 20, right: 20,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(backgroundImage: NetworkImage(FirebaseAuth.instance.currentUser?.photoURL ?? '')),
                    // NEW THEME TOGGLE
                    ThemeToggle(
                      isDarkMode: _isDarkMode, 
                      onThemeChanged: (val) {
                        setState(() => _isDarkMode = val);
                        _mapController?.setMapStyle(val ? _darkMapStyle : "[]");
                      }
                    ),
                    ActivityStatus(activity: _detectedActivity),
                  ],
                ),
                const SizedBox(height: 15),
                // NEW MANUAL ACTIVITY PICKER
                ManualActivityPicker(
                  currentStatus: _detectedActivity, 
                  onActivitySelected: (act) => setState(() => _detectedActivity = act),
                ),
              ],
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: DetoryPanel(
              isTracking: _isTracking,
              distance: _totalDistance.toStringAsFixed(2),
              duration: "${(_secondsElapsed ~/ 60)}:${(_secondsElapsed % 60).toString().padLeft(2, '0')}",
              speed: "${_currentSpeed.toStringAsFixed(1)} km/h",
              pace: "${pace.toStringAsFixed(1)} m/k",
              onToggle: _isTracking ? _pauseTracking : _startTracking,
              onReset: _resetTracking,
            ),
          )
        ],
      ),
    );
  }

}