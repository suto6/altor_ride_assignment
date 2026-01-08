import 'package:altor_ride_assignment/route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            backgroundImage: NetworkImage(
              "${FirebaseAuth.instance.currentUser!.photoURL ?? Icon(Icons.account_circle_rounded)}",
            ),
          ),
          Text(
            "Name: ${FirebaseAuth.instance.currentUser!.displayName}",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          Text(
            "Email: ${FirebaseAuth.instance.currentUser!.email}",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          GestureDetector(
            onTap: () {
              NavigatoHelper.push(
                context,
                const GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: LatLng(23.1718985, 88.5982412),
                    zoom: 14, 
                  ),
                ),
              );
            },
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyanAccent.withOpacity(0.5),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.network(
                    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ9PwNfnxpUoZ602tSFvafNV6Dg6gl0ZYkATw&s',
                    height: 24,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Go to map',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
