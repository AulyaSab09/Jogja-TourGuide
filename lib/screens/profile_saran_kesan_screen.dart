import 'package:flutter/material.dart';

class ProfileSaranKesanScreen extends StatelessWidget {
  const ProfileSaranKesanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const blueLight = Color(0xFFBFD7FF);
    const blueDark = Color(0xFF5B8DEF);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Saran & Kesan",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: blueDark,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [blueLight, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Mata Kuliah Pemrograman Aplikasi Mobile",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: blueDark,
                ),
              ),
              const SizedBox(height: 20),

              // 🌿 Card 1 - KESAN
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Kesan",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: blueDark,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Saya merasa banyak belajar mengenai pengembangan aplikasi mobile dengan Flutter. "
                        "Mata kuliah ini sangat menantang tetapi menyenangkan, terutama karena langsung bisa melihat hasilnya di emulator. "
                        "Selain itu, pembelajaran Flutter ini juga membantu saya memahami bagaimana sebuah aplikasi modern dibangun dari sisi desain dan logika.",
                        textAlign: TextAlign.justify,
                        style: TextStyle(fontSize: 15, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 🌿 Card 2 - PESAN
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Pesan",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: blueDark,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Semoga ke depannya pembelajaran bisa lebih banyak praktik dan contoh real project "
                        "agar mahasiswa bisa langsung terbiasa dengan implementasi di dunia kerja. "
                        "Selain itu, mungkin juga dapat diberikan lebih banyak tantangan yang membuat mahasiswa berpikir kritis dan kreatif.",
                        textAlign: TextAlign.justify,
                        style: TextStyle(fontSize: 15, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // 🌸 Footer kecil
              Center(
                child: Text(
                  "✨ Terima kasih untuk pengalaman belajar yang berkesan ✨",
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    fontSize: 13,
                    color: Colors.grey.shade600,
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
