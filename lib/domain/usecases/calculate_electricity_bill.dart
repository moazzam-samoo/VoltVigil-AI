import 'package:voltvigil_ai/domain/entities/bill_summary.dart';
import 'package:voltvigil_ai/domain/entities/meter_reading.dart';
import 'package:voltvigil_ai/services/firebase_config_service.dart';

/// Bill Calculator Service
/// Calculates electricity bill using dynamic slab rates from Firebase Remote Config
class BillCalculatorService {
  final FirebaseConfigService _firebaseConfig;
  
  BillCalculatorService(this._firebaseConfig);
  
  /// Calculate complete bill summary from meter reading
  BillSummary calculateBill(MeterReading reading) {
    final unitsConsumed = reading.unitsConsumed;
    final provider = reading.provider.toUpperCase();
    
    // Step 1: Calculate slab-based electricity cost
    final slabCharges = _calculateSlabCharges(provider, unitsConsumed);
    final totalElectricityCost = slabCharges.values
        .fold<double>(0, (sum, charge) => sum + charge.amount);
    
    // Step 2: Calculate GST
    final gstPercentage = _firebaseConfig.gstPercentage;
    final gstAmount = totalElectricityCost * gstPercentage;
    
    // Step 3: Calculate FPA (Fuel Price Adjustment)
    final fpaRate = _firebaseConfig.currentFpa;
    final fpaAmount = unitsConsumed * fpaRate;
    
    // Step 4: Calculate Income Tax (if applicable)
    final incomeTaxThreshold = _firebaseConfig.incomeTaxThreshold;
    final incomeTaxPercentage = _firebaseConfig.incomeTaxPercentage;
    final subtotal = totalElectricityCost + gstAmount + fpaAmount;
    final incomeTaxAmount = unitsConsumed > incomeTaxThreshold 
        ? subtotal * incomeTaxPercentage 
        : 0.0;
    
    // Step 5: Calculate Grand Total
    final grandTotal = subtotal + incomeTaxAmount;
    
    return BillSummary(
      id: 'bill_${reading.id}',
      meterReadingId: reading.id,
      provider: provider,
      unitsConsumed: unitsConsumed,
      billingDate: reading.readingDate,
      slabCharges: slabCharges,
      totalElectricityCost: totalElectricityCost,
      gstAmount: gstAmount,
      fpaAmount: fpaAmount,
      incomeTaxAmount: incomeTaxAmount,
      grandTotal: grandTotal,
    );
  }
  
  /// Calculate charges for each consumption slab
  Map<String, SlabCharge> _calculateSlabCharges(String provider, int totalUnits) {
    final Map<String, SlabCharge> charges = {};
    int remainingUnits = totalUnits;
    
    // Define slab ranges and their unit limits
    final slabs = [
      {'range': '1-100', 'key': '1_100', 'limit': 100},
      {'range': '101-200', 'key': '101_200', 'limit': 100},
      {'range': '201-300', 'key': '201_300', 'limit': 100},
      {'range': '301-700', 'key': '301_700', 'limit': 400},
      {'range': '700+', 'key': '700_plus', 'limit': null}, // No limit for last slab
    ];
    
    for (var slab in slabs) {
      if (remainingUnits <= 0) break;
      
      final slabKey = slab['key'] as String;
      final slabRange = slab['range'] as String;
      final slabLimit = slab['limit'] as int?;
      
      // Get rate from Firebase Remote Config
      final ratePerUnit = _firebaseConfig.getSlabRate(provider, slabKey);
      
      // Calculate units for this slab
      final int unitsInSlab;
      if (slabLimit == null) {
        // Last slab - all remaining units
        unitsInSlab = remainingUnits;
      } else {
        // Take minimum of remaining units or slab limit
        unitsInSlab = remainingUnits > slabLimit ? slabLimit : remainingUnits;
      }
      
      // Calculate amount for this slab
      final amount = unitsInSlab * ratePerUnit;
      
      charges[slabKey] = SlabCharge(
        slabRange: slabRange,
        units: unitsInSlab,
        ratePerUnit: ratePerUnit,
        amount: amount,
      );
      
      remainingUnits -= unitsInSlab;
    }
    
    return charges;
  }
  
  /// Get detailed bill breakdown as a formatted string
  String getDetailedBreakdown(BillSummary bill) {
    final buffer = StringBuffer();
    
    buffer.writeln('=== BILL BREAKDOWN ===');
    buffer.writeln('Provider: ${bill.provider}');
    buffer.writeln('Units Consumed: ${bill.unitsConsumed}');
    buffer.writeln('Billing Date: ${bill.billingDate.toString().split(' ')[0]}');
    buffer.writeln();
    
    buffer.writeln('--- Slab Charges ---');
    bill.slabCharges.forEach((key, charge) {
      buffer.writeln(
        '${charge.slabRange} units: ${charge.units} @ Rs ${charge.ratePerUnit.toStringAsFixed(2)}/unit = Rs ${charge.amount.toStringAsFixed(2)}'
      );
    });
    buffer.writeln('Electricity Cost: Rs ${bill.totalElectricityCost.toStringAsFixed(2)}');
    buffer.writeln();
    
    buffer.writeln('--- Additional Charges ---');
    buffer.writeln('GST (${(_firebaseConfig.gstPercentage * 100).toStringAsFixed(0)}%): Rs ${bill.gstAmount.toStringAsFixed(2)}');
    buffer.writeln('FPA (Rs ${_firebaseConfig.currentFpa.toStringAsFixed(2)}/unit): Rs ${bill.fpaAmount.toStringAsFixed(2)}');
    if (bill.incomeTaxAmount > 0) {
      buffer.writeln('Income Tax (${(_firebaseConfig.incomeTaxPercentage * 100).toStringAsFixed(1)}%): Rs ${bill.incomeTaxAmount.toStringAsFixed(2)}');
    }
    buffer.writeln();
    
    buffer.writeln('=== GRAND TOTAL: Rs ${bill.grandTotal.toStringAsFixed(2)} ===');
    
    return buffer.toString();
  }
}
