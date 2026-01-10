/// Bill Summary Entity
/// Represents the complete electricity bill breakdown with all charges
class BillSummary {
  final String id;
  final String meterReadingId;
  final String provider;
  final int unitsConsumed;
  final DateTime billingDate;
  
  // Slab-based charges breakdown
  final Map<String, SlabCharge> slabCharges; // {'1_100': SlabCharge(...), '101_200': ...}
  final double totalElectricityCost;
  
  // Additional charges
  final double gstAmount;
  final double fpaAmount;
  final double incomeTaxAmount;
  
  // Final total
  final double grandTotal;
  
  // AI Analysis (from Gemini)
  final String? aiSummary; // Roman Urdu analysis
  final List<String>? aiRecommendations;
  
  const BillSummary({
    required this.id,
    required this.meterReadingId,
    required this.provider,
    required this.unitsConsumed,
    required this.billingDate,
    required this.slabCharges,
    required this.totalElectricityCost,
    required this.gstAmount,
    required this.fpaAmount,
    required this.incomeTaxAmount,
    required this.grandTotal,
    this.aiSummary,
    this.aiRecommendations,
  });
  
  /// Copy with method for immutability
  BillSummary copyWith({
    String? id,
    String? meterReadingId,
    String? provider,
    int? unitsConsumed,
    DateTime? billingDate,
    Map<String, SlabCharge>? slabCharges,
    double? totalElectricityCost,
    double? gstAmount,
    double? fpaAmount,
    double? incomeTaxAmount,
    double? grandTotal,
    String? aiSummary,
    List<String>? aiRecommendations,
  }) {
    return BillSummary(
      id: id ?? this.id,
      meterReadingId: meterReadingId ?? this.meterReadingId,
      provider: provider ?? this.provider,
      unitsConsumed: unitsConsumed ?? this.unitsConsumed,
      billingDate: billingDate ?? this.billingDate,
      slabCharges: slabCharges ?? this.slabCharges,
      totalElectricityCost: totalElectricityCost ?? this.totalElectricityCost,
      gstAmount: gstAmount ?? this.gstAmount,
      fpaAmount: fpaAmount ?? this.fpaAmount,
      incomeTaxAmount: incomeTaxAmount ?? this.incomeTaxAmount,
      grandTotal: grandTotal ?? this.grandTotal,
      aiSummary: aiSummary ?? this.aiSummary,
      aiRecommendations: aiRecommendations ?? this.aiRecommendations,
    );
  }
  
  /// Convert to map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'meterReadingId': meterReadingId,
      'provider': provider,
      'unitsConsumed': unitsConsumed,
      'billingDate': billingDate.toIso8601String(),
      'slabCharges': slabCharges.map((key, value) => MapEntry(key, value.toMap())),
      'totalElectricityCost': totalElectricityCost,
      'gstAmount': gstAmount,
      'fpaAmount': fpaAmount,
      'incomeTaxAmount': incomeTaxAmount,
      'grandTotal': grandTotal,
      'aiSummary': aiSummary,
      'aiRecommendations': aiRecommendations,
    };
  }
  
  /// Create from map
  factory BillSummary.fromMap(Map<String, dynamic> map) {
    return BillSummary(
      id: map['id'] as String,
      meterReadingId: map['meterReadingId'] as String,
      provider: map['provider'] as String,
      unitsConsumed: map['unitsConsumed'] as int,
      billingDate: DateTime.parse(map['billingDate'] as String),
      slabCharges: (map['slabCharges'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, SlabCharge.fromMap(value as Map<String, dynamic>)),
      ),
      totalElectricityCost: map['totalElectricityCost'] as double,
      gstAmount: map['gstAmount'] as double,
      fpaAmount: map['fpaAmount'] as double,
      incomeTaxAmount: map['incomeTaxAmount'] as double,
      grandTotal: map['grandTotal'] as double,
      aiSummary: map['aiSummary'] as String?,
      aiRecommendations: map['aiRecommendations'] != null 
          ? List<String>.from(map['aiRecommendations'] as List)
          : null,
    );
  }
  
  @override
  String toString() {
    return 'BillSummary(provider: $provider, units: $unitsConsumed, total: Rs $grandTotal)';
  }
}

/// Slab Charge Details
/// Represents charges for a specific consumption slab
class SlabCharge {
  final String slabRange; // e.g., "1-100", "101-200"
  final int units; // Units consumed in this slab
  final double ratePerUnit; // Rate for this slab (from Firebase)
  final double amount; // Total cost for this slab
  
  const SlabCharge({
    required this.slabRange,
    required this.units,
    required this.ratePerUnit,
    required this.amount,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'slabRange': slabRange,
      'units': units,
      'ratePerUnit': ratePerUnit,
      'amount': amount,
    };
  }
  
  factory SlabCharge.fromMap(Map<String, dynamic> map) {
    return SlabCharge(
      slabRange: map['slabRange'] as String,
      units: map['units'] as int,
      ratePerUnit: map['ratePerUnit'] as double,
      amount: map['amount'] as double,
    );
  }
}
