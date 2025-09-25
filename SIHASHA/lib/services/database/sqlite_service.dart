import 'dart:async';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/patient_model.dart';

class SQLiteService {
  static SQLiteService? _instance;
  static Database? _database;
  static const String _databaseName = 'sihasha_healthcare.db';
  static const int _databaseVersion = 1;

  SQLiteService._internal();
  
  static SQLiteService get instance {
    _instance ??= SQLiteService._internal();
    return _instance!;
  }

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create patients table
    await db.execute('''
      CREATE TABLE patients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        local_id TEXT UNIQUE NOT NULL,
        supabase_id TEXT,
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        gender TEXT NOT NULL,
        mobile TEXT,
        address TEXT NOT NULL DEFAULT '{}',
        family_details TEXT DEFAULT '{}',
        occupation TEXT,
        income_level TEXT,
        education_level TEXT,
        health_details TEXT DEFAULT '{}',
        maternal_child TEXT DEFAULT '{}',
        emergency_contact TEXT DEFAULT '{}',
        created_by TEXT,
        phc_id TEXT,
        sync_status INTEGER DEFAULT 0,
        last_sync_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create sync_queue table
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_id INTEGER NOT NULL,
        operation TEXT NOT NULL,
        data TEXT,
        retry_count INTEGER DEFAULT 0,
        max_retries INTEGER DEFAULT 3,
        created_at TEXT NOT NULL,
        FOREIGN KEY (patient_id) REFERENCES patients (id) ON DELETE CASCADE
      )
    ''');

