import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screen/auth_screen.dart';
import 'firebase_options.dart';
import 'screen/home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  await Hive.initFlutter();
  // THIS IS THE MISSING LINE
  await Hive.openBox("offline_trips"); 
  
  runApp(const ActiveLifeApp());
}

class ActiveLifeApp extends StatelessWidget {
  const ActiveLifeApp({super.key});

  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // home: AuthScreen(),
      home: StreamBuilder<User?>(
        // Listens to Firebase Auth state changes
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // If the snapshot has data, the user is logged in
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          // Otherwise, show the Auth/Login screen
          return const AuthScreen();
        },
      ),
    );
  }
}