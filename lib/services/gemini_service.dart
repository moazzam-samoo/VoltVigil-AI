import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:voltvigil_ai/domain/entities/bill_summary.dart';

/// Gemini AI Service for intelligent bill analysis
class GeminiService extends GetxController {
  GenerativeModel? _model;
  final RxBool isProcessing = false.obs;
  final RxString error = ''.obs;
  
  // Your API key - In production, this should be stored securely
  static const String _apiKey = 'AIzaSyDCRu4X6tJ_pS3b7qSXO8kEXxHEXAMPLE'; // Replace with actual key
  
  @override
  void onInit() {
    super.onInit();
    _initializeGemini();
  }
  
  void _initializeGemini() {
    try {
      _model = GenerativeModel(
        model: 'gemini-pro',
        apiKey: _apiKey,
      );
      
      if (kDebugMode) {
        print('Gemini AI initialized successfully');
      }
    } catch (e) {
      error.value = 'Failed to initialize Gemini: $e';
      if (kDebugMode) {
        print('Gemini initialization error: $e');
      }
    }
  }
  
  /// Generate bill analysis in Roman Urdu
  Future<Map<String, dynamic>> analyzeBill(BillSummary bill) async {
    if (_model == null) {
      _initializeGemini();
      if (_model == null) {
        return {
          'success': false,
          'error': 'Gemini AI not initialized',
        };
      }
    }
    
    try {
      isProcessing.value = true;
      error.value = '';
      
      final prompt = _buildAnalysisPrompt(bill);
      
      if (kDebugMode) {
        print('Sending prompt to Gemini...');
      }
      
      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);
      
      if (response.text == null || response.text!.isEmpty) {
        throw Exception('Empty response from Gemini');
      }
      
      if (kDebugMode) {
        print('Gemini Response: ${response.text}');
      }
      
      // Parse response
      final analysis = _parseResponse(response.text!);
      
      isProcessing.value = false;
      return {
        'success': true,
        'summary': analysis['summary'],
        'recommendations': analysis['recommendations'],
        'rawResponse': response.text,
      };
    } catch (e) {
      error.value = 'Analysis failed: $e';
      isProcessing.value = false;
      
      if (kDebugMode) {
        print('Gemini analysis error: $e');
      }
      
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
  
  String _buildAnalysisPrompt(BillSummary bill) {
    return '''
You are an electricity bill auditor for Pakistan. Analyze this bill and provide insights in Roman Urdu (Urdu written in English/Latin script).

BILL DETAILS:
- Provider: ${bill.provider}
- Units Consumed: ${bill.unitsConsumed} kWh
- Billing Date: ${bill.billingDate.toString().split(' ')[0]}
- Electricity Cost: Rs ${bill.totalElectricityCost.toStringAsFixed(2)}
- GST: Rs ${bill.gstAmount.toStringAsFixed(2)}
- FPA (Fuel Price Adjustment): Rs ${bill.fpaAmount.toStringAsFixed(2)}
- Income Tax: Rs ${bill.incomeTaxAmount.toStringAsFixed(2)}
- Grand Total: Rs ${bill.grandTotal.toStringAsFixed(2)}

SLAB BREAKDOWN:
${_formatSlabBreakdown(bill)}

INSTRUCTIONS:
1. Provide a brief 2-3 line summary in Roman Urdu explaining the bill
2. Give 3-4 practical recommendations to reduce electricity costs
3. Identify if consumption is high, medium, or low for Pakistani standards
4. Suggest optimal usage patterns

FORMAT YOUR RESPONSE AS:
SUMMARY:
[Your Roman Urdu summary here]

RECOMMENDATIONS:
1. [First recommendation]
2. [Second recommendation]
3. [Third recommendation]
4. [Fourth recommendation if applicable]

Keep language simple and conversational in Roman Urdu. Use phrases like "aapki bijli ka bill", "units ziada hain", "paise bachane ke liye", etc.
''';
  }
  
  String _formatSlabBreakdown(BillSummary bill) {
    final buffer = StringBuffer();
    bill.slabCharges.forEach((key, charge) {
      buffer.writeln(
        '- ${charge.slabRange} units: ${charge.units} units @ Rs ${charge.ratePerUnit}/unit = Rs ${charge.amount.toStringAsFixed(2)}'
      );
    });
    return buffer.toString();
  }
  
  Map<String, dynamic> _parseResponse(String response) {
    final lines = response.split('\n');
    String summary = '';
    final recommendations = <String>[];
    
    bool inSummary = false;
    bool inRecommendations = false;
    
    for (final line in lines) {
      final trimmed = line.trim();
      
      if (trimmed.toUpperCase().contains('SUMMARY:')) {
        inSummary = true;
        inRecommendations = false;
        continue;
      } else if (trimmed.toUpperCase().contains('RECOMMENDATION')) {
        inSummary = false;
        inRecommendations = true;
        continue;
      }
      
      if (inSummary && trimmed.isNotEmpty) {
        summary += trimmed + ' ';
      } else if (inRecommendations && trimmed.isNotEmpty) {
        // Extract numbered recommendations
        final match = RegExp(r'^\d+\.\s*(.+)').firstMatch(trimmed);
        if (match != null) {
          recommendations.add(match.group(1)!.trim());
        } else if (trimmed.startsWith('-')) {
          recommendations.add(trimmed.substring(1).trim());
        }
      }
    }
    
    return {
      'summary': summary.trim(),
      'recommendations': recommendations,
    };
  }
  
  /// Quick analysis for demo/testing without API call
  Map<String, dynamic> getMockAnalysis(BillSummary bill) {
    final usageLevel = bill.unitsConsumed < 200 
        ? 'kam' 
        : bill.unitsConsumed < 500 
            ? 'normal' 
            : 'ziada';
    
    return {
      'success': true,
      'summary': 'Aapki bijli ka bill Rs ${bill.grandTotal.toStringAsFixed(0)} hai. '
                'Is mahine aapne ${bill.unitsConsumed} units istemal kiye hain jo ke $usageLevel hain. '
                'FPA charges ${bill.fpaAmount.toStringAsFixed(0)} rupay extra lag gaye hain.',
      'recommendations': [
        'AC ka temperature 24-26 degree par rakhein taake bijli kam lage',
        'Energy saver bulbs (LED) istemal karein purane bulbs ki jagah',
        'Din mein natural roshni ka faida uthayein, lights band rakhein',
        'Fridge ka door jaldi band karein aur temperature check karein',
      ],
    };
  }
}
