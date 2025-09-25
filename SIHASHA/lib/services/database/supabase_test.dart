import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sihasha_healthcare/core/config/supabase_config.dart';

class SupabaseTest {
  static Future<void> testConnection() async {
    try {
      final client = Supabase.instance.client;
      
      // Test basic connection
      print('🔍 Testing Supabase connection...');
      
      // Try to get the current user (should work even without auth)
      final response = await client.from('patients').select().limit(1);
      print('✅ Supabase connection successful!');
      print('📊 Response: $response');
      
    } catch (e) {
      print('❌ Supabase connection failed: $e');
      
      // If table doesn't exist, let's create it
      if (e.toString().contains('relation "patients" does not exist')) {
        print('📝 Creating patients table...');
        await _createPatientsTable();
      }
    }
  }
  
  static Future<void> _createPatientsTable() async {
    try {
      final client = Supabase.instance.client;
      
      // Create the patients table using SQL
      await client.rpc('exec_sql', params: {
        'sql': '''
          CREATE TABLE IF NOT EXISTS patients (
            id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
            name TEXT NOT NULL,
            age INTEGER NOT NULL,
            gender TEXT NOT NULL,
            mobile TEXT,
            address JSONB,
            occupation TEXT,
            income TEXT,
            health JSONB,
            maternal_child JSONB,
            emergency_contact TEXT,
            created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
            updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
            sync_status INTEGER DEFAULT 0,
            asha_worker_id UUID
          );
        '''
      });
      
      print('✅ Patients table created successfully!');
      
    } catch (e) {
      print('❌ Failed to create patients table: $e');
      print('💡 Please create the table manually in Supabase dashboard');
    }
  }
}



