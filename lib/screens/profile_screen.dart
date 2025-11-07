import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/auth_service.dart';
import 'profile_edit_username_screen.dart';
import 'profile_developer_screen.dart';
import 'profile_saran_kesan_screen.dart';
import '../../screens/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? username, email, fullName, nationality, gender, phone, dob, photoPath;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    email = prefs.getString('userEmail');
    final user = await AuthService().dbHelper.getUserByEmail(email ?? '');
    if (user != null && mounted) {
      setState(() {
        username = user.username;
        email = user.email;
        fullName = user.fullName;
        nationality = user.nationality;
        gender = user.gender;
        phone = user.phone;
        dob = user.dob;
        photoPath = user.photoPath;
      });
    }
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF5B8DEF); // biru lembut aesthetic

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: blue,
        elevation: 0,
        title: const Text(
          "My Profile",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: "Logout",
            onPressed: _logout,
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔹 Bagian atas profil
            Container(
              decoration: BoxDecoration(
                color: blue,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Foto
                  CircleAvatar(
                    radius: 45,
                    backgroundImage: (photoPath != null &&
                            File(photoPath!).existsSync())
                        ? FileImage(File(photoPath!))
                        : const AssetImage('assets/images/default_user.png')
                            as ImageProvider,
                  ),
                  const SizedBox(width: 16),
                  // Nama dan email
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName ?? username ?? "User",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email ?? "",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Tombol edit
                  IconButton(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditUsernameScreen(
                            email: email ?? '',
                            currentUsername: username ?? '',
                          ),
                        ),
                      );
                      if (result == true) _loadUserData();
                    },
                    icon: const Icon(Icons.edit, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Biodata User
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoItem("Username", username),
                    _infoItem("Full Name", fullName),
                    _infoItem("Nationality", nationality),
                    _infoItem("Gender", gender),
                    _infoItem("Phone Number", phone),
                    _infoItem("Date of Birth", dob),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),

            // 🔹 Menu Tambahan
            _menuItem(
              icon: Icons.info_outline,
              title: "About Developer",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProfileDeveloperScreen(),
                  ),
                );
              },
            ),
            _menuItem(
              icon: Icons.chat_outlined,
              title: "Saran & Kesan Mata Kuliah",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProfileSaranKesanScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
          Text(value ?? "-",
              style: const TextStyle(color: Colors.black87, fontSize: 15)),
        ],
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF5B8DEF)),
        title: Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
