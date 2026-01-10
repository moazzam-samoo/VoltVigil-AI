import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltvigil_ai/core/theme/app_theme.dart';
import 'package:voltvigil_ai/core/translations/app_translations.dart';
import 'package:voltvigil_ai/domain/entities/meter_reading.dart';
import 'package:voltvigil_ai/domain/usecases/calculate_electricity_bill.dart';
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
  
  // Register services in GetX
  Get.put(firebaseConfigService);
  Get.put(BillCalculatorService(firebaseConfigService));
  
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
      home: const BillCalculatorDemo(),
    );
  }
}

/// Bill Calculator Demo Screen
class BillCalculatorDemo extends StatefulWidget {
  const BillCalculatorDemo({super.key});

  @override
  State<BillCalculatorDemo> createState() => _BillCalculatorDemoState();
}

class _BillCalculatorDemoState extends State<BillCalculatorDemo> {
  final _previousReadingController = TextEditingController(text: '15000');
  final _currentReadingController = TextEditingController(text: '15350');
  String _selectedProvider = 'KE';
  
  @override
  void dispose() {
    _previousReadingController.dispose();
    _currentReadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firebaseConfig = Get.find<FirebaseConfigService>();
    final calculator = Get.find<BillCalculatorService>();
    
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Bill Calculator Demo',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.neonGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Test the slab-based bill calculator with Firebase Remote Config',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            
            // Input Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Meter Reading Input',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.electricBlue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Provider Dropdown
                    Text('Provider', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedProvider,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppTheme.darkCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppTheme.electricBlue),
                        ),
                      ),
                      items: ['KE', 'HESCO', 'LESCO', 'FESCO', 'MEPCO', 'GEPCO', 'PESCO', 'IESCO', 'QESCO', 'SEPCO']
                          .map((provider) => DropdownMenuItem(
                                value: provider,
                                child: Text(provider),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedProvider = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Previous Reading
                    Text('Previous Reading (kWh)', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _previousReadingController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppTheme.darkCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppTheme.electricBlue),
                        ),
                        prefixIcon: Icon(Icons.history, color: AppTheme.electricBlue),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Current Reading
                    Text('Current Reading (kWh)', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _currentReadingController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppTheme.darkCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppTheme.electricBlue),
                        ),
                        prefixIcon: Icon(Icons.electric_meter, color: AppTheme.neonGreen),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Calculate Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final prevReading = int.tryParse(_previousReadingController.text) ?? 0;
                          final currReading = int.tryParse(_currentReadingController.text) ?? 0;
                          
                          if (currReading <= prevReading) {
                            Get.snackbar(
                              'Invalid Input',
                              'Current reading must be greater than previous reading',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                            return;
                          }
                          
                          // Create meter reading
                          final reading = MeterReading(
                            id: 'demo_${DateTime.now().millisecondsSinceEpoch}',
                            provider: _selectedProvider,
                            currentReading: currReading,
                            previousReading: prevReading,
                            readingDate: DateTime.now(),
                            consumerNumber: 'DEMO12345',
                          );
                          
                          // Calculate bill
                          final bill = calculator.calculateBill(reading);
                          final breakdown = calculator.getDetailedBreakdown(bill);
                          
                          // Show result dialog
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: AppTheme.darkCard,
                              title: Row(
                                children: [
                                  Icon(Icons.receipt, color: AppTheme.neonGreen),
                                  const SizedBox(width: 8),
                                  const Text('Bill Summary'),
                                ],
                              ),
                              content: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Grand Total
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.electricGradient,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: Column(
                                          children: [
                                            Text(
                                              'Grand Total',
                                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                color: Colors.white70,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Rs ${bill.grandTotal.toStringAsFixed(2)}',
                                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // Breakdown
                                    Text(
                                      breakdown,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.calculate),
                        label: const Text('Calculate Bill'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Firebase Config Display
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
                          'Firebase Remote Config',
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
                    const Divider(),
                    Text(
                      '$_selectedProvider Slabs (Rs/unit):',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.electricBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildConfigRow('1-100', firebaseConfig.getSlabRate(_selectedProvider, '1_100').toStringAsFixed(2)),
                    _buildConfigRow('101-200', firebaseConfig.getSlabRate(_selectedProvider, '101_200').toStringAsFixed(2)),
                    _buildConfigRow('201-300', firebaseConfig.getSlabRate(_selectedProvider, '201_300').toStringAsFixed(2)),
                    _buildConfigRow('301-700', firebaseConfig.getSlabRate(_selectedProvider, '301_700').toStringAsFixed(2)),
                    _buildConfigRow('700+', firebaseConfig.getSlabRate(_selectedProvider, '700_plus').toStringAsFixed(2)),
                  ],
                ),
              ),
            ),
          ],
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
            updated ? 'Rates updated! Refresh to see changes.' : 'Rates already up to date',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.neonGreen,
            colorText: Colors.black,
            margin: const EdgeInsets.all(16),
          );
          
          if (updated) setState(() {});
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
