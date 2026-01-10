import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltvigil_ai/core/theme/app_theme.dart';
import 'package:voltvigil_ai/core/translations/app_translations.dart';
import 'package:voltvigil_ai/domain/usecases/calculate_electricity_bill.dart';
import 'package:voltvigil_ai/firebase_options.dart';
import 'package:voltvigil_ai/presentation/views/calculator/bill_calculator_view.dart';
import 'package:voltvigil_ai/services/firebase_config_service.dart';
import 'package:voltvigil_ai/services/gemini_service.dart';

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
  
  // Register services in GetX
  Get.put(firebaseConfigService);
  Get.put(BillCalculatorService(firebaseConfigService));
  Get.put(GeminiService());
  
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
      home: const BillCalculatorView(),
    );
  }
}
