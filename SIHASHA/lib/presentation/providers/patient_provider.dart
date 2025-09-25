import 'package:flutter/material.dart';

import '../../data/models/patient_model.dart';
import '../../data/models/medical_record_model.dart';
import '../../data/models/vaccination_model.dart';
import '../../core/constants/app_constants.dart';
import '../../services/database/hive_service.dart';
import '../../services/database/supabase_service.dart';
import '../../services/connectivity_service.dart';

class PatientProvider extends ChangeNotifier {
  List<PatientModel> _patients = [];
  List<MedicalRecordModel> _medicalRecords = [];
  List<VaccinationModel> _vaccinations = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedFilter = 'all';

  // Getters
  List<PatientModel> get patients => _getFilteredPatients();
  List<MedicalRecordModel> get medicalRecords => _medicalRecords;
  List<VaccinationModel> get vaccinations => _vaccinations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedFilter => _selectedFilter;

  // Filtered patients based on search and filter
  List<PatientModel> _getFilteredPatients() {
    List<PatientModel> filtered = _patients;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((patient) =>
          patient.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          patient.phoneNumber.contains(_searchQuery) ||
          patient.village.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          patient.aadharNumber.contains(_searchQuery)).toList();
    }

    // Apply category filter
    switch (_selectedFilter) {
      case 'pregnant':
        filtered = filtered.where((p) => p.isPregnant).toList();
        break;
      case 'children':
        filtered = filtered.where((p) => p.hasChildren).toList();
        break;
      case 'male':
        filtered = filtered.where((p) => p.gender.toLowerCase() == 'male').toList();
        break;
      case 'female':
        filtered = filtered.where((p) => p.gender.toLowerCase() == 'female').toList();
        break;
      case 'overdue_vaccinations':
        // This would require additional logic to check vaccination status
        break;
    }

