import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

/// Camera Service for capturing meter images
class CameraService extends GetxController {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  final RxBool isInitialized = false.obs;
  final RxBool isProcessing = false.obs;
  final RxString error = ''.obs;
  
  CameraController? get controller => _controller;
  List<CameraDescription> get cameras => _cameras;
  
  @override
  void onInit() {
    super.onInit();
    initializeCamera();
  }
  
  @override
  void onClose() {
    _controller?.dispose();
    super.onClose();
  }
  
  /// Initialize camera with proper permissions
  Future<void> initializeCamera() async {
    try {
      error.value = '';
      
      // Request camera permission
      final permissionStatus = await Permission.camera.request();
      if (!permissionStatus.isGranted) {
        error.value = 'Camera permission denied';
        return;
      }
      
      // Get available cameras
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        error.value = 'No cameras found';
        return;
      }
      
      // Use back camera by default (first camera is usually back)
      final backCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );
      
      // Initialize camera controller
      _controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      
      await _controller!.initialize();
      isInitialized.value = true;
      
      if (kDebugMode) {
        print('Camera initialized successfully');
      }
    } catch (e) {
      error.value = 'Failed to initialize camera: $e';
      isInitialized.value = false;
      if (kDebugMode) {
        print('Camera initialization error: $e');
      }
    }
  }
  
  /// Capture image and return file path
  Future<String?> captureImage() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      error.value = 'Camera not initialized';
      return null;
    }
    
    try {
      isProcessing.value = true;
      error.value = '';
      
      // Capture image
      final XFile image = await _controller!.takePicture();
      
      // Save to app directory
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String meterImagesDir = '${appDir.path}/meter_images';
      await Directory(meterImagesDir).create(recursive: true);
      
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String fileName = 'meter_$timestamp.jpg';
      final String filePath = '$meterImagesDir/$fileName';
      
      // Copy image to permanent location
      await File(image.path).copy(filePath);
      
      if (kDebugMode) {
        print('Image captured: $filePath');
      }
      
      isProcessing.value = false;
      return filePath;
    } catch (e) {
      error.value = 'Failed to capture image: $e';
      isProcessing.value = false;
      if (kDebugMode) {
        print('Image capture error: $e');
      }
      return null;
    }
  }
  
  /// Switch between front and back camera
  Future<void> switchCamera() async {
    if (_cameras.length < 2) return;
    
    try {
      final currentLens = _controller?.description.lensDirection;
      final newCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection != currentLens,
        orElse: () => _cameras.first,
      );
      
      await _controller?.dispose();
      _controller = CameraController(
        newCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      
      await _controller!.initialize();
      isInitialized.value = true;
    } catch (e) {
      error.value = 'Failed to switch camera: $e';
      if (kDebugMode) {
        print('Camera switch error: $e');
      }
    }
  }
  
  /// Toggle flash mode
  Future<void> toggleFlash() async {
    if (_controller == null) return;
    
    try {
      final currentMode = _controller!.value.flashMode;
      final newMode = currentMode == FlashMode.off ? FlashMode.torch : FlashMode.off;
      await _controller!.setFlashMode(newMode);
    } catch (e) {
      if (kDebugMode) {
        print('Flash toggle error: $e');
      }
    }
  }
}
