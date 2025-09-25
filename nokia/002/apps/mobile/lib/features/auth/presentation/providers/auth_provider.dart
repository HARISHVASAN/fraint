import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/send_otp.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/verify_otp.dart';

part 'auth_provider.g.dart';

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  AuthState build() {
    _initializeAuth();
    return const AuthState();
  }

  Future<void> _initializeAuth() async {
    state = state.copyWith(isLoading: true);
    
    final getCurrentUser = ref.read(getCurrentUserProvider);
    final result = await getCurrentUser();
    
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (user) => state = state.copyWith(
        isLoading: false,
        isAuthenticated: user != null,
        user: user,
      ),
    );
  }

  Future<void> sendOtp(String phoneNumber) async {
    state = state.copyWith(isLoading: true, error: null);
    
    final sendOtp = ref.read(sendOtpProvider);
    final result = await sendOtp(phoneNumber);
    
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (_) => state = state.copyWith(isLoading: false),
    );
  }

  Future<void> verifyOtp(String phoneNumber, String otp) async {
    state = state.copyWith(isLoading: true, error: null);
    
    final verifyOtp = ref.read(verifyOtpProvider);
    final result = await verifyOtp(phoneNumber, otp);
    
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (user) => state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: user,
      ),
    );
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, error: null);
    
    final signOut = ref.read(signOutProvider);
    final result = await signOut();
    
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (_) => state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        user: null,
      ),
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Use case providers
@riverpod
SendOtp sendOtp(SendOtpRef ref) {
  return SendOtp(ref.read(authRepositoryProvider));
}

@riverpod
VerifyOtp verifyOtp(VerifyOtpRef ref) {
  return VerifyOtp(ref.read(authRepositoryProvider));
}

@riverpod
GetCurrentUser getCurrentUser(GetCurrentUserRef ref) {
  return GetCurrentUser(ref.read(authRepositoryProvider));
}

@riverpod
SignOut signOut(SignOutRef ref) {
  return SignOut(ref.read(authRepositoryProvider));
}

// Repository provider
@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  return ref.watch(injectionContainerProvider).authRepository;
}
