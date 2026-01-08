import 'package:altor_ride_assignment/auth/services/google_auth.dart';
import 'package:altor_ride_assignment/home.dart';
import 'package:altor_ride_assignment/route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../utilis/app_theme.dart';
import '../../utilis/snakebar.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // Use the service instance to keep logic centralized
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async{
    setState(() {
      _isLoading = true;
    });
    try{
      final userCredential = await GoogleSignInService.signInWithGoogle();
      if(!mounted) return;
      if(userCredential!=null){
        if(!mounted) return;
        //navigate to home page
        NavigatoHelper.pushReplacement(context, HomeScreen());
        print('user signed in!! yoho! ${userCredential.user?.displayName}');
      }
    }catch(e){
      if(!mounted) return;
      // if error
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description:"Google Login Failed",
      );
      print("Failed login ${e}");
    } finally{
      if(mounted){
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.directions_run_rounded,
              size: 100,
              color: AppColors.accentColor,
            ),
            const SizedBox(height: 16),
            const Text('ActiveLife', style: AppTextStyles.brandLogo),
            const Text(
              'Your Journey, Refined.',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 80),

            GestureDetector(
              onTap: _signInWithGoogle,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 16,
                ),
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
                      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSJg75LWB1zIJt1VTZO7O68yKciaDSkk3KMdw&s',
                      height: 24,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Sign in with Google',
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
      ),
    );
  }
}
