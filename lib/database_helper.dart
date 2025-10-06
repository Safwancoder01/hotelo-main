import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/material.dart';

class DatabaseHelper {
  // Singleton pattern
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._(); // Private constructor

  static Database? _database;

  // Column names for users table
  static const columnUserId = 'id';
  static const columnUserName = 'name';
  static const columnUserEmail = 'email';
  static const columnUserPassword = 'password';
  static const columnIsLoggedIn = 'is_logged_in';
  static const columnLastLogin = 'last_login';
  static const columnLoginCount = 'login_count';
  static const columnSessionStart = 'session_start';
  static const columnTotalSessionTime = 'total_session_time';

  // Column names for bookings table
  static const columnId = 'id';
  static const columnRoomType = 'room_type';
  static const columnPrice = 'price';
  static const columnCheckInDate = 'check_in_date';
  static const columnCheckOutDate = 'check_out_date';
  static const columnName = 'name';
  static const columnEmail = 'email';
  static const columnNumberOfDays = 'number_of_days';
  static const columnAmount = 'amount';

  // Column names for reviews table
  static const columnReviewId = 'id';
  static const columnReviewName = 'name';
  static const columnReviewComment = 'comment';
  static const columnReviewRating = 'rating';
  static const columnReviewDate = 'date';

  // Column names for services table
  static const columnServiceId = 'id';
  static const columnServiceType = 'type';
  static const columnServiceStatus = 'status';
  static const columnServiceTime = 'time';
  static const columnServiceDescription = 'description';

  // Column names for admin table
  static const columnAdminId = 'id';
  static const columnAdminEmail = 'email';
  static const columnAdminPassword = 'password';

