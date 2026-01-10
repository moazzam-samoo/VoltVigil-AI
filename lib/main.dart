import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltvigil_ai/core/theme/app_theme.dart';
import 'package:voltvigil_ai/core/translations/app_translations.dart';

void main() {
  runApp(const VoltVigilApp());
}

class VoltVigilApp extends StatelessWidget {
  const VoltVigilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'VoltVigil AI',
      debugShowCheckedModeBanner: false,
      
      // Theme
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      
      // Localization
      translations: AppTranslations(),
      locale: const Locale('en', 'US'), // Default language
      fallbackLocale: const Locale('en', 'US'),
      
      // Initial route
      home: const PlaceholderDashboard(),
    );
  }
}

/// Placeholder Dashboard to show theme is working
class PlaceholderDashboard extends StatelessWidget {
  const PlaceholderDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('app_name'.tr),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              // Toggle language
              if (Get.locale?.languageCode == 'en') {
                Get.updateLocale(const Locale('ur', 'PK'));
              } else {
                Get.updateLocale(const Locale('en', 'US'));
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo/Icon placeholder
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: AppTheme.electricGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [AppTheme.electricGlow],
                ),
                child: const Icon(
                  Icons.bolt,
                  size: 64,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 32),
              
              // App Title
              Text(
                'app_name'.tr,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppTheme.electricBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              
              // Tagline
              Text(
                'app_tagline'.tr,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              // Status Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 48,
                        color: AppTheme.neonGreen,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Step 1: Setup Complete',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '✓ Clean Architecture\n✓ Dark Theme\n✓ English/Urdu Translation',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Language indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Current Language: ${Get.locale?.languageCode == "ur" ? "اردو (Urdu)" : "English"}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.snackbar(
            'scan_meter'.tr,
            'Coming in Step 3!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.neonGreen,
            colorText: Colors.black,
            margin: const EdgeInsets.all(16),
          );
        },
        icon: const Icon(Icons.camera_alt),
        label: Text('scan_meter'.tr),
      ),
    );
  }
}
