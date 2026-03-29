import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/patient_model.dart';
import '../models/appointment_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('doctor_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // Tables create karo
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        specialization TEXT,
        phone TEXT,
        hospital TEXT,
        experience INTEGER DEFAULT 0,
        rating REAL DEFAULT 4.5,
        profileImage TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE patients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        doctorId INTEGER NOT NULL,
        name TEXT NOT NULL,
        age INTEGER, gender TEXT, phone TEXT, email TEXT,
        bloodGroup TEXT, disease TEXT, notes TEXT,
        profileImage TEXT, createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patientId INTEGER NOT NULL,
        doctorId INTEGER NOT NULL,
        patientName TEXT NOT NULL,
        date TEXT NOT NULL, time TEXT NOT NULL,
        duration INTEGER DEFAULT 30,
        type TEXT DEFAULT 'Consultation',
        status TEXT DEFAULT 'Pending',
        notes TEXT, createdAt TEXT NOT NULL
      )
    ''');
  }

  // ===== USER OPERATIONS =====
  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> loginUser(String email, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (maps.isNotEmpty) return UserModel.fromMap(maps.first);
    return null;
  }

  Future<bool> emailExists(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return maps.isNotEmpty;
  }

  Future<int> updateUser(UserModel user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return UserModel.fromMap(maps.first);
    return null;
  }

  // ===== PATIENT OPERATIONS =====
  Future<int> insertPatient(PatientModel patient) async {
    final db = await database;
    return await db.insert('patients', patient.toMap());
  }

  Future<List<PatientModel>> getPatientsByDoctor(int doctorId) async {
    final db = await database;
    final maps = await db.query(
      'patients',
      where: 'doctorId = ?',
      whereArgs: [doctorId],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => PatientModel.fromMap(m)).toList();
  }

  Future<int> updatePatient(PatientModel patient) async {
    final db = await database;
    return await db.update(
      'patients',
      patient.toMap(),
      where: 'id = ?',
      whereArgs: [patient.id],
    );
  }

  Future<int> deletePatient(int id) async {
    final db = await database;
    // Patient delete karte waqt uski appointments bhi delete hogi
    await db.delete('appointments', where: 'patientId = ?', whereArgs: [id]);
    return await db.delete('patients', where: 'id = ?', whereArgs: [id]);
  }

  Future<PatientModel?> getPatientById(int id) async {
    final db = await database;
    final maps = await db.query('patients', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return PatientModel.fromMap(maps.first);
    return null;
  }

  // ===== APPOINTMENT OPERATIONS =====
  Future<int> insertAppointment(AppointmentModel appt) async {
    final db = await database;
    return await db.insert('appointments', appt.toMap());
  }

  Future<List<AppointmentModel>> getAppointmentsByDoctor(int doctorId) async {
    final db = await database;
    final maps = await db.query(
      'appointments',
      where: 'doctorId = ?',
      whereArgs: [doctorId],
      orderBy: 'date ASC, time ASC',
    );
    return maps.map((m) => AppointmentModel.fromMap(m)).toList();
  }

  Future<List<AppointmentModel>> getPendingAppointments(int doctorId) async {
    final db = await database;
    final maps = await db.query(
      'appointments',
      where: 'doctorId = ? AND status = ?',
      whereArgs: [doctorId, 'Pending'],
      orderBy: 'date ASC',
    );
    return maps.map((m) => AppointmentModel.fromMap(m)).toList();
  }

  Future<List<AppointmentModel>> getTodayAppointments(int doctorId) async {
    final db = await database;
    final today = DateTime.now().toString().substring(0, 10);
    final maps = await db.query(
      'appointments',
      where: 'doctorId = ? AND date = ?',
      whereArgs: [doctorId, today],
      orderBy: 'time ASC',
    );
    return maps.map((m) => AppointmentModel.fromMap(m)).toList();
  }

  Future<int> updateAppointmentStatus(int id, String status) async {
    final db = await database;
    return await db.update(
      'appointments',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateAppointment(AppointmentModel appt) async {
    final db = await database;
    return await db.update(
      'appointments',
      appt.toMap(),
      where: 'id = ?',
      whereArgs: [appt.id],
    );
  }

  Future<int> deleteAppointment(int id) async {
    final db = await database;
    return await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }
}
