import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sihasha_healthcare/data/models/patient_model.dart';
import 'package:sihasha_healthcare/core/config/supabase_config.dart';
import 'package:uuid/uuid.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;
  final Uuid _uuid = const Uuid();

  // Patient operations
  Future<Map<String, dynamic>> createPatient(PatientModel patient) async {
    try {
      // Ensure we're authenticated or use anonymous access
      if (_client.auth.currentUser == null) {
        // For now, we'll work without authentication
        // In production, you should implement proper authentication
      }
      
      final response = await _client.from(SupabaseConfig.patientsTable).insert({
        'id': _uuid.v4(), // Generate UUID for Supabase
        'local_id': patient.id, // Store local ID for reference
        'name': patient.name,
        'age': patient.age,
        'gender': patient.gender,
        'mobile': patient.phoneNumber,
        'address': {
          'village': patient.village,
          'district': patient.district,
          'state': patient.state,
          'pincode': patient.pincode,
          'full_address': patient.address,
        },
        'family_details': {
          'father_name': patient.fatherName,
          'mother_name': patient.motherName,
          'spouse_name': patient.spouseName,
          'number_of_family_members': patient.numberOfFamilyMembers,
        },
        'occupation': patient.occupation,
        'income_level': patient.incomeLevel,
        'education_level': patient.educationLevel,
        'health_details': {
          'height': patient.height,
          'weight': patient.weight,
          'blood_group': patient.bloodGroup,
          'existing_diseases': patient.chronicConditions,
          'allergies': patient.allergies,
          'has_disability': patient.hasDisability,
          'current_medications': patient.currentMedications,
        },
        'maternal_child': {
          'is_pregnant': patient.isPregnant,
          'has_children': patient.hasChildren,
          'number_of_children': patient.numberOfChildren,
          'children_immunized': patient.childrenImmunized,
          'immunization_status': patient.immunizationStatus,
          'expected_delivery_date': patient.expectedDeliveryDate?.toIso8601String(),
        },
        'emergency_contact': {
          'name': patient.emergencyContactName,
          'phone': patient.emergencyContactNumber,
          'relation': 'Emergency Contact',
        },
        'phc_id': 'PHC001', // Default PHC ID
        'sync_status': 'pending',
        'created_at': patient.createdAt.toIso8601String(),
        'updated_at': patient.updatedAt.toIso8601String(),
      }).select().single();

      return response;
    } catch (e) {
      throw Exception('Failed to create patient in Supabase: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getAllPatients() async {
    try {
      final response = await _client.from(SupabaseConfig.patientsTable).select();
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to get patients from Supabase: $e');
    }
  }

  Future<void> updatePatient(String patientId, PatientModel patient) async {
    try {
      await _client.from(SupabaseConfig.patientsTable).update({
        'name': patient.name,
        'age': patient.age,
        'gender': patient.gender,
        'mobile': patient.phoneNumber,
        'address': {
          'village': patient.village,
          'district': patient.district,
          'state': patient.state,
          'pincode': patient.pincode,
          'full_address': patient.address,
        },
        'family_details': {
          'father_name': patient.fatherName,
          'mother_name': patient.motherName,
          'spouse_name': patient.spouseName,
          'number_of_family_members': patient.numberOfFamilyMembers,
        },
        'occupation': patient.occupation,
        'income_level': patient.incomeLevel,
        'education_level': patient.educationLevel,
        'health_details': {
          'height': patient.height,
          'weight': patient.weight,
          'blood_group': patient.bloodGroup,
          'existing_diseases': patient.chronicConditions,
          'allergies': patient.allergies,
          'has_disability': patient.hasDisability,
          'current_medications': patient.currentMedications,
        },
        'maternal_child': {
          'is_pregnant': patient.isPregnant,
          'has_children': patient.hasChildren,
          'number_of_children': patient.numberOfChildren,
          'children_immunized': patient.childrenImmunized,
          'immunization_status': patient.immunizationStatus,
          'expected_delivery_date': patient.expectedDeliveryDate?.toIso8601String(),
        },
        'emergency_contact': {
          'name': patient.emergencyContactName,
          'phone': patient.emergencyContactNumber,
          'relation': 'Emergency Contact',
        },
        'updated_at': patient.updatedAt.toIso8601String(),
      }).eq('id', patientId);
    } catch (e) {
      throw Exception('Failed to update patient in Supabase: $e');
    }
  }

  Future<void> deletePatient(String patientId) async {
    try {
      await _client.from(SupabaseConfig.patientsTable).delete().eq('id', patientId);
    } catch (e) {
      throw Exception('Failed to delete patient from Supabase: $e');
    }
  }

  // Authentication
  Future<AuthResponse> signUp(String email, String password) async {
    try {
      final AuthResponse res = await _client.auth.signUp(
        email: email,
        password: password,
      );
      return res;
    } catch (e) {
      throw Exception('Failed to sign up: $e');
    }
  }

  Future<AuthResponse> signIn(String email, String password) async {
    try {
      final AuthResponse res = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return res;
    } catch (e) {
      throw Exception('Failed to sign in: $e');
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }

  User? getCurrentUser() {
    return _client.auth.currentUser;
  }
}