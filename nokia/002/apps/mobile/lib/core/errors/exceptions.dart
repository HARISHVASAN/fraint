class AppException implements Exception {
  const AppException({
    required this.message,
    this.code,
    this.details,
  });

  final String message;
  final String? code;
  final Map<String, dynamic>? details;

  @override
  String toString() => 'AppException: $message${code != null ? ' (Code: $code)' : ''}';
}

// Authentication Exceptions
class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.code,
    super.details,
  });
}

class InvalidPhoneNumberException extends AuthException {
  const InvalidPhoneNumberException({
    super.message = 'Invalid phone number format',
    super.code = 'INVALID_PHONE',
  });
}

class OtpVerificationException extends AuthException {
  const OtpVerificationException({
    super.message = 'OTP verification failed',
    super.code = 'OTP_VERIFICATION_FAILED',
  });
}

class SessionExpiredException extends AuthException {
  const SessionExpiredException({
    super.message = 'Session expired',
    super.code = 'SESSION_EXPIRED',
  });
}

// Network Exceptions
class NetworkException extends AppException {
  const NetworkException({
    super.message = 'Network connection failed',
    super.code = 'NETWORK_ERROR',
  });
}

class ServerException extends AppException {
  const ServerException({
    super.message = 'Server error occurred',
    super.code = 'SERVER_ERROR',
    super.details,
  });
}

class TimeoutException extends AppException {
  const TimeoutException({
    super.message = 'Request timeout',
    super.code = 'TIMEOUT',
  });
}

// Location Exceptions
class LocationException extends AppException {
  const LocationException({
    required super.message,
    super.code = 'LOCATION_ERROR',
  });
}

class LocationPermissionException extends LocationException {
  const LocationPermissionException({
    super.message = 'Location permission denied',
    super.code = 'LOCATION_PERMISSION_DENIED',
  });
}

class LocationServiceException extends LocationException {
  const LocationServiceException({
    super.message = 'Location services disabled',
    super.code = 'LOCATION_SERVICE_DISABLED',
  });
}

// Payment Exceptions
class PaymentException extends AppException {
  const PaymentException({
    required super.message,
    super.code = 'PAYMENT_ERROR',
  });
}

class PaymentCancelledException extends PaymentException {
  const PaymentCancelledException({
    super.message = 'Payment was cancelled',
    super.code = 'PAYMENT_CANCELLED',
  });
}

class PaymentFailedException extends PaymentException {
  const PaymentFailedException({
    super.message = 'Payment failed',
    super.code = 'PAYMENT_FAILED',
  });
}

// Ride Exceptions
class RideException extends AppException {
  const RideException({
    required super.message,
    super.code = 'RIDE_ERROR',
  });
}

class NoRidesFoundException extends RideException {
  const NoRidesFoundException({
    super.message = 'No rides found in your area',
    super.code = 'NO_RIDES_FOUND',
  });
}

class RideRequestFailedException extends RideException {
  const RideRequestFailedException({
    super.message = 'Failed to request ride',
    super.code = 'RIDE_REQUEST_FAILED',
  });
}

// Notification Exceptions
class NotificationException extends AppException {
  const NotificationException({
    required super.message,
    super.code = 'NOTIFICATION_ERROR',
  });
}

class FcmTokenException extends NotificationException {
  const FcmTokenException({
    super.message = 'Failed to get FCM token',
    super.code = 'FCM_TOKEN_ERROR',
  });
}

