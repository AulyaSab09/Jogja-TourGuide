import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user_model.dart';
import '../models/tour_guide_model.dart';
import '../models/guide_review_model.dart';
import '../models/booking_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_database.db');
    return await openDatabase(
      path,
      version: 6, // ⬅️ Naik versi agar kolom user_email & status terbentuk
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE users(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT NOT NULL,
      email TEXT NOT NULL,
      password TEXT NOT NULL,
      full_name TEXT,
      phone TEXT,
      nationality TEXT,
      gender TEXT,
      dob TEXT,
      photo_path TEXT
    )
  ''');

    await db.execute('''
      CREATE TABLE guides(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        age INTEGER,
        languages TEXT,
        description TEXT,
        rating REAL,
        photo TEXT,
        price INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE guide_reviews(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        guide_id INTEGER,
        reviewer_name TEXT,
        rating REAL,
        review_text TEXT,
        review_date TEXT,
        FOREIGN KEY(guide_id) REFERENCES guides(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE bookings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        guide_id INTEGER,
        guide_name TEXT,
        people INTEGER,
        date TEXT,
        time_local TEXT,
        time_zone TEXT,
        total_idr INTEGER,
        user_email TEXT,
        status TEXT DEFAULT 'Ongoing',
        FOREIGN KEY(guide_id) REFERENCES guides(id)
      )
    ''');

    // Seed guides (dengan price)
    await db.insert('guides', {
      'name': 'Ardi Wibowo',
      'age': 28,
      'languages': 'English, Japanese',
      'description': 'Friendly local guide with deep knowledge of Yogyakarta’s culture and temples.',
      'rating': 4.8,
      'photo': 'assets/images/guide1.png',
      'price': 350000,
    });
    await db.insert('guides', {
      'name': 'Rina Kusuma',
      'age': 25,
      'languages': 'English, Korean',
      'description': 'Cheerful and energetic guide who loves introducing local food and art.',
      'rating': 4.9,
      'photo': 'assets/images/guide2.png',
      'price': 400000,
    });
    await db.insert('guides', {
      'name': 'Bambang Santoso',
      'age': 26,
      'languages': 'English, French',
      'description': 'Experienced guide focusing on historical tours and Borobudur temple.',
      'rating': 4.7,
      'photo': 'assets/images/guide3.png',
      'price': 320000,
    });

    await _seedReviews(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Tambah kolom baru kalau versi lama
    if (oldVersion < 5) {
      await db.execute("ALTER TABLE users ADD COLUMN full_name TEXT");
      await db.execute("ALTER TABLE users ADD COLUMN phone TEXT");
      await db.execute("ALTER TABLE users ADD COLUMN nationality TEXT");
      await db.execute("ALTER TABLE users ADD COLUMN gender TEXT");
      await db.execute("ALTER TABLE users ADD COLUMN dob TEXT");
      await db.execute("ALTER TABLE users ADD COLUMN photo_path TEXT");
    }
    if (oldVersion < 6) {
      // ⬅️ Tambahan kolom penting di tabel bookings
      await db.execute("ALTER TABLE bookings ADD COLUMN user_email TEXT");
      await db.execute("ALTER TABLE bookings ADD COLUMN status TEXT DEFAULT 'Ongoing'");
    }
  }

  Future<void> _seedReviews(Database db) async {
    final guides = await db.query('guides');
    for (final g in guides) {
      final gid = g['id'] as int;
      final name = g['name'] as String;

      if (name == 'Ardi Wibowo') {
        await db.insert('guide_reviews', {
          'guide_id': gid,
          'reviewer_name': 'Emily Carter',
          'rating': 5.0,
          'review_text': 'Ardi was amazing! He knew every detail about Borobudur.',
          'review_date': '2025-10-02',
        });
        await db.insert('guide_reviews', {
          'guide_id': gid,
          'reviewer_name': 'Mark Johnson',
          'rating': 4.7,
          'review_text': 'Really fun tour, learned a lot about local temples!',
          'review_date': '2025-10-08',
        });
        await db.insert('guide_reviews', {
          'guide_id': gid,
          'reviewer_name': 'Daniel Evans',
          'rating': 4.8,
          'review_text': 'Loved his storytelling about Javanese culture.',
          'review_date': '2025-10-22',
        });
      } else if (name == 'Rina Kusuma') {
        await db.insert('guide_reviews', {
          'guide_id': gid,
          'reviewer_name': 'Sophia Lee',
          'rating': 4.9,
          'review_text': 'Rina showed us the best food spots!',
          'review_date': '2025-10-04',
        });
        await db.insert('guide_reviews', {
          'guide_id': gid,
          'reviewer_name': 'David Kim',
          'rating': 5.0,
          'review_text': 'Great tour! Loved how she explained Yogyakarta’s culture.',
          'review_date': '2025-10-12',
        });
        await db.insert('guide_reviews', {
          'guide_id': gid,
          'reviewer_name': 'Lucas Meyer',
          'rating': 4.6,
          'review_text': 'Rina is so passionate about art!',
          'review_date': '2025-10-25',
        });
      } else if (name == 'Bambang Santoso') {
        await db.insert('guide_reviews', {
          'guide_id': gid,
          'reviewer_name': 'Olivia Martinez',
          'rating': 4.8,
          'review_text': 'Very informative historical tour.',
          'review_date': '2025-10-06',
        });
        await db.insert('guide_reviews', {
          'guide_id': gid,
          'reviewer_name': 'Ethan Clark',
          'rating': 4.6,
          'review_text': 'Good experience but a bit hot that day 😅',
          'review_date': '2025-10-10',
        });
        await db.insert('guide_reviews', {
          'guide_id': gid,
          'reviewer_name': 'Jason Lee',
          'rating': 4.7,
          'review_text': 'He knows so much history!',
          'review_date': '2025-10-23',
        });
      }
    }
  }

  // USERS
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final result = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (result.isNotEmpty) return User.fromMap(result.first);
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final result = await db.query('users');
    return result.map((e) => User.fromMap(e)).toList();
  }

  Future<int> updateUsernameByEmail(String email, String newUsername) async {
    final db = await database;
    return db.update(
      'users',
      {'username': newUsername.trim()},
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
  }

  // GUIDES
  Future<List<TourGuide>> getAllGuides() async {
    final db = await database;
    final result = await db.query('guides');
    return result.map((e) => TourGuide.fromMap(e)).toList();
  }

  Future<List<GuideReview>> getReviewsByGuideId(int guideId) async {
    final db = await database;
    final result = await db.query(
      'guide_reviews',
      where: 'guide_id = ?',
      whereArgs: [guideId],
      orderBy: 'id DESC',
      limit: 3,
    );
    return result.map((e) => GuideReview.fromMap(e)).toList();
  }

  // BOOKINGS
  Future<int> insertBooking(Booking booking) async {
    final db = await database;
    return await db.insert('bookings', booking.toMap());
  }

  Future<List<Booking>> getAllBookings() async {
    final db = await database;
    final result = await db.query('bookings', orderBy: 'id DESC');
    return result.map((e) => Booking.fromMap(e)).toList();
  }

  Future<List<Booking>> getBookingsByUser(String email) async {
    final db = await database;
    final result = await db.query(
      'bookings',
      where: 'user_email = ?',
      whereArgs: [email],
      orderBy: 'date DESC, id DESC',
    );
    return result.map((e) => Booking.fromMap(e)).toList();
  }

  Future<void> refreshBookingStatuses() async {
    final db = await database;
    final rows = await db.query('bookings', columns: ['id', 'date', 'status']);
    final today = DateTime.now();

    for (final r in rows) {
      final id = r['id'] as int;
      final dateStr = r['date'] as String?;
      if (dateStr == null) continue;

      DateTime? d;
      try {
        final parts = dateStr.split('-').map((e) => int.parse(e)).toList();
        if (parts.length == 3) d = DateTime(parts[0], parts[1], parts[2]);
      } catch (_) {}

      if (d == null) continue;

      final newStatus = d.isBefore(DateTime(today.year, today.month, today.day))
          ? 'Completed'
          : 'Ongoing';

      if (r['status'] != newStatus) {
        await db.update('bookings', {'status': newStatus}, where: 'id=?', whereArgs: [id]);
      }
    }
  }
}
