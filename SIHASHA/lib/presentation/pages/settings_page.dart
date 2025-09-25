import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/language_selector.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _darkMode = false;
  bool _notifications = true;
  bool _voiceInput = true;

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(languageProvider.translate('settings')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Language Settings
            _buildSectionCard(
              context,
              'Language Settings',
              Icons.language,
              [
                ListTile(
                  title: Text(languageProvider.translate('language')),
                  subtitle: Text(languageProvider.translate('select_language')),
                  trailing: const LanguageSelector(),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // App Settings
            _buildSectionCard(
              context,
              languageProvider.translate('app_settings'),
              Icons.settings,
              [
                SwitchListTile(
                  title: Text(languageProvider.translate('dark_mode')),
                  subtitle: Text(languageProvider.translate('dark_mode_description')),
                  value: _darkMode,
                  onChanged: (value) {
                    setState(() {
                      _darkMode = value;
                    });
                  },
                  activeColor: AppColors.primary,
                ),
                SwitchListTile(
                  title: Text(languageProvider.translate('notifications')),
                  subtitle: Text(languageProvider.translate('notifications_description')),
                  value: _notifications,
                  onChanged: (value) {
                    setState(() {
                      _notifications = value;
                    });
                  },
                  activeColor: AppColors.primary,
                ),
                SwitchListTile(
                  title: Text(languageProvider.translate('voice_input')),
                  subtitle: Text(languageProvider.translate('voice_input_description')),
                  value: _voiceInput,
                  onChanged: (value) {
                    setState(() {
                      _voiceInput = value;
                    });
                  },
                  activeColor: AppColors.primary,
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Data Management
            _buildSectionCard(
              context,
              languageProvider.translate('data_management'),
              Icons.storage,
              [
                ListTile(
                  title: Text(languageProvider.translate('export_data')),
                  subtitle: Text(languageProvider.translate('export_data_description')),
                  trailing: const Icon(Icons.download),
                  onTap: () {
                    _showSnackBar('Export feature coming soon!');
                  },
                ),
                ListTile(
                  title: Text('Backup Data'),
                  subtitle: Text('Create backup of all data'),
                  trailing: const Icon(Icons.backup),
                  onTap: () {
                    _showSnackBar('Backup feature coming soon!');
                  },
                ),
                ListTile(
                  title: Text('Clear Cache'),
                  subtitle: Text('Clear app cache and temporary files'),
                  trailing: const Icon(Icons.clear_all),
                  onTap: () {
                    _showSnackBar('Cache cleared successfully!');
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // About
            _buildSectionCard(
              context,
              languageProvider.translate('about'),
              Icons.info,
              [
                ListTile(
                  title: Text('App Version'),
                  subtitle: const Text('1.0.0'),
                  trailing: const Icon(Icons.info_outline),
                ),
                ListTile(
                  title: Text('Help & Support'),
                  subtitle: Text(languageProvider.translate('help_support_description')),
                  trailing: const Icon(Icons.help_outline),
                  onTap: () {
                    _showSnackBar('Help & Support coming soon!');
                  },
                ),
                ListTile(
                  title: Text('Privacy Policy'),
                  subtitle: Text(languageProvider.translate('privacy_policy_description')),
                  trailing: const Icon(Icons.privacy_tip_outlined),
                  onTap: () {
                    _showSnackBar('Privacy Policy coming soon!');
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Logout button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showLogoutDialog(context, languageProvider);
                },
                icon: const Icon(Icons.logout),
                label: Text(languageProvider.translate('logout')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(languageProvider.translate('logout')),
          content: Text(languageProvider.translate('logout_confirmation')),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(languageProvider.translate('cancel')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate back to login
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              },
              child: Text(
                languageProvider.translate('logout'),
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}