import 'package:flutter/material.dart';

class ProfileDeveloperScreen extends StatelessWidget {
  const ProfileDeveloperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF5B8DEF);

    return Scaffold(
      appBar: AppBar(
        title: const Text("About Developer"),
        backgroundColor: blue,
      ),
      backgroundColor: const Color(0xFFF8FAFF),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Foto developer
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: Image.asset(
                  'assets/images/sabrina.jpeg', // 🔹 ganti sesuai nama file kamu
                  height: 120,
                  width: 120,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Sabrina Nurul Aulya",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: blue,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Information System | SI-D",
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _infoRow("Full Name", "Sabrina Nurul Aulya"),
                      _infoRow("NIM", "124230045"),
                      _infoRow("Class", "SI-D"),
                      _infoRow("Email", "nurulaulyasabrina@gmail.com"),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _infoRow extends StatelessWidget {
  final String title;
  final String value;
  const _infoRow(this.title, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          Text(value,
              style:
                  const TextStyle(fontSize: 15, color: Colors.black87)),
        ],
      ),
    );
  }
}
