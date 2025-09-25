import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class PatientRegistrationScreen extends StatelessWidget {
  const PatientRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Registration'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: const Center(
          child: EmptyState(
            title: 'Patient Registration',
            description: 'This screen will contain the patient registration form with FHIR-compliant fields, photo capture, and voice input capabilities.',
            icon: Icons.person_add,
          ),
        ),
      ),
    );
  }
}

class PatientListScreen extends StatelessWidget {
  const PatientListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient List'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: const Center(
          child: EmptyState(
            title: 'Patient List',
            description: 'This screen will display the list of patients with search, filter, and sync status indicators.',
            icon: Icons.people,
          ),
        ),
      ),
    );
  }
}

class ReminderListScreen extends StatelessWidget {
  const ReminderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: const Center(
          child: EmptyState(
            title: 'Reminders',
            description: 'This screen will show all reminders with filtering by type, status, and date ranges.',
            icon: Icons.notifications,
          ),
        ),
      ),
    );
  }
}

class PhcDashboard extends StatelessWidget {
  const PhcDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PHC Dashboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: const Center(
          child: EmptyState(
            title: 'PHC Dashboard',
            description: 'This screen will contain PHC-specific analytics, coverage charts, and management tools.',
            icon: Icons.dashboard,
          ),
        ),
      ),
    );
  }
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: const Center(
          child: EmptyState(
            title: 'Admin Dashboard',
            description: 'This screen will contain admin tools for user management, system configuration, and analytics.',
            icon: Icons.admin_panel_settings,
          ),
        ),
      ),
    );
  }
}
