import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:voltvigil_ai/domain/entities/electricity_bill_data.dart';

/// Bill Parser Service
/// Extracts structured data from electricity bill OCR text
class BillParserService extends GetxController {
  
  /// Parse electricity bill from OCR text
  ElectricityBillData parseBill(String ocrText) {
    if (kDebugMode) {
      print('=== PARSING BILL ===');
      print('OCR Text Length: ${ocrText.length}');
    }
    
    final data = <String, dynamic>{};
    
    // Detect provider
    final provider = _detectProvider(ocrText);
    data['provider'] = provider;
    
    // Extract consumer number
    final consumerNumber = _extractConsumerNumber(ocrText);
    data['consumerNumber'] = consumerNumber;
    
    // Extract reference number
    final referenceNumber = _extractReferenceNumber(ocrText);
    data['referenceNumber'] = referenceNumber;
    
    // Extract billing month
    final billingMonth = _extractBillingMonth(ocrText);
    data['billingMonth'] = billingMonth;
    
    // Extract due date
    final dueDate = _extractDueDate(ocrText);
    data['dueDate'] = dueDate;
    
    // Extract readings
    final readings = _extractReadings(ocrText);
    data['currentReading'] = readings['current'];
    data['previousReading'] = readings['previous'];
    
    // Extract units consumed
    final unitsConsumed = _extractUnitsConsumed(ocrText);
    data['unitsConsumed'] = unitsConsumed;
    
    // Extract amount due
    final amountDue = _extractAmountDue(ocrText);
    data['amountDue'] = amountDue;
    
    // Extract address
    final address = _extractAddress(ocrText);
    data['address'] = address;
    
    if (kDebugMode) {
      print('Parsed Data: $data');
    }
    
    return ElectricityBillData(
      consumerNumber: consumerNumber,
      referenceNumber: referenceNumber,
      billingMonth: billingMonth,
      dueDate: dueDate,
      currentReading: readings['current'],
      previousReading: readings['previous'],
      unitsConsumed: unitsConsumed,
      amountDue: amountDue,
      provider: provider,
      address: address,
      rawData: data,
    );
  }
  
  /// Detect electricity provider
  String? _detectProvider(String text) {
    final lowerText = text.toLowerCase();
    
    if (lowerText.contains('hesco') || lowerText.contains('hyderabad electric')) {
      return 'HESCO';
    } else if (lowerText.contains('k-electric') || lowerText.contains('k electric')) {
      return 'KE';
    } else if (lowerText.contains('lesco') || lowerText.contains('lahore electric')) {
      return 'LESCO';
    } else if (lowerText.contains('fesco') || lowerText.contains('faisalabad')) {
      return 'FESCO';
    } else if (lowerText.contains('mepco') || lowerText.contains('multan')) {
      return 'MEPCO';
    } else if (lowerText.contains('gepco') || lowerText.contains('gujranwala')) {
      return 'GEPCO';
    } else if (lowerText.contains('pesco') || lowerText.contains('peshawar')) {
      return 'PESCO';
    } else if (lowerText.contains('iesco') || lowerText.contains('islamabad')) {
      return 'IESCO';
    } else if (lowerText.contains('qesco') || lowerText.contains('quetta')) {
      return 'QESCO';
    } else if (lowerText.contains('sepco') || lowerText.contains('sukkur')) {
      return 'SEPCO';
    }
    
    return null;
  }
  
