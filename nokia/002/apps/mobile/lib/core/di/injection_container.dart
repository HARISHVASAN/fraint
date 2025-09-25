import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';

class InjectionContainer {
  static final InjectionContainer _instance = InjectionContainer._internal();
  factory InjectionContainer() => _instance;
  InjectionContainer._internal();

  // Core dependencies
  late final SupabaseClient _supabaseClient;
  late final FlutterSecureStorage _secureStorage;
  late final SharedPreferences _prefs;

  // Data sources
  late final AuthRemoteDataSource _authRemoteDataSource;
  late final AuthLocalDataSource _authLocalDataSource;

  // Repositories
  late final AuthRepository _authRepository;

  Future<void> init() async {
    // Initialize core dependencies
    _supabaseClient = Supabase.instance.client;
    _secureStorage = const FlutterSecureStorage();
    _prefs = await SharedPreferences.getInstance();

    // Initialize data sources
    _authRemoteDataSource = AuthRemoteDataSourceImpl(_supabaseClient);
    _authLocalDataSource = AuthLocalDataSourceImpl(_secureStorage, _prefs);

    // Initialize repositories
    _authRepository = AuthRepositoryImpl(_authRemoteDataSource, _authLocalDataSource);
  }

  // Getters
  SupabaseClient get supabaseClient => _supabaseClient;
  FlutterSecureStorage get secureStorage => _secureStorage;
  SharedPreferences get prefs => _prefs;
  
  AuthRemoteDataSource get authRemoteDataSource => _authRemoteDataSource;
  AuthLocalDataSource get authLocalDataSource => _authLocalDataSource;
  
  AuthRepository get authRepository => _authRepository;
}
