import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

class SendOtp {
  const SendOtp(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, void>> call(String phoneNumber) async {
    try {
      // Validate phone number format
      if (!_isValidPhoneNumber(phoneNumber)) {
        return const Left(InvalidPhoneNumberFailure());
      }

      await _repository.sendOtp(phoneNumber);
      return const Right(null);
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  bool _isValidPhoneNumber(String phoneNumber) {
    // Basic phone number validation for Indian numbers
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    return cleaned.length == 10 && cleaned.startsWith(RegExp(r'[6-9]'));
  }
}