  /// Extract consumer number (e.g., 1731037960)
  String? _extractConsumerNumber(String text) {
    // Look for "CONSUMER ID" or "CONSUMER NO" patterns
    final patterns = [
      RegExp(r'CONSUMER\s*(?:ID|NO|NUMBER)[\s:]*(\d{8,12})', caseSensitive: false),
      RegExp(r'CONSUMER[\s:]*(\d{8,12})', caseSensitive: false),
      RegExp(r'A/C\s*NO[\s:]*(\d{8,12})', caseSensitive: false),
    ];
    
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(1);
      }
    }
    
    return null;
  }
  
  /// Extract reference number
  String? _extractReferenceNumber(String text) {
    final patterns = [
      RegExp(r'REFERENCE\s*(?:NO|NUMBER)[\s:]*([A-Z0-9\-]+)', caseSensitive: false),
      RegExp(r'REF[\s:]*([A-Z0-9\-]+)', caseSensitive: false),
    ];
    
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final ref = match.group(1);
        if (ref != null && ref.length > 5) {
          return ref;
        }
      }
    }
    
    return null;
  }
  
  /// Extract billing month (e.g., DEC-25)
  String? _extractBillingMonth(String text) {
    final patterns = [
      RegExp(r'BILL\s*MONTH[\s:]*([A-Z]{3}-\d{2})', caseSensitive: false),
      RegExp(r'BILLING\s*PERIOD[\s:]*([A-Z]{3}\s*\d{2,4})', caseSensitive: false),
      RegExp(r'(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)[\s-]*(\d{2,4})', caseSensitive: false),
    ];
    
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(0)?.toUpperCase();
      }
    }
    
    return null;
  }
  
  /// Extract due date
  String? _extractDueDate(String text) {
    final patterns = [
      RegExp(r'DUE\s*DATE[\s:]*(\d{1,2}\s*[A-Z]{3}\s*\d{2,4})', caseSensitive: false),
      RegExp(r'PAYABLE\s*(?:BY|BEFORE)[\s:]*(\d{1,2}\s*[A-Z]{3}\s*\d{2,4})', caseSensitive: false),
      RegExp(r'(\d{1,2}\s*JAN|\d{1,2}\s*FEB|\d{1,2}\s*MAR|\d{1,2}\s*APR|\d{1,2}\s*MAY|\d{1,2}\s*JUN|\d{1,2}\s*JUL|\d{1,2}\s*AUG|\d{1,2}\s*SEP|\d{1,2}\s*OCT|\d{1,2}\s*NOV|\d{1,2}\s*DEC)\s*\d{2,4}', caseSensitive: false),
    ];
    
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(1)?.toUpperCase() ?? match.group(0)?.toUpperCase();
      }
    }
    
    return null;
  }
  
  /// Extract current and previous readings
  Map<String, int?> _extractReadings(String text) {
    int? currentReading;
    int? previousReading;
    
    // Look for "CURRENT READING" and "PREVIOUS READING" patterns
    final currentPattern = RegExp(r'CURRENT\s*READING[\s:]*(\d{4,8})', caseSensitive: false);
    final previousPattern = RegExp(r'PREVIOUS\s*READING[\s:]*(\d{4,8})', caseSensitive: false);
    
    final currentMatch = currentPattern.firstMatch(text);
    if (currentMatch != null) {
      currentReading = int.tryParse(currentMatch.group(1)!);
    }
    
    final previousMatch = previousPattern.firstMatch(text);
    if (previousMatch != null) {
      previousReading = int.tryParse(previousMatch.group(1)!);
    }
    
    return {
      'current': currentReading,
      'previous': previousReading,
    };
  }
  
  /// Extract units consumed
  int? _extractUnitsConsumed(String text) {
    final patterns = [
      RegExp(r'UNITS\s*CONSUMED[\s:]*(\d{1,6})', caseSensitive: false),
      RegExp(r'CONSUMPTION[\s:]*(\d{1,6})\s*(?:UNITS|KWH)', caseSensitive: false),
      RegExp(r'(\d{1,6})\s*UNITS', caseSensitive: false),
    ];
    
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final units = int.tryParse(match.group(1)!);
        if (units != null && units > 0 && units < 100000) {
          return units;
        }
      }
    }
    
    return null;
  }
  
  /// Extract amount due
  double? _extractAmountDue(String text) {
    final patterns = [
      RegExp(r'TOTAL[\s:]*(?:RS\.?|PKR)?\s*(\d{1,8}(?:\.\d{2})?)', caseSensitive: false),
      RegExp(r'AMOUNT\s*DUE[\s:]*(?:RS\.?|PKR)?\s*(\d{1,8}(?:\.\d{2})?)', caseSensitive: false),
      RegExp(r'PAYABLE[\s:]*(?:RS\.?|PKR)?\s*(\d{1,8}(?:\.\d{2})?)', caseSensitive: false),
    ];
    
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final amount = double.tryParse(match.group(1)!);
        if (amount != null && amount > 0 && amount < 1000000) {
          return amount;
        }
      }
    }
    
    return null;
  }
  
  /// Extract address
  String? _extractAddress(String text) {
    // Look for address patterns (simplified)
    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].toLowerCase();
      if (line.contains('address') && i + 1 < lines.length) {
        return lines[i + 1].trim();
      }
    }
    
    return null;
  }
}
