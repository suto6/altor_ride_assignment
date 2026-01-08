import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../screen/history.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Drawer(
      backgroundColor: const Color(0xFF1B2631),
      child: Column(
        children: [
          // Header with User Profile Info
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF17202A),
              border: Border(bottom: BorderSide(color: Colors.white10)),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.cyanAccent,
              backgroundImage: user?.photoURL != null 
                  ? NetworkImage(user!.photoURL!) 
                  : null,
              child: user?.photoURL == null 
                  ? const Icon(Icons.person, size: 40, color: Colors.black) 
                  : null,
            ),
            accountName: Text(
              user?.displayName ?? "Guest User",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(
              user?.email ?? "",
              style: const TextStyle(color: Colors.white60),
            ),
          ),

          // Navigation Links
          _drawerItem(
            icon: Icons.history,
            text: "Activity History",
            onTap: () {
              Navigator.pop(context); // Close drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
          
          _drawerItem(
            icon: Icons.person_outline,
            text: "Profile Settings",
            onTap: () {
              Navigator.pop(context);
              // Add Profile Page navigation here
            },
          ),

          const Spacer(), // Pushes logout to the bottom
          
          const Divider(color: Colors.white10),
          
          _drawerItem(
            icon: Icons.logout_rounded,
            text: "Logout",
            textColor: Colors.redAccent,
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              // Navigation back to Auth screen is usually handled by the Auth stream in main.dart
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color textColor = Colors.white,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor == Colors.white ? Colors.cyanAccent : textColor),
      title: Text(
        text,
        style: TextStyle(color: textColor, fontSize: 16),
      ),
      onTap: onTap,
    );
  }
}