import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:voltvigil_ai/core/theme/app_theme.dart';
import 'package:voltvigil_ai/domain/entities/electricity_bill_data.dart';
import 'package:voltvigil_ai/presentation/views/scanner/bill_scanner_view.dart';
import 'package:voltvigil_ai/services/bill_parser_service.dart';
import 'package:voltvigil_ai/services/ocr_service.dart';

/// Bill Upload Options Screen
class BillUploadOptionsView extends StatelessWidget {
  const BillUploadOptionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Bill'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Header
            Icon(
              Icons.receipt_long,
              size: 80,
              color: AppTheme.warmAmber,
            ),
            const SizedBox(height: 24),
            Text(
              'How would you like to add your bill?',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            
            // Camera Option
            _buildOptionCard(
              context: context,
              icon: Icons.camera_alt,
              title: 'Take Photo',
              subtitle: 'Capture bill with camera',
              gradient: AppTheme.warmGradient,
              onTap: () {
                Get.back();
                Get.to(() => const BillScannerView());
              },
            ),
            const SizedBox(height: 16),
            
            // Gallery Option
            _buildOptionCard(
              context: context,
              icon: Icons.photo_library,
              title: 'Choose from Gallery',
              subtitle: 'Pick an existing photo',
              gradient: AppTheme.accentGradient,
              onTap: () async {
                Get.back();
                await _pickImageFromGallery();
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildOptionCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required LinearGradient gradient,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white.withOpacity(0.7)),
          ],
        ),
      ),
    );
  }
  
  Future<void> _pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();
    
    try {
      // Pick image from gallery
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      
      if (image == null) {
        return; // User cancelled
      }
      
      // Show processing dialog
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
                  Text('Extracting bill information...'),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );
      
      // Initialize services
      final ocrService = Get.find<OcrService>();
      final billParser = Get.find<BillParserService>();
      
      // Extract text with OCR
      final ocrText = await ocrService.extractTextFromImage(image.path);
      
      // Close processing dialog
      Get.back();
      
      if (ocrText == null || ocrText.isEmpty) {
        Get.snackbar(
          'OCR Failed',
          'Could not extract text. Please try with a clearer image.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      
      // Parse bill data
      final billData = billParser.parseBill(ocrText);
      
      // Show results in dialog
      _showBillDataDialog(billData, image.path, ocrText);
      
    } catch (e) {
      Get.back(); // Close any open dialogs
      Get.snackbar(
        'Error',
        'Failed to process image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
  
  void _showBillDataDialog(ElectricityBillData billData, String imagePath, String ocrText) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.darkCard,
        title: Row(
          children: [
            Icon(Icons.receipt, color: AppTheme.warmGold),
            const SizedBox(width: 8),
            const Text('Extracted Bill Data'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (billData.consumerNumber != null)
                _buildDataRow('Consumer', billData.consumerNumber!),
              if (billData.provider != null)
                _buildDataRow('Provider', billData.provider!),
              if (billData.unitsConsumed != null)
                _buildDataRow('Units', '${billData.unitsConsumed} kWh'),
              if (billData.amountDue != null)
                _buildDataRow('Amount', 'Rs ${billData.amountDue!.toStringAsFixed(2)}'),
              if (billData.dueDate != null)
                _buildDataRow('Due Date', billData.dueDate!),
              
              if (!billData.isValid) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.orange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Some data could not be extracted',
                          style: TextStyle(color: Colors.orange.shade300, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
          if (billData.isValid)
            ElevatedButton(
              onPressed: () {
                Get.back();
                Get.snackbar(
                  'Success',
                  'Bill data extracted',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppTheme.warmGold,
                  colorText: Colors.black,
                );
              },
              child: const Text('Use Data'),
            ),
        ],
      ),
    );
  }
  
  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
