import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltvigil_ai/core/theme/app_theme.dart';
import 'package:voltvigil_ai/domain/entities/electricity_bill_data.dart';
import 'package:voltvigil_ai/services/bill_parser_service.dart';
import 'package:voltvigil_ai/services/camera_service.dart';
import 'package:voltvigil_ai/services/ocr_service.dart';

/// Enhanced Bill Scanner - Extracts data from electricity bills
class BillScannerView extends StatefulWidget {
  const BillScannerView({super.key});

  @override
  State<BillScannerView> createState() => _BillScannerViewState();
}

class _BillScannerViewState extends State<BillScannerView> {
  final CameraService _cameraService = Get.put(CameraService());
  final OcrService _ocrService = Get.put(OcrService());
  final BillParserService _billParser = Get.put(BillParserService());
  
  String? _capturedImagePath;
  String? _ocrResult;
  ElectricityBillData? _billData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Electricity Bill'),
        actions: [
          Obx(() => _cameraService.isInitialized.value
              ? IconButton(
                  icon: const Icon(Icons.flash_on),
                  onPressed: _cameraService.toggleFlash,
                  tooltip: 'Toggle Flash',
                )
              : const SizedBox()),
          Obx(() => _cameraService.cameras.length > 1
              ? IconButton(
                  icon: const Icon(Icons.flip_camera_android),
                  onPressed: _cameraService.switchCamera,
                  tooltip: 'Switch Camera',
                )
              : const SizedBox()),
        ],
      ),
      body: Obx(() {
        if (_cameraService.error.value.isNotEmpty) {
          return _buildErrorView(_cameraService.error.value);
        }
        
        if (!_cameraService.isInitialized.value) {
          return _buildLoadingView();
        }
        
        if (_capturedImagePath != null && _billData != null) {
          return _buildBillDataView();
        }
        
        return _buildCameraPreview();
      }),
      floatingActionButton: Obx(() {
        if (!_cameraService.isInitialized.value || _capturedImagePath != null) {
          return const SizedBox();
        }
        
        return FloatingActionButton.large(
          onPressed: _cameraService.isProcessing.value ? null : _captureAndProcess,
          child: _cameraService.isProcessing.value
              ? const CircularProgressIndicator(color: Colors.white)
              : const Icon(Icons.camera, size: 32),
        );
      }),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
  
  Widget _buildCameraPreview() {
    final controller = _cameraService.controller;
    if (controller == null) return const SizedBox();
    
    return Stack(
      children: [
        SizedBox.expand(
          child: CameraPreview(controller),
        ),
        
        // Larger frame for bill
        Center(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.warmAmber, width: 3),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [AppTheme.warmGlow],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long, size: 64, color: AppTheme.warmAmber.withOpacity(0.7)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Position bill within frame',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Instructions
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '📄 Scan your HESCO, K-Electric, or other utility bill\n💡 Ensure all text is clear and readable\n📸 Good lighting is essential',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildBillDataView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Captured Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(_capturedImagePath!),
              fit: BoxFit.cover,
              height: 250,
            ),
          ),
          const SizedBox(height: 16),
          
          // Extracted Bill Data
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: AppTheme.warmGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.receipt, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bill Information',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppTheme.warmAmber,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_billData!.provider != null)
                              Text(
                                _billData!.provider!,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.soft Teal,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  
                  if (_billData!.consumerNumber != null)
                    _buildDataRow('Consumer Number', _billData!.consumerNumber!, Icons.person),
                  
                  if (_billData!.billingMonth != null)
                    _buildDataRow('Billing Period', _billData!.billingMonth!, Icons.calendar_month),
                  
                  if (_billData!.unitsConsumed != null)
                    _buildDataRow('Units Consumed', '${_billData!.unitsConsumed} kWh', Icons.electric_meter),
                  
                  if (_billData!.currentReading != null)
                    _buildDataRow('Current Reading', '${_billData!.currentReading}', Icons.trending_up),
                  
                  if (_billData!.previousReading != null)
                    _buildDataRow('Previous Reading', '${_billData!.previousReading}', Icons.history),
                  
                  if (_billData!.amountDue != null)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: AppTheme.accentGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Amount Due',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Rs ${_billData!.amountDue!.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  if (_billData!.dueDate != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _buildDataRow('Due Date', _billData!.dueDate!, Icons.event),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _retryCapture,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry Scan'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: AppTheme.warmAmber),
                    foregroundColor: AppTheme.warmAmber,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _billData!.isValid ? _useBillData : null,
                  icon: const Icon(Icons.check),
                  label: const Text('Use Data'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
          
          // Show raw OCR text (collapsible)
          if (_ocrResult != null) ...[
            const SizedBox(height: 16),
            ExpansionTile(
              title: const Text('View Raw OCR Text'),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _ocrResult!,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildDataRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.warmAmber),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLoadingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Initializing camera...'),
        ],
      ),
    );
  }
  
  Widget _buildErrorView(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
            const SizedBox(height: 16),
            Text(
              error,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _cameraService.initializeCamera(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _captureAndProcess() async {
    final imagePath = await _cameraService.captureImage();
    if (imagePath == null) {
      Get.snackbar(
        'Error',
        'Failed to capture image',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    
    setState(() {
      _capturedImagePath = imagePath;
    });
    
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
                SizedBox(height: 8),
                Text(
                  'This may take a few moments',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
    
    // Extract text with OCR
    final ocrText = await _ocrService.extractTextFromImage(imagePath);
    
    // Close processing dialog
    Get.back();
    
    if (ocrText == null || ocrText.isEmpty) {
      Get.snackbar(
        'OCR Failed',
        'Could not extract text from bill. Please try again with better lighting.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
      _retryCapture();
      return;
    }
    
    // Parse bill data
    final billData = _billParser.parseBill(ocrText);
    
    setState(() {
      _ocrResult = ocrText;
      _billData = billData;
    });
    
    if (!billData.isValid) {
      Get.snackbar(
        'Incomplete Data',
        'Some bill information could not be extracted. Please verify and try again if needed.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } else {
      Get.snackbar(
        'Success!',
        'Bill data extracted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.warmGold,
        colorText: Colors.black,
      );
    }
  }
  
  void _retryCapture() {
    setState(() {
      _capturedImagePath = null;
      _ocrResult = null;
      _billData = null;
    });
  }
  
  void _useBillData() {
    if (_billData == null || !_billData!.isValid) return;
    
    // Return bill data to previous screen
    Get.back(result: {
      'billData': _billData!.toMap(),
      'imagePath': _capturedImagePath,
      'ocrText': _ocrResult,
    });
    
    Get.snackbar(
      'Bill Data Saved',
      'Consumer: ${_billData!.consumerNumber}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.warmGold,
      colorText: Colors.black,
    );
  }
}
