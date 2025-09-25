import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class VerifyOtp {
  const VerifyOtp(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, User>> call(String phoneNumber, String otp) async {
    try {
      // Validate inputs
      if (!_isValidPhoneNumber(phoneNumber)) {
        return const Left(InvalidPhoneNumberFailure());
      }

      if (!_isValidOtp(otp)) {
        return const Left(OtpVerificationFailure(message: 'Invalid OTP format'));
      }

      final user = await _repository.verifyOtp(phoneNumber, otp);
      return Right(user);
    } catch (e) {
      return Left(OtpVerificationFailure(message: e.toString()));
    }
  }

  bool _isValidPhoneNumber(String phoneNumber) {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    return cleaned.length == 10 && cleaned.startsWith(RegExp(r'[6-9]'));
  }

  bool _isValidOtp(String otp) {
    return otp.length == 6 && RegExp(r'^\d{6}$').hasMatch(otp);
  }
}