  // Get the database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    await _insertSampleData(_database!); // Insert sample data after initialization
    return _database!;
  }

  // Initialize the database
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'hotel_database.db');
    
    // Delete existing database for testing purposes
    await deleteDatabase(path);
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Create the tables when the database is created
  Future<void> _onCreate(Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE users (
        $columnUserId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnUserName TEXT,
        $columnUserEmail TEXT UNIQUE,
        $columnUserPassword TEXT,
        $columnIsLoggedIn INTEGER DEFAULT 0,
        $columnLastLogin TEXT,
        $columnLoginCount INTEGER DEFAULT 0,
        $columnSessionStart TEXT,
        $columnTotalSessionTime INTEGER DEFAULT 0
      )
    ''');

    // Create admin table
    await db.execute('''
      CREATE TABLE admin (
        $columnAdminId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnAdminEmail TEXT UNIQUE,
        $columnAdminPassword TEXT
      )
    ''');

    // Create bookings table
    await db.execute('''
      CREATE TABLE bookings (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnRoomType TEXT,
        $columnPrice TEXT,
        $columnCheckInDate TEXT,
        $columnCheckOutDate TEXT,
        $columnName TEXT,
        $columnEmail TEXT,
        $columnNumberOfDays INTEGER,
        $columnAmount TEXT
      )
    ''');

    // Create reviews table
    await db.execute('''
      CREATE TABLE reviews (
        $columnReviewId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnReviewName TEXT NOT NULL,
        $columnReviewComment TEXT NOT NULL,
        $columnReviewRating INTEGER NOT NULL,
        $columnReviewDate TEXT NOT NULL
      )
    ''');

    // Create services table
    await db.execute('''
      CREATE TABLE services (
        $columnServiceId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnServiceType TEXT NOT NULL,
        $columnServiceStatus TEXT NOT NULL,
        $columnServiceTime TEXT NOT NULL,
        $columnServiceDescription TEXT NOT NULL
      )
    ''');
  }

  Future<void> _insertSampleData(Database db) async {
    // Insert admin credentials (these will be permanent)
    await db.insert('admin', {
      columnAdminEmail: 'safwankhot3@gmail.com', // Your email
      columnAdminPassword: 'admin123', // You can change this password
    });

    // Insert sample reviews
    await db.insert('reviews', {
      columnReviewName: 'John Doe',
      columnReviewComment: 'Excellent service and beautiful rooms!',
      columnReviewRating: 5,
      columnReviewDate: DateTime.now().subtract(Duration(days: 1)).toIso8601String(),
    });

    await db.insert('reviews', {
      columnReviewName: 'Sarah Smith',
      columnReviewComment: 'Great experience, room service was amazing.',
      columnReviewRating: 4,
      columnReviewDate: DateTime.now().subtract(Duration(days: 2)).toIso8601String(),
    });

    // Insert sample services
    await db.insert('services', {
      columnServiceType: 'Room Cleaning',
      columnServiceStatus: 'active',
      columnServiceTime: '10:00 AM',
      columnServiceDescription: 'Daily room cleaning service',
    });

    await db.insert('services', {
      columnServiceType: 'Spa Treatment',
      columnServiceStatus: 'pending',
      columnServiceTime: '2:00 PM',
      columnServiceDescription: 'Full body massage',
    });

    // Insert sample bookings
    await db.insert('bookings', {
      columnRoomType: 'Deluxe',
      columnPrice: '200',
      columnCheckInDate: DateTime.now().toIso8601String(),
      columnCheckOutDate: DateTime.now().add(Duration(days: 2)).toIso8601String(),
      columnName: 'Mike Johnson',
      columnEmail: 'mike@example.com',
      columnNumberOfDays: 2,
      columnAmount: '400',
    });
  }

  // Insert a service request into the database
  Future<int> insertServiceRequest({
    required String service,
    required String description,
    required String contact,
  }) async {
    try {
      final db = await database;
      return await db.insert('service_requests', {
        'service': service,
        'description': description,
        'contact': contact,
      });
    } catch (e) {
      print("Error inserting service request: $e");
      return -1;
    }
  }

  // Insert a review into the database
  Future<int> insertReview({
    required String name,
    required String roomType,
    required String reviewText,
    required int rating,
  }) async {
    final db = await database;
    return await db.insert('reviews', {
      columnReviewName: name,
      columnReviewComment: reviewText,
      columnReviewRating: rating,
      columnReviewDate: DateTime.now().toIso8601String(),
    });
  }

  // Insert a user into the database
  Future<int> insertUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await database;
    Map<String, dynamic> user = {
      columnUserName: name,
      columnUserEmail: email,
      columnUserPassword: password,
    };
    return await db.insert('users', user);
  }

  // Validate a user in the database
  Future<bool> validateUser(String email, String password) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'users',
      where: '$columnUserEmail = ? AND $columnUserPassword = ?',
      whereArgs: [email, password],
    );
    
    if (result.isNotEmpty) {
      // Update login status when user successfully logs in
      await updateLoginStatus(email, true);
      return true;
    }
    return false;
  }

  // Insert a booking into the database
  Future<int> insertBooking({
    required String roomType,
    required String price,
    required DateTime checkIn,
    required DateTime checkOut,
    required String name,
    required String email,
    required int numberOfDays,
    required String amount,
  }) async {
    final db = await database;
    Map<String, dynamic> booking = {
      columnRoomType: roomType,
      columnPrice: price,
      columnCheckInDate: checkIn.toIso8601String(),
      columnCheckOutDate: checkOut.toIso8601String(),
      columnName: name,
      columnEmail: email,
      columnNumberOfDays: numberOfDays,
      columnAmount: amount,
    };
    return await db.insert('bookings', booking);
  }

  // Get all bookings from the database
  Future<List<Map<String, dynamic>>> getAllBookings() async {
    final db = await database;
    return await db.query('bookings');
  }

  // Get a single booking by its ID
  Future<Map<String, dynamic>?> getBookingById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'bookings',
      where: '$columnId = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) {
      return null;
    } else {
      return result.first;
    }
  }

  // Delete a booking by its ID
  Future<int> deleteBooking(int id) async {
    final db = await database;
    return await db.delete(
      'bookings',
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  // Update a booking
  Future<int> updateBooking({
    required int id,
    required String roomType,
    required String price,
    required DateTime checkIn,
    required DateTime checkOut,
    required String name,
    required String email,
    required int numberOfDays,
    required String amount,
  }) async {
    final db = await database;
    Map<String, dynamic> updatedBooking = {
      columnRoomType: roomType,
      columnPrice: price,
      columnCheckInDate: checkIn.toIso8601String(),
      columnCheckOutDate: checkOut.toIso8601String(),
      columnName: name,
      columnEmail: email,
      columnNumberOfDays: numberOfDays,
      columnAmount: amount,
    };
    return await db.update(
      'bookings',
      updatedBooking,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getReviews() async {
    final db = await database;
    return await db.query(
      'reviews',
      orderBy: '$columnReviewDate DESC',
      limit: 5,
    );
  }

  Future<List<Map<String, dynamic>>> getServices() async {
    final db = await database;
    return await db.query(
      'services',
      where: '$columnServiceStatus != ?',
      whereArgs: ['completed'],
      orderBy: '$columnServiceTime ASC',
    );
  }

  Future<int> getTotalBookings() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM bookings');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getActiveServicesCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM services WHERE $columnServiceStatus = ?',
      ['active'],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getTotalReviews() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM reviews');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getSpecialRequestsCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM services WHERE $columnServiceType = ?',
      ['special'],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> insertService({
    required String service,
    required String status,
    required String time,
    required String description,
  }) async {
    final db = await database;
    return await db.insert('services', {
      columnServiceType: service,
      columnServiceStatus: status,
      columnServiceTime: time,
      columnServiceDescription: description,
    });
  }

  // Validate admin credentials
  Future<bool> validateAdmin(String email, String password) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'admin',
      where: '$columnAdminEmail = ? AND $columnAdminPassword = ?',
      whereArgs: [email, password],
    );
    return result.isNotEmpty;
  }

  // Get all users (only accessible to admin)
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('users');
  }

  // Get user by email
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'users',
      where: '$columnUserEmail = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty ? result.first : null;
  }

  // Update user login status with enhanced tracking
  Future<void> updateLoginStatus(String email, bool isLoggedIn) async {
    final db = await database;
    final now = DateTime.now();
    
    if (isLoggedIn) {
      // User is logging in
      await db.rawUpdate('''
        UPDATE users 
        SET $columnIsLoggedIn = 1,
            $columnLastLogin = ?,
            $columnLoginCount = $columnLoginCount + 1,
            $columnSessionStart = ?
        WHERE $columnUserEmail = ?
      ''', [now.toIso8601String(), now.toIso8601String(), email]);
    } else {
      // User is logging out
      final user = await getUserByEmail(email);
      if (user != null && user[columnSessionStart] != null) {
        final sessionStart = DateTime.parse(user[columnSessionStart]);
        final sessionDuration = now.difference(sessionStart).inSeconds;
        
        await db.rawUpdate('''
          UPDATE users 
          SET $columnIsLoggedIn = 0,
              $columnSessionStart = NULL,
              $columnTotalSessionTime = $columnTotalSessionTime + ?
          WHERE $columnUserEmail = ?
        ''', [sessionDuration, email]);
      }
    }
  }

  // Get user session statistics
  Future<Map<String, dynamic>> getUserSessionStats(String email) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'users',
      where: '$columnUserEmail = ?',
      whereArgs: [email],
    );
    
    if (result.isEmpty) return {};
    
    final user = result.first;
    final totalHours = (user[columnTotalSessionTime] ?? 0) / 3600;
    
    return {
      'loginCount': user[columnLoginCount] ?? 0,
      'totalSessionTime': totalHours,
      'currentSessionStart': user[columnSessionStart],
      'lastLogin': user[columnLastLogin],
    };
  }

  // Get logged in users
  Future<List<Map<String, dynamic>>> getLoggedInUsers() async {
    final db = await database;
    return await db.query(
      'users',
      where: '$columnIsLoggedIn = ?',
      whereArgs: [1],
    );
  }

  // Logout user
  Future<void> logoutUser(String email) async {
    await updateLoginStatus(email, false);
  }
}