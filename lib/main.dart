import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'auth/screen/auth_screen.dart';
import 'firebase_options.dart';
import 'home.dart';

void main() async {
  // Ensure the framework is ready
  WidgetsFlutterBinding.ensureInitialized(); 
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }
  
  runApp(const ActiveLifeApp());
}

class ActiveLifeApp extends StatelessWidget {
  const ActiveLifeApp({super.key});

  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthScreen(),
      // home: StreamBuilder<User?>(
      //   // Listens to Firebase Auth state changes
      //   stream: FirebaseAuth.instance.authStateChanges(),
      //   builder: (context, snapshot) {
      //     // If the snapshot has data, the user is logged in
      //     if (snapshot.hasData) {
      //       return const HomeScreen();
      //     }
      //     // Otherwise, show the Auth/Login screen
      //     return const AuthScreen();
      //   },
      // ),
    );
  }
}