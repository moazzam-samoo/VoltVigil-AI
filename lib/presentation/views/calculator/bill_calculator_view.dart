import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltvigil_ai/core/theme/app_theme.dart';
import 'package:voltvigil_ai/domain/entities/meter_reading.dart';
import 'package:voltvigil_ai/domain/usecases/calculate_electricity_bill.dart';
import 'package:voltvigil_ai/presentation/views/scanner/bill_upload_options_view.dart';
import 'package:voltvigil_ai/services/firebase_config_service.dart';
import 'package:voltvigil_ai/services/gemini_service.dart';

/// Bill Calculator Demo Screen
class BillCalculatorView extends StatefulWidget {
  const BillCalculatorView({super.key});

  @override
  State<BillCalculatorView> createState() => _BillCalculatorViewState();
}

class _BillCalculatorViewState extends State<BillCalculatorView> {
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
            icon: const Icon(Icons.camera_alt),
            onPressed: () => Get.to(() => const BillUploadOptionsView()),
            tooltip: 'Upload Bill',
          ),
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
                color: AppTheme.warmAmber,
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
                        color: AppTheme.softTeal,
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
                          borderSide: BorderSide(color: AppTheme.warmAmber),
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
                          borderSide: BorderSide(color: AppTheme.warmAmber),
                        ),
                        prefixIcon: Icon(Icons.history, color: AppTheme.warmAmber),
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
                          borderSide: BorderSide(color: AppTheme.softTeal),
                        ),
                        prefixIcon: Icon(Icons.electric_meter, color: AppTheme.softTeal),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Calculate Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _calculateBill(calculator),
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
            _buildFirebaseConfigCard(firebaseConfig),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _syncRates(firebaseConfig),
        icon: const Icon(Icons.sync),
        label: Text('sync_rates'.tr),
      ),
    );
  }
  
  Future<void> _calculateBill(BillCalculatorService calculator) async {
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
    
    // Get Gemini analysis (real API call)
    final geminiService = Get.find<GeminiService>();
    
    // Show loading for AI analysis
    Get.dialog(
      const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Analyzing bill with AI...'),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
    
    final analysisResult = await geminiService.analyzeBill(bill);
    
    // Close loading dialog
    Get.back();
    
    // Use analysis if successful, otherwise fallback to mock
    final analysis = analysisResult['success'] == true
        ? analysisResult
        : geminiService.getMockAnalysis(bill);
    
    // Show result dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        title: Row(
          children: [
            Icon(Icons.receipt, color: AppTheme.warmGold),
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
                  gradient: AppTheme.warmGradient,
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
              
              // AI Analysis Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.softTeal.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: AppTheme.softTeal, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'AI Analysis',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.softTeal,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      analysis['summary'] ?? 'Analysis not available',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textPrimary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Recommendations:',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.warmAmber,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...(analysis['recommendations'] as List<String>).map(
                      (rec) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_circle, 
                              color: AppTheme.warmGold, 
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                rec,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Breakdown
              ExpansionTile(
                title: const Text('Detailed Breakdown'),
                children: [
                  Text(
                    breakdown,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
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
  }
  
  Widget _buildFirebaseConfigCard(FirebaseConfigService firebaseConfig) {
    return Card(
      color: AppTheme.darkCard,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cloud_done, color: AppTheme.softTeal, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Firebase Remote Config',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.softTeal,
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
                color: AppTheme.warmAmber,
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
  
  Future<void> _syncRates(FirebaseConfigService firebaseConfig) async {
    Get.snackbar(
      'sync_rates'.tr,
      'syncing'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.warmAmber,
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
      backgroundColor: AppTheme.warmGold,
      colorText: Colors.black,
      margin: const EdgeInsets.all(16),
    );
    
    if (updated) setState(() {});
  }
}
