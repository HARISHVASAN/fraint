import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/language_selector.dart';
import 'dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _isOtpSent = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (_phoneController.text.isEmpty) {
      _showSnackBar('Please enter phone number');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate OTP sending
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isOtpSent = true;
      _isLoading = false;
    });

    _showSnackBar('OTP sent successfully');
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.isEmpty) {
      _showSnackBar('Please enter OTP');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate OTP verification
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });

    // Navigate to dashboard
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const DashboardPage()),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - 
                         MediaQuery.of(context).padding.top - 
                         MediaQuery.of(context).padding.bottom - 48,
            ),
            child: Column(
              children: [
              // Language selector
              Align(
                alignment: Alignment.topRight,
                child: LanguageSelector(),
              ),
              
              const SizedBox(height: 40),
              
              // Logo and title
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.medical_services,
                  size: 50,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 30),
              
              Text(
                languageProvider.translate('login'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              
              const SizedBox(height: 10),
              
              Text(
                languageProvider.translate('login_subtitle'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 40),
              
              // Phone number field
              CustomTextField(
                controller: _phoneController,
                label: languageProvider.translate('phone_number'),
                hint: languageProvider.translate('enter_phone_number'),
                keyboardType: TextInputType.phone,
                enabled: !_isOtpSent,
              ),
              
              const SizedBox(height: 20),
              
              // OTP field (shown after OTP is sent)
              if (_isOtpSent) ...[
                CustomTextField(
                  controller: _otpController,
                  label: languageProvider.translate('otp'),
                  hint: languageProvider.translate('enter_otp'),
                  keyboardType: TextInputType.number,
                ),
                
                const SizedBox(height: 20),
              ],
              
              // Action button
              CustomButton(
                text: _isOtpSent 
                    ? languageProvider.translate('verify_otp')
                    : languageProvider.translate('send_otp'),
                onPressed: _isLoading ? null : (_isOtpSent ? _verifyOtp : _sendOtp),
                isLoading: _isLoading,
              ),
              
              const SizedBox(height: 20),
              
              // Resend OTP (shown after OTP is sent)
              if (_isOtpSent)
                TextButton(
                  onPressed: _sendOtp,
                  child: Text(
                    languageProvider.translate('resend_otp'),
                    style: const TextStyle(color: AppColors.primary),
                  ),
                ),
              
              const SizedBox(height: 40),
              
              // Demo info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Demo Mode',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter any phone number and OTP to continue',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}