    return filtered;
  }

  // Initialize and load all data
  Future<void> initialize() async {
    await loadPatients();
    await loadMedicalRecords();
    await loadVaccinations();
  }

  // Load patients
  Future<void> loadPatients() async {
    _setLoading(true);
    try {
      // Check internet connectivity
      final bool isOnline = await ConnectivityService.instance.checkConnectivity();
      
      if (isOnline) {
        // Try to load from Supabase first
        try {
          final supabaseService = SupabaseService();
          final List<Map<String, dynamic>> supabasePatients = await supabaseService.getAllPatients();
          
          // Convert Supabase data to PatientModel
          _patients = supabasePatients.map((data) => PatientModel.fromJson(data)).toList();
          print('✅ Loaded ${_patients.length} patients from Supabase');
        } catch (e) {
          print('❌ Failed to load from Supabase, loading locally: $e');
          // If Supabase fails, load from local storage
          _patients = await HiveService.getAllPatients();
        }
      } else {
        // Load from local storage (offline mode)
        _patients = await HiveService.getAllPatients();
        print('📱 Loaded ${_patients.length} patients from local storage (offline)');
      }
      
      _clearError();
    } catch (e) {
      _setError('Failed to load patients: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load patients by ASHA worker
  Future<void> loadPatientsByASHAWorker(String ashaWorkerId) async {
    _setLoading(true);
    try {
      // Temporarily using empty list until Hive adapters are generated
      // _patients = await HiveService.getPatientsByASHAWorker(ashaWorkerId);
      _patients = []; // Start with empty list
      _clearError();
    } catch (e) {
      _setError('Failed to load patients: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load medical records
  Future<void> loadMedicalRecords() async {
    try {
      // Temporarily using empty list until Hive adapters are generated
      // _medicalRecords = await HiveService.getAllMedicalRecords();
      _medicalRecords = []; // Start with empty list
    } catch (e) {
      _setError('Failed to load medical records: $e');
    }
  }

  // Load medical records by patient
  Future<void> loadMedicalRecordsByPatient(String patientId) async {
    try {
      // Temporarily using empty list until Hive adapters are generated
      // _medicalRecords = await HiveService.getMedicalRecordsByPatient(patientId);
      _medicalRecords = []; // Start with empty list
    } catch (e) {
      _setError('Failed to load medical records: $e');
    }
  }

  // Load vaccinations
  Future<void> loadVaccinations() async {
    try {
      // Temporarily using empty list until Hive adapters are generated
      // _vaccinations = await HiveService.getAllVaccinations();
      _vaccinations = []; // Start with empty list
    } catch (e) {
      _setError('Failed to load vaccinations: $e');
    }
  }

  // Load vaccinations by patient
  Future<void> loadVaccinationsByPatient(String patientId) async {
    try {
      // Temporarily using empty list until Hive adapters are generated
      // _vaccinations = await HiveService.getVaccinationsByPatient(patientId);
      _vaccinations = []; // Start with empty list
    } catch (e) {
      _setError('Failed to load vaccinations: $e');
    }
  }

  // Add new patient
  Future<bool> addPatient(PatientModel patient) async {
    _setLoading(true);
    try {
      // Check internet connectivity
      final bool isOnline = await ConnectivityService.instance.checkConnectivity();
      
      if (isOnline) {
        // Store in Supabase (cloud database)
        try {
          final supabaseService = SupabaseService();
          await supabaseService.createPatient(patient);
          print('✅ Patient stored in Supabase (online)');
          
          // Also store locally for backup
          await HiveService.savePatient(patient);
          print('✅ Patient also stored locally (backup)');
        } catch (e) {
          print('❌ Failed to store in Supabase, storing locally: $e');
          // If Supabase fails, store locally
          await HiveService.savePatient(patient);
        }
      } else {
        // Store in Hive (local database) - offline mode
        await HiveService.savePatient(patient);
        print('📱 Patient stored locally (offline mode)');
      }
      
      _patients.add(patient);
      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to add patient: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update patient
  Future<bool> updatePatient(PatientModel patient) async {
    _setLoading(true);
    try {
      // Temporarily using in-memory storage until Hive adapters are generated
      // await HiveService.savePatient(patient);
      final index = _patients.indexWhere((p) => p.id == patient.id);
      if (index != -1) {
        _patients[index] = patient;
      }
      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update patient: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete patient
  Future<bool> deletePatient(String patientId) async {
    _setLoading(true);
    try {
      // Temporarily using in-memory storage until Hive adapters are generated
      // await HiveService.deletePatient(patientId);
      _patients.removeWhere((p) => p.id == patientId);
      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to delete patient: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Add medical record
  Future<bool> addMedicalRecord(MedicalRecordModel record) async {
    _setLoading(true);
    try {
      // Temporarily using in-memory storage until Hive adapters are generated
      // await HiveService.saveMedicalRecord(record);
      _medicalRecords.add(record);
      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to add medical record: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update medical record
  Future<bool> updateMedicalRecord(MedicalRecordModel record) async {
    _setLoading(true);
    try {
      // Temporarily using in-memory storage until Hive adapters are generated
      // await HiveService.saveMedicalRecord(record);
      final index = _medicalRecords.indexWhere((r) => r.id == record.id);
      if (index != -1) {
        _medicalRecords[index] = record;
      }
      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update medical record: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Add vaccination
  Future<bool> addVaccination(VaccinationModel vaccination) async {
    _setLoading(true);
    try {
      // Temporarily using in-memory storage until Hive adapters are generated
      // await HiveService.saveVaccination(vaccination);
      _vaccinations.add(vaccination);
      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to add vaccination: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update vaccination
  Future<bool> updateVaccination(VaccinationModel vaccination) async {
    _setLoading(true);
    try {
      // Temporarily using in-memory storage until Hive adapters are generated
      // await HiveService.saveVaccination(vaccination);
      final index = _vaccinations.indexWhere((v) => v.id == vaccination.id);
      if (index != -1) {
        _vaccinations[index] = vaccination;
      }
      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update vaccination: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get patient by ID
  PatientModel? getPatientById(String id) {
    try {
      return _patients.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get medical records by patient
  List<MedicalRecordModel> getMedicalRecordsByPatient(String patientId) {
    return _medicalRecords.where((r) => r.patientId == patientId).toList();
  }

  // Get vaccinations by patient
  List<VaccinationModel> getVaccinationsByPatient(String patientId) {
    return _vaccinations.where((v) => v.patientId == patientId).toList();
  }

  // Get due vaccinations
  List<VaccinationModel> getDueVaccinations() {
    return _vaccinations.where((v) => v.isDueSoon).toList();
  }

  // Get overdue vaccinations
  List<VaccinationModel> getOverdueVaccinations() {
    return _vaccinations.where((v) => v.isOverdue).toList();
  }

  // Get emergency records
  List<MedicalRecordModel> getEmergencyRecords() {
    return _medicalRecords.where((r) => r.isEmergency).toList();
  }

  // Search patients
  void searchPatients(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Filter patients
  void filterPatients(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  // Clear search and filters
  void clearFilters() {
    _searchQuery = '';
    _selectedFilter = 'all';
    notifyListeners();
  }

  // Get patient statistics
  Map<String, int> getPatientStats() {
    return {
      'total': _patients.length,
      'pregnant': _patients.where((p) => p.isPregnant).length,
      'children': _patients.where((p) => p.hasChildren).length,
      'male': _patients.where((p) => p.gender.toLowerCase() == 'male').length,
      'female': _patients.where((p) => p.gender.toLowerCase() == 'female').length,
    };
  }

  // Get vaccination statistics
  Map<String, int> getVaccinationStats() {
    return {
      'total': _vaccinations.length,
      'administered': _vaccinations.where((v) => v.isAdministered).length,
      'scheduled': _vaccinations.where((v) => v.isScheduled).length,
      'missed': _vaccinations.where((v) => v.isMissed).length,
      'overdue': _vaccinations.where((v) => v.isOverdue).length,
    };
  }

  // Refresh all data
  Future<void> refresh() async {
    await initialize();
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}


