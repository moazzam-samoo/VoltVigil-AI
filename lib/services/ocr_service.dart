import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// OCR Service using Google ML Kit for text recognition
class OcrService extends GetxController {
  final TextRecognizer _textRecognizer = TextRecognizer();
  final RxBool isProcessing = false.obs;
  final RxString error = ''.obs;
  
  @override
  void onClose() {
    _textRecognizer.close();
    super.onClose();
  }
  
  /// Extract text from image using ML Kit
  Future<String?> extractTextFromImage(String imagePath) async {
    try {
      isProcessing.value = true;
      error.value = '';
      
      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      if (kDebugMode) {
        print('OCR Result: ${recognizedText.text}');
      }
      
      isProcessing.value = false;
      return recognizedText.text;
    } catch (e) {
      error.value = 'OCR failed: $e';
      isProcessing.value = false;
      if (kDebugMode) {
        print('OCR error: $e');
      }
      return null;
    }
  }
  
  /// Extract meter reading from OCR text
  /// Looks for the largest number in the text (typically the meter reading)
  int? extractMeterReading(String ocrText) {
    try {
      // Remove all whitespace and newlines
      final cleanText = ocrText.replaceAll(RegExp(r'\s+'), '');
      
      // Find all sequences of digits
      final digitMatches = RegExp(r'\d+').allMatches(cleanText);
      
      if (digitMatches.isEmpty) {
        if (kDebugMode) {
          print('No numbers found in OCR text');
        }
        return null;
      }
      
      // Get all numbers and find the largest one
      // Meter readings are typically the largest number on the meter
      final numbers = digitMatches
          .map((match) => int.parse(match.group(0)!))
          .toList()
        ..sort((a, b) => b.compareTo(a)); // Sort descending
      
      final meterReading = numbers.first;
      
      if (kDebugMode) {
        print('Found numbers: $numbers');
        print('Extracted meter reading: $meterReading');
      }
      
      // Validate meter reading (should be reasonable - between 100 and 999999999)
      if (meterReading < 100 || meterReading > 999999999) {
        error.value = 'Invalid meter reading: $meterReading';
        return null;
      }
      
      return meterReading;
    } catch (e) {
      error.value = 'Failed to extract meter reading: $e';
      if (kDebugMode) {
        print('Meter reading extraction error: $e');
      }
      return null;
    }
  }
  
  /// Get detailed OCR result with text blocks
  Future<RecognizedText?> getDetailedOcrResult(String imagePath) async {
    try {
      isProcessing.value = true;
      error.value = '';
      
      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      if (kDebugMode) {
        print('OCR Blocks: ${recognizedText.blocks.length}');
        for (final block in recognizedText.blocks) {
          print('Block text: ${block.text}');
          print('Block confidence: ${block.boundingBox}');
        }
      }
      
      isProcessing.value = false;
      return recognizedText;
    } catch (e) {
      error.value = 'Detailed OCR failed: $e';
      isProcessing.value = false;
      if (kDebugMode) {
        print('Detailed OCR error: $e');
      }
      return null;
    }
  }
  
  /// Smart extraction considering meter context
  /// Looks for patterns like "kWh", "READING", etc. near numbers
  Map<String, dynamic> smartExtractMeterData(String ocrText) {
    final result = <String, dynamic>{
      'reading': null,
      'confidence': 'low',
      'rawText': ocrText,
    };
    
    try {
      final lines = ocrText.split('\n');
      int? bestReading;
      String confidence = 'low';
      
      for (final line in lines) {
        final lowerLine = line.toLowerCase();
        
        // Look for context keywords
        final hasContext = lowerLine.contains('kwh') ||
            lowerLine.contains('reading') ||
            lowerLine.contains('meter') ||
            lowerLine.contains('total');
        
        // Extract numbers from this line
        final numbers = RegExp(r'\d+').allMatches(line);
        
        if (numbers.isNotEmpty) {
          final lineNumber = int.parse(numbers.first.group(0)!);
          
          // Higher confidence if context keywords are present
          if (hasContext && lineNumber >= 100) {
            bestReading = lineNumber;
            confidence = 'high';
            break;
          } else if (lineNumber >= 100 && lineNumber <= 999999999) {
            bestReading ??= lineNumber;
            confidence = 'medium';
          }
        }
      }
      
      result['reading'] = bestReading ?? extractMeterReading(ocrText);
      result['confidence'] = confidence;
      
      if (kDebugMode) {
        print('Smart extraction result: $result');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Smart extraction error: $e');
      }
    }
    
    return result;
  }
}
