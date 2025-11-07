import 'package:flutter/material.dart';
import 'package:pa_mobile/screens/login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/SplashScreen.png',
                  height: 450,
                ),

                const SizedBox(height: 30),

                Text(
                  "Welcome to Jogja Tour Guide!",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber
                  ),
                  // textAlign: TextAlign.center,
                ),

                const SizedBox(height: 10),

                Text(
                  "Start your adventure with us!",
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 10),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: EdgeInsets.symmetric(horizontal: 40,vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: (){
                    Navigator.pushReplacement(
                      context, 
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  }, 
                  child: Text(
                    "Let's Start!",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ) 
                )
              ],
            ),
          ),
        )
      ),
    );
  }
}