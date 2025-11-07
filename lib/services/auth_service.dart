import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:pa_mobile/data/database_helper.dart';
import 'package:pa_mobile/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final dbHelper = DatabaseHelper();

  /* -------------------------------------------------------------
   * 🔹 PASSWORD ENCRYPTION UTILITY
   * ------------------------------------------------------------- */
  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /* -------------------------------------------------------------
   * 🔹 BASIC REGISTER (VERSI LAMA)
   * ------------------------------------------------------------- */
  Future<bool> register(String username, String email, String password) async {
    final db = await dbHelper.database;
    final normalizedEmail = email.trim().toLowerCase();

    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
    if (existing.isNotEmpty) return false;

    final result = await db.insert('users', {
      'username': username.trim(),
      'email': normalizedEmail,
      'password': hashPassword(password.trim()),
    });

    return result > 0;
  }

  /* -------------------------------------------------------------
   * 🔹 EXTENDED REGISTER (DENGAN FIELD TAMBAHAN)
   * ------------------------------------------------------------- */
  Future<bool> registerExtended({
    required String username,
    required String email,
    required String password,
    String? fullName,
    String? phone,
    String? nationality,
    String? gender,
    String? dob,
    String? photoPath,
  }) async {
    final db = await dbHelper.database;
    final normalizedEmail = email.trim().toLowerCase();

    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
    );
    if (existing.isNotEmpty) return false;

    final hashedPassword = hashPassword(password.trim());

    final result = await db.insert('users', {
      'username': username.trim(),
      'email': normalizedEmail,
      'password': hashedPassword,
      'full_name': fullName,
      'phone': phone,
      'nationality': nationality,
      'gender': gender,
      'dob': dob,
      'photo_path': photoPath,
    });

    return result > 0;
  }

  /* -------------------------------------------------------------
   * 🔹 LOGIN USER
   * ------------------------------------------------------------- */
  Future<User?> loginUser(String email, String password) async {
    final db = await dbHelper.database;
    final normalizedEmail = email.trim().toLowerCase();
    final hashed = hashPassword(password.trim());

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [normalizedEmail, hashed],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final user = User.fromMap(result.first);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userEmail', user.email);
      await prefs.setString('username', user.username);
      await prefs.setInt('userId', user.id ?? 0);

      return user;
    }
    return null;
  }

  /* -------------------------------------------------------------
   * 🔹 LOGOUT USER
   * ------------------------------------------------------------- */
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  /* -------------------------------------------------------------
   * 🔹 SESSION MANAGEMENT
   * ------------------------------------------------------------- */
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  Future<String?> getLoggedInUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }

  Future<int?> getLoggedInUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('userId');
  }

  /* -------------------------------------------------------------
   * 🔹 UPDATE USERNAME + SINKRONISASI SESSION
   * ------------------------------------------------------------- */
  Future<bool> updateUsername(String email, String newUsername) async {
    try {
      // 1️⃣ Update ke database
      final updated = await dbHelper.updateUsernameByEmail(email, newUsername.trim());
      if (updated > 0) {
        // 2️⃣ Update session agar langsung sinkron
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('username', newUsername.trim());
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Error updating username: $e');
      return false;
    }
  }
}
