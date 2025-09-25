import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure({
    required this.message,
    this.code,
    this.details,
  });

  final String message;
  final String? code;
  final Map<String, dynamic>? details;

  @override
  List<Object?> get props => [message, code, details];
}

// Authentication Failures
class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    super.code,
    super.details,
  });
}

class InvalidPhoneNumberFailure extends AuthFailure {
  const InvalidPhoneNumberFailure({
    super.message = 'Invalid phone number format',
    super.code = 'INVALID_PHONE',
  });
}

class OtpVerificationFailure extends AuthFailure {
  const OtpVerificationFailure({
    super.message = 'OTP verification failed',
    super.code = 'OTP_VERIFICATION_FAILED',
  });
}

class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure({
    super.message = 'Session expired. Please login again',
    super.code = 'SESSION_EXPIRED',
  });
}

// Network Failures
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Network connection failed',
    super.code = 'NETWORK_ERROR',
  });
}

class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'Server error occurred',
    super.code = 'SERVER_ERROR',
    super.details,
  });
}

class TimeoutFailure extends Failure {
  const TimeoutFailure({
    super.message = 'Request timeout',
    super.code = 'TIMEOUT',
  });
}

// Location Failures
class LocationFailure extends Failure {
  const LocationFailure({
    required super.message,
    super.code = 'LOCATION_ERROR',
  });
}

class LocationPermissionFailure extends LocationFailure {
  const LocationPermissionFailure({
    super.message = 'Location permission denied',
    super.code = 'LOCATION_PERMISSION_DENIED',
  });
}

class LocationServiceFailure extends LocationFailure {
  const LocationServiceFailure({
    super.message = 'Location services disabled',
    super.code = 'LOCATION_SERVICE_DISABLED',
  });
}

// Payment Failures
class PaymentFailure extends Failure {
  const PaymentFailure({
    required super.message,
    super.code = 'PAYMENT_ERROR',
  });
}

class PaymentCancelledFailure extends PaymentFailure {
  const PaymentCancelledFailure({
    super.message = 'Payment was cancelled',
    super.code = 'PAYMENT_CANCELLED',
  });
}

class PaymentFailedFailure extends PaymentFailure {
  const PaymentFailedFailure({
    super.message = 'Payment failed',
    super.code = 'PAYMENT_FAILED',
  });
}

// Ride Failures
class RideFailure extends Failure {
  const RideFailure({
    required super.message,
    super.code = 'RIDE_ERROR',
  });
}

class NoRidesFoundFailure extends RideFailure {
  const NoRidesFoundFailure({
    super.message = 'No rides found in your area',
    super.code = 'NO_RIDES_FOUND',
  });
}

class RideRequestFailedFailure extends RideFailure {
  const RideRequestFailedFailure({
    super.message = 'Failed to request ride',
    super.code = 'RIDE_REQUEST_FAILED',
  });
}

// Notification Failures
class NotificationFailure extends Failure {
  const NotificationFailure({
    required super.message,
    super.code = 'NOTIFICATION_ERROR',
  });
}

class FcmTokenFailure extends NotificationFailure {
  const FcmTokenFailure({
    super.message = 'Failed to get FCM token',
    super.code = 'FCM_TOKEN_ERROR',
  });
}

