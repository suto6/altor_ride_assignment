import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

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
            backgroundImage: NetworkImage("${FirebaseAuth.instance.currentUser!.photoURL ?? Icon(Icons.account_circle_rounded)}"),
          ),
          Text(
            "Name: ${FirebaseAuth.instance.currentUser!.displayName}",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          Text(
            "Email: ${FirebaseAuth.instance.currentUser!.email}",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          )
        ],
      ),
    );
  }
}