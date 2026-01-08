import 'package:hive_flutter/hive_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/trip.dart';

class SyncService {
  static const String boxName = "offline_trips";

  // 1. Save trip to Hive immediately (Works without Internet)
  Future<void> saveTripLocally(Trip trip) async {
    var box = await Hive.openBox(boxName);
    await box.put(trip.id, trip.toMap());
    print("Trip saved locally!");
    
    // Try to sync right away if online
    syncDataWithCloud();
  }

  // 2. Push unsynced data to Firebase
  Future<void> syncDataWithCloud() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) return; // Stay offline

    var box = await Hive.openBox(boxName);
    if (box.isEmpty) return;

    final firestore = FirebaseFirestore.instance;
    
    for (var key in box.keys) {
      var tripData = box.get(key);
      try {
        await firestore.collection('trips').doc(key).set(tripData);
        await box.delete(key); // Remove from local once uploaded
        print("Trip $key synced to Cloud!");
      } catch (e) {
        print("Sync failed for $key: $e");
      }
    }
  }
}