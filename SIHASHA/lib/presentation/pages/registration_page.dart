import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/language_selector.dart';
import 'dashboard_page.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _designationController = TextEditingController();
  final _phcNameController = TextEditingController();
  final _districtController = TextEditingController();
  final _stateController = TextEditingController();
  final _villageController = TextEditingController();
  final _supervisorNameController = TextEditingController();

  String _selectedRole = AppConstants.ashaWorkerRole;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _designationController.dispose();
    _phcNameController.dispose();
    _districtController.dispose();
    _stateController.dispose();
    _villageController.dispose();
    _supervisorNameController.dispose();
    super.dispose();
  }

  Future<void> _completeRegistration() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      final success = await authProvider.completeRegistration(
        name: _nameController.text.trim(),
        role: _selectedRole,
        designation: _designationController.text.trim(),
        phcId: 'PHC_${DateTime.now().millisecondsSinceEpoch}', // Generate PHC ID
        phcName: _phcNameController.text.trim(),
        district: _districtController.text.trim(),
        state: _stateController.text.trim(),
        village: _villageController.text.trim(),
        email: _emailController.text.trim(),
        supervisorName: _supervisorNameController.text.trim(),
      );

      if (success && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const DashboardPage()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(languageProvider.translate('complete_registration')),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        actions: const [
          LanguageSelector(),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                
                // Header
                Text(
                  languageProvider.translate('registration_subtitle'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 32),
                
                // Name
                CustomTextField(
                  controller: _nameController,
                  label: languageProvider.translate('name'),
                  hint: languageProvider.translate('enter_name'),
                  prefixIcon: Icons.person,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return languageProvider.translate('required_field');
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Email
                CustomTextField(
                  controller: _emailController,
                  label: languageProvider.translate('email'),
                  hint: languageProvider.translate('enter_email'),
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                        return languageProvider.translate('invalid_email');
                      }
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Role Selection
                Text(
                  languageProvider.translate('role'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.work),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: AppConstants.ashaWorkerRole,
                      child: Text(languageProvider.translate('asha_worker')),
                    ),
                    DropdownMenuItem(
                      value: AppConstants.phcStaffRole,
                      child: Text(languageProvider.translate('phc_staff')),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedRole = value!;
                    });
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Designation
                CustomTextField(
                  controller: _designationController,
                  label: languageProvider.translate('designation'),
                  hint: languageProvider.translate('enter_designation'),
                  prefixIcon: Icons.badge,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return languageProvider.translate('required_field');
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // PHC Name
                CustomTextField(
                  controller: _phcNameController,
                  label: languageProvider.translate('phc_name'),
                  hint: languageProvider.translate('enter_phc_name'),
                  prefixIcon: Icons.local_hospital,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return languageProvider.translate('required_field');
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // District
                CustomTextField(
                  controller: _districtController,
                  label: languageProvider.translate('district'),
                  hint: languageProvider.translate('enter_district'),
                  prefixIcon: Icons.location_city,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return languageProvider.translate('required_field');
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // State
                CustomTextField(
                  controller: _stateController,
                  label: languageProvider.translate('state'),
                  hint: languageProvider.translate('enter_state'),
                  prefixIcon: Icons.map,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return languageProvider.translate('required_field');
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Village
                CustomTextField(
                  controller: _villageController,
                  label: languageProvider.translate('village'),
                  hint: languageProvider.translate('enter_village'),
                  prefixIcon: Icons.home,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return languageProvider.translate('required_field');
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Supervisor Name (for ASHA workers)
                if (_selectedRole == AppConstants.ashaWorkerRole) ...[
                  CustomTextField(
                    controller: _supervisorNameController,
                    label: languageProvider.translate('supervisor_name'),
                    hint: languageProvider.translate('enter_supervisor_name'),
                    prefixIcon: Icons.supervisor_account,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return languageProvider.translate('required_field');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                
                const SizedBox(height: 24),
                
                // Complete Registration Button
                CustomButton(
                  text: languageProvider.translate('complete_registration'),
                  onPressed: _isLoading ? null : _completeRegistration,
                  isLoading: _isLoading,
                ),
                
                const SizedBox(height: 16),
                
                // Terms and Conditions
                Text(
                  languageProvider.translate('terms_acceptance'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


