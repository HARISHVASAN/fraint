import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../providers/language_provider.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return PopupMenuButton<Locale>(
          icon: const Icon(
            Icons.language,
            color: AppColors.primary,
          ),
          onSelected: (Locale locale) {
            languageProvider.setLocale(locale);
          },
          itemBuilder: (BuildContext context) {
            return [
              PopupMenuItem<Locale>(
                value: const Locale('en', 'US'),
                child: Row(
                  children: [
                    const Text('🇺🇸'),
                    const SizedBox(width: 8),
                    Text(languageProvider.translate('english')),
                    if (languageProvider.currentLocale.languageCode == 'en')
                      const Icon(Icons.check, color: AppColors.primary),
                  ],
                ),
              ),
              PopupMenuItem<Locale>(
                value: const Locale('hi', 'IN'),
                child: Row(
                  children: [
                    const Text('🇮🇳'),
                    const SizedBox(width: 8),
                    Text(languageProvider.translate('hindi')),
                    if (languageProvider.currentLocale.languageCode == 'hi')
                      const Icon(Icons.check, color: AppColors.primary),
                  ],
                ),
              ),
              PopupMenuItem<Locale>(
                value: const Locale('ta', 'IN'),
                child: Row(
                  children: [
                    const Text('🇮🇳'),
                    const SizedBox(width: 8),
                    Text(languageProvider.translate('tamil')),
                    if (languageProvider.currentLocale.languageCode == 'ta')
                      const Icon(Icons.check, color: AppColors.primary),
                  ],
                ),
              ),
            ];
          },
        );
      },
    );
  }
}