    // Create sync_log table
    await db.execute('''
      CREATE TABLE sync_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_id INTEGER NOT NULL,
        operation TEXT NOT NULL,
        status TEXT NOT NULL,
        error_message TEXT,
        sync_timestamp TEXT NOT NULL,
        FOREIGN KEY (patient_id) REFERENCES patients (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes
    await db.execute('CREATE INDEX idx_patients_sync_status ON patients(sync_status)');
    await db.execute('CREATE INDEX idx_patients_created_at ON patients(created_at)');
    await db.execute('CREATE INDEX idx_patients_updated_at ON patients(updated_at)');
    await db.execute('CREATE INDEX idx_patients_local_id ON patients(local_id)');
    await db.execute('CREATE INDEX idx_patients_supabase_id ON patients(supabase_id)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here
  }

  // Patient CRUD operations
  Future<int> insertPatient(PatientModel patient) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    
    final patientData = {
      'local_id': patient.id,
      'name': patient.name,
      'age': patient.age,
      'gender': patient.gender,
      'mobile': patient.phoneNumber,
      'address': jsonEncode({
        'village': patient.village,
        'district': patient.district,
        'state': patient.state,
        'pincode': patient.pincode,
      }),
      'family_details': jsonEncode({
        'father_name': patient.fatherName,
        'mother_name': patient.motherName,
        'spouse_name': patient.spouseName,
        'number_of_family_members': patient.numberOfFamilyMembers,
      }),
      'occupation': patient.occupation,
      'income_level': patient.incomeLevel,
      'education_level': patient.educationLevel,
      'health_details': jsonEncode({
        'height': patient.height,
        'weight': patient.weight,
        'blood_group': patient.bloodGroup,
        'existing_diseases': patient.chronicConditions,
        'has_disability': patient.hasDisability,
        'current_medications': patient.currentMedications,
      }),
      'maternal_child': jsonEncode({
        'is_pregnant': patient.isPregnant,
        'has_children': patient.hasChildren,
        'children_immunized': patient.childrenImmunized,
        'immunization_status': patient.immunizationStatus,
      }),
      'emergency_contact': jsonEncode({
        'name': patient.emergencyContactName,
        'phone': patient.emergencyContactNumber,
        'relation': 'Emergency Contact',
      }),
      'created_by': patient.registeredBy,
      'phc_id': 'PHC001', // Default PHC ID
      'sync_status': 0, // Not synced
      'created_at': now,
      'updated_at': now,
    };

    final id = await db.insert('patients', patientData);
    
    // Add to sync queue
    await _addToSyncQueue(id, 'create', patientData);
    
    return id;
  }

  Future<List<PatientModel>> getAllPatients() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('patients');
    
    return maps.map((map) => _mapToPatientModel(map)).toList();
  }

  Future<List<PatientModel>> getPendingSyncPatients() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'patients',
      where: 'sync_status = ?',
      whereArgs: [0],
    );
    
    return maps.map((map) => _mapToPatientModel(map)).toList();
  }

  Future<PatientModel?> getPatientByLocalId(String localId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'patients',
      where: 'local_id = ?',
      whereArgs: [localId],
    );
    
    if (maps.isNotEmpty) {
      return _mapToPatientModel(maps.first);
    }
    return null;
  }

  Future<int> updatePatient(PatientModel patient) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    
    final patientData = {
      'name': patient.name,
      'age': patient.age,
      'gender': patient.gender,
      'mobile': patient.phoneNumber,
      'address': jsonEncode({
        'village': patient.village,
        'district': patient.district,
        'state': patient.state,
        'pincode': patient.pincode,
      }),
      'family_details': jsonEncode({
        'father_name': patient.fatherName,
        'mother_name': patient.motherName,
        'spouse_name': patient.spouseName,
        'number_of_family_members': patient.numberOfFamilyMembers,
      }),
      'occupation': patient.occupation,
      'income_level': patient.incomeLevel,
      'education_level': patient.educationLevel,
      'health_details': jsonEncode({
        'height': patient.height,
        'weight': patient.weight,
        'blood_group': patient.bloodGroup,
        'existing_diseases': patient.chronicConditions,
        'has_disability': patient.hasDisability,
        'current_medications': patient.currentMedications,
      }),
      'maternal_child': jsonEncode({
        'is_pregnant': patient.isPregnant,
        'has_children': patient.hasChildren,
        'children_immunized': patient.childrenImmunized,
        'immunization_status': patient.immunizationStatus,
      }),
      'emergency_contact': jsonEncode({
        'name': patient.emergencyContactName,
        'phone': patient.emergencyContactNumber,
        'relation': 'Emergency Contact',
      }),
      'updated_at': now,
    };

    final result = await db.update(
      'patients',
      patientData,
      where: 'local_id = ?',
      whereArgs: [patient.id],
    );
    
    // Add to sync queue
    await _addToSyncQueue(patient.id.hashCode, 'update', patientData);
    
    return result;
  }

  Future<int> deletePatient(String localId) async {
    final db = await database;
    
    // Add to sync queue before deleting
    await _addToSyncQueue(localId.hashCode, 'delete', null);
    
    return await db.delete(
      'patients',
      where: 'local_id = ?',
      whereArgs: [localId],
    );
  }

  Future<void> markPatientAsSynced(String localId, String supabaseId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    
    await db.update(
      'patients',
      {
        'supabase_id': supabaseId,
        'sync_status': 1, // Synced
        'last_sync_at': now,
      },
      where: 'local_id = ?',
      whereArgs: [localId],
    );
  }

  Future<void> markPatientAsConflict(String localId) async {
    final db = await database;
    
    await db.update(
      'patients',
      {'sync_status': 2}, // Conflict
      where: 'local_id = ?',
      whereArgs: [localId],
    );
  }

  Future<void> markPatientAsError(String localId, String errorMessage) async {
    final db = await database;
    
    await db.update(
      'patients',
      {'sync_status': 3}, // Error
      where: 'local_id = ?',
      whereArgs: [localId],
    );
    
    // Log the error
    await _logSyncError(localId.hashCode, 'sync', 'error', errorMessage);
  }

  // Sync queue operations
  Future<void> _addToSyncQueue(int patientId, String operation, Map<String, dynamic>? data) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    
    await db.insert('sync_queue', {
      'patient_id': patientId,
      'operation': operation,
      'data': data != null ? jsonEncode(data) : null,
      'created_at': now,
    });
  }

  Future<List<Map<String, dynamic>>> getSyncQueue() async {
    final db = await database;
    return await db.query('sync_queue', orderBy: 'created_at ASC');
  }

  Future<void> removeFromSyncQueue(int queueId) async {
    final db = await database;
    await db.delete('sync_queue', where: 'id = ?', whereArgs: [queueId]);
  }

  Future<void> incrementRetryCount(int queueId) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE sync_queue SET retry_count = retry_count + 1 WHERE id = ?',
      [queueId],
    );
  }

  // Sync logging
  Future<void> _logSyncError(int patientId, String operation, String status, String errorMessage) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    
    await db.insert('sync_log', {
      'patient_id': patientId,
      'operation': operation,
      'status': status,
      'error_message': errorMessage,
      'sync_timestamp': now,
    });
  }

  Future<void> logSyncSuccess(int patientId, String operation) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    
    await db.insert('sync_log', {
      'patient_id': patientId,
      'operation': operation,
      'status': 'success',
      'sync_timestamp': now,
    });
  }

  // Helper method to convert database map to PatientModel
  PatientModel _mapToPatientModel(Map<String, dynamic> map) {
    final address = jsonDecode(map['address'] ?? '{}') as Map<String, dynamic>;
    final familyDetails = jsonDecode(map['family_details'] ?? '{}') as Map<String, dynamic>;
    final healthDetails = jsonDecode(map['health_details'] ?? '{}') as Map<String, dynamic>;
    final maternalChild = jsonDecode(map['maternal_child'] ?? '{}') as Map<String, dynamic>;
    final emergencyContact = jsonDecode(map['emergency_contact'] ?? '{}') as Map<String, dynamic>;

    return PatientModel(
      id: map['local_id'],
      name: map['name'],
      age: map['age'],
      gender: map['gender'],
      phoneNumber: map['mobile'],
      village: address['village'] ?? '',
      district: address['district'] ?? '',
      state: address['state'] ?? '',
      pincode: address['pincode'] ?? '',
      fatherName: familyDetails['father_name'] ?? '',
      motherName: familyDetails['mother_name'] ?? '',
      spouseName: familyDetails['spouse_name'] ?? '',
      numberOfFamilyMembers: familyDetails['number_of_family_members'] ?? 0,
      occupation: map['occupation'] ?? '',
      incomeLevel: map['income_level'] ?? '',
      educationLevel: map['education_level'] ?? '',
      height: healthDetails['height']?.toDouble(),
      weight: healthDetails['weight']?.toDouble(),
      bloodGroup: healthDetails['blood_group'] ?? '',
      chronicConditions: List<String>.from(healthDetails['existing_diseases'] ?? []),
      hasDisability: healthDetails['has_disability'] ?? false,
      currentMedications: healthDetails['current_medications'] ?? '',
      isPregnant: maternalChild['is_pregnant'] ?? false,
      hasChildren: maternalChild['has_children'] ?? false,
      childrenImmunized: maternalChild['children_immunized'] ?? false,
      immunizationStatus: maternalChild['immunization_status'] ?? '',
      emergencyContactName: emergencyContact['name'] ?? '',
      emergencyContactNumber: emergencyContact['phone'] ?? '',
      registeredBy: map['created_by'] ?? '',
      syncStatus: map['sync_status']?.toString() ?? '0',
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      aadharNumber: '', // Default empty
      address: '', // Default empty
      allergies: [], // Default empty
      numberOfChildren: maternalChild['number_of_children'] ?? 0,
    );
  }

  // Statistics methods
  Future<int> getTotalPatientsCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM patients');
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getPendingSyncCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM patients WHERE sync_status = 0');
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getPregnantWomenCount() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT COUNT(*) as count FROM patients 
      WHERE json_extract(maternal_child, '\$.is_pregnant') = 1
    ''');
    return result.first['count'] as int? ?? 0;
  }

  Future<int> getChildrenCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM patients WHERE age < 18');
    return result.first['count'] as int? ?? 0;
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
