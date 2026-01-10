import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltvigil_ai/core/theme/app_theme.dart';
import 'package:voltvigil_ai/services/camera_service.dart';
import 'package:voltvigil_ai/services/ocr_service.dart';

/// Meter Scanner Screen with Camera and OCR
class MeterScannerView extends StatefulWidget {
  const MeterScannerView({super.key});

  @override
  State<MeterScannerView> createState() => _MeterScannerViewState();
}

class _MeterScannerViewState extends State<MeterScannerView> {
  final CameraService _cameraService = Get.put(CameraService());
  final OcrService _ocrService = Get.put(OcrService());
  
  String? _capturedImagePath;
  String? _ocrResult;
  int? _extractedReading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Meter'),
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
        // Show error if camera failed
        if (_cameraService.error.value.isNotEmpty) {
          return _buildErrorView(_cameraService.error.value);
        }
        
        // Show loading while initializing
        if (!_cameraService.isInitialized.value) {
          return _buildLoadingView();
        }
        
        // Show captured image and OCR result
        if (_capturedImagePath != null) {
          return _buildOcrResultView();
        }
        
        // Show camera preview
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
        // Camera Preview
        SizedBox.expand(
          child: CameraPreview(controller),
        ),
        
        // Overlay with guide
        Center(
          child: Container(
            width: 320,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.warmAmber, width: 3),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [AppTheme.warmGlow],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.electric_meter, size: 48, color: AppTheme.warmAmber.withOpacity(0.7)),
                const SizedBox(height: 8),
                Text(
                  'Position meter reading within frame',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                    backgroundColor: Colors.black45,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Instructions at top
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '📸 Ensure good lighting and clear focus\n🔢 Meter reading should be visible and sharp',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildOcrResultView() {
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
              height: 300,
            ),
          ),
          const SizedBox(height: 16),
          
          // OCR Results Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.text_fields, color: AppTheme.softTeal),
                      const SizedBox(width: 8),
                      Text(
                        'OCR Results',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.softTeal,
                        ),
                      ),
                    ],
                  ),
                  const Divider(),
                  
                  if (_extractedReading != null) ...[
                    Text('Meter Reading:', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: AppTheme.warmGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          _extractedReading.toString(),
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  if (_ocrResult != null) ...[
                    Text('Raw OCR Text:', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _ocrResult!,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                      ),
                    ),
                  ],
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
                  label: const Text('Retry'),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppTheme.warmAmber),
                    foregroundColor: AppTheme.warmAmber,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _extractedReading != null ? _useReading : null,
                  icon: const Icon(Icons.check),
                  label: const Text('Use Reading'),
                ),
              ),
            ],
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
    // Capture image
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
                Text('Processing image with OCR...'),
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
        'Could not extract text from image. Please try again with better lighting.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }
    
    // Extract meter reading
    final smartData = _ocrService.smartExtractMeterData(ocrText);
    final reading = smartData['reading'] as int?;
    
    setState(() {
      _ocrResult = ocrText;
      _extractedReading = reading;
    });
    
    if (reading == null) {
      Get.snackbar(
        'Extraction Warning',
        'Could not automatically extract meter reading. Please verify the raw OCR text.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }
  
  void _retryCapture() {
    setState(() {
      _capturedImagePath = null;
      _ocrResult = null;
      _extractedReading = null;
    });
  }
  
  void _useReading() {
    if (_extractedReading == null) return;
    
    // Return result to previous screen
    Get.back(result: {
      'reading': _extractedReading,
      'imagePath': _capturedImagePath,
      'ocrText': _ocrResult,
    });
    
    Get.snackbar(
      'Success',
      'Meter reading: $_extractedReading kWh',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.warmGold,
      colorText: Colors.black,
    );
  }
}
