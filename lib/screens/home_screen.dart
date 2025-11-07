import 'package:flutter/material.dart';
import 'package:pa_mobile/screens/login_screen.dart';
import 'package:pa_mobile/screens/tour_guide_screen.dart';
import 'package:pa_mobile/screens/place_recommendation_screen.dart';
import 'package:pa_mobile/services/auth_service.dart';
import 'package:pa_mobile/services/notification_service.dart'; // 🔔 Tambahkan ini

class HomeScreen extends StatefulWidget {
  final String username;

  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();

    // 🔔 Munculkan notifikasi setiap kali user masuk ke HomeScreen
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await NotificationService.showWelcomeNotificationWithName(widget.username);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🩵 AppBar
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          "Jogja Tour Guide",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              await AuthService().logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          )
        ],
      ),

      // 🌤 Body
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),

            // 🌟 Welcome Text
            Text(
              "Welcome, ${widget.username}!",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 10),

            Text(
              "Where would you like to go today?",
              style: TextStyle(
                fontSize: 17,
                fontStyle: FontStyle.italic,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 30),

            // ---------- CARD 1 : Tour Guide ----------
            _buildFeatureCard(
              imagePath: "assets/images/tourguide.png",
              title: "Find Your Tour Guide",
              description:
                  "Meet friendly local guides ready to show you around Yogyakarta.",
              buttonText: "Explore Tour Guides",
              buttonColor: Colors.blueAccent,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TourGuideScreen()),
                );
              },
            ),

            const SizedBox(height: 25),

            // ---------- CARD 2 : Tourist Places ----------
            _buildFeatureCard(
              imagePath: "assets/images/wisata.png",
              title: "Explore Tourist Attractions",
              description:
                  "Discover popular destinations, cafes, and cultural sites in Yogyakarta.",
              buttonText: "View Tourist Places",
              buttonColor: Colors.green,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PlaceRecommendationScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // 🧩 Reusable Feature Card
  Widget _buildFeatureCard({
    required String imagePath,
    required String title,
    required String description,
    required String buttonText,
    required Color buttonColor,
    required VoidCallback onPressed,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
      shadowColor: Colors.grey.shade300,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 160,
            width: double.infinity,
            child: Image.asset(imagePath, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(fontSize: 15, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                  ),
                  icon: const Icon(Icons.arrow_forward_ios,
                      color: Colors.white, size: 18),
                  label: Text(
                    buttonText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: onPressed,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
