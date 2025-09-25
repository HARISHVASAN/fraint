import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../features/auth/presentation/pages/phone_input_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/home/presentation/pages/home_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authNotifierProvider.notifier);
  
  return GoRouter(
    initialLocation: '/auth/phone',
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      
      // If user is authenticated, redirect to home
      if (authState.isAuthenticated && state.location.startsWith('/auth')) {
        return '/home';
      }
      
      // If user is not authenticated and trying to access protected routes
      if (!authState.isAuthenticated && !state.location.startsWith('/auth')) {
        return '/auth/phone';
      }
      
      return null;
    },
    routes: [
      // Auth Routes
      GoRoute(
        path: '/auth/phone',
        name: 'phone-input',
        builder: (context, state) => const PhoneInputPage(),
      ),
      GoRoute(
        path: '/auth/verify-otp',
        name: 'otp-verification',
        builder: (context, state) {
          final phoneNumber = state.extra as String?;
          if (phoneNumber == null) {
            return const Scaffold(
              body: Center(child: Text('Phone number not provided')),
            );
          }
          return OtpVerificationPage(phoneNumber: phoneNumber);
        },
      ),
      
      // Home Routes
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomePage(),
        routes: [
          // Add nested routes for home features
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Profile Page - Coming Soon')),
            ),
          ),
          GoRoute(
            path: '/rides',
            name: 'rides',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Rides Page - Coming Soon')),
            ),
          ),
          GoRoute(
            path: '/payments',
            name: 'payments',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Payments Page - Coming Soon')),
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'The page you are looking for does not exist.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});
