import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltvigil_ai/core/theme/app_theme.dart';
import 'package:voltvigil_ai/core/translations/app_translations.dart';
import 'package:voltvigil_ai/firebase_options.dart';
import 'package:voltvigil_ai/services/firebase_config_service.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize Firebase Remote Config
  final firebaseConfigService = FirebaseConfigService();
  await firebaseConfigService.initialize();
  
  // Register service in GetX
  Get.put(firebaseConfigService);
  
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
    final firebaseConfig = Get.find<FirebaseConfigService>();
    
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
          child: SingleChildScrollView(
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
                          'Step 1.5: Firebase Connected',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '✓ Clean Architecture\n✓ Dark Theme\n✓ English/Urdu Translation\n✓ Firebase Remote Config',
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
                
                // Firebase Config Status Card
                Card(
                  color: AppTheme.darkCard,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.cloud_done, color: AppTheme.neonGreen, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Firebase Config Status',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppTheme.neonGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildConfigRow('GST', '${(firebaseConfig.gstPercentage * 100).toStringAsFixed(0)}%'),
                        _buildConfigRow('FPA', 'Rs ${firebaseConfig.currentFpa.toStringAsFixed(2)}/unit'),
                        _buildConfigRow('Income Tax', '${(firebaseConfig.incomeTaxPercentage * 100).toStringAsFixed(1)}%'),
                        _buildConfigRow('Tax Threshold', '${firebaseConfig.incomeTaxThreshold} units'),
                        const SizedBox(height: 8),
                        Text(
                          'KE Slab 1-100 units: Rs ${firebaseConfig.getSlabRate("KE", "1_100").toStringAsFixed(2)}/unit',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.electricBlue,
                          ),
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          Get.snackbar(
            'sync_rates'.tr,
            'syncing'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.electricBlue,
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            showProgressIndicator: true,
          );
          
          // Fetch latest config
          final updated = await firebaseConfig.fetchAndActivate();
          
          Get.closeCurrentSnackbar();
          Get.snackbar(
            'sync_rates'.tr,
            updated ? 'Rates updated successfully!' : 'Rates already up to date',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.neonGreen,
            colorText: Colors.black,
            margin: const EdgeInsets.all(16),
          );
        },
        icon: const Icon(Icons.sync),
        label: Text('sync_rates'.tr),
      ),
    );
  }
  
  Widget _buildConfigRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
          Text(
            value,
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
