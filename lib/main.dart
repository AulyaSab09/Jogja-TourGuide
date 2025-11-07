import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pa_mobile/screens/home_screen.dart';
import 'package:pa_mobile/screens/login_screen.dart';
import 'package:pa_mobile/services/auth_service.dart';
import 'package:pa_mobile/services/notification_service.dart';
import 'package:permission_handler/permission_handler.dart'; // ⬅️ Tambahan baru

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authService = AuthService();
  final isLoggedIn = await authService.isLoggedIn();
  final username = await authService.getLoggedInUsername();

  await NotificationService.initialize(); // 🔹 Inisialisasi plugin notifikasi

  // 🩵 Android 13+ → minta izin notifikasi via permission_handler
  if (Platform.isAndroid) {
    final status = await Permission.notification.status;
    if (!status.isGranted) {
      await Permission.notification.request();
    }
  }

  runApp(MyApp(
    isLoggedIn: isLoggedIn,
    username: username,
  ));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final String? username;

  const MyApp({super.key, required this.isLoggedIn, this.username});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jogja Tour Guide',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: isLoggedIn
          ? HomeScreen(username: username ?? 'User')
          : const LoginScreen(),
    );
  }
}
