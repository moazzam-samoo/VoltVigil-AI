/// Electricity Bill Data Model
/// Extracted from bill image via OCR
class ElectricityBillData {
  final String? consumerNumber;
  final String? referenceNumber;
  final String? billingMonth;
  final String? dueDate;
  final int? currentReading;
  final int? previousReading;
  final int? unitsConsumed;
  final double? amountDue;
  final String? provider;
  final String? address;
  final Map<String, dynamic>? rawData; // All extracted data
  
  const ElectricityBillData({
    this.consumerNumber,
    this.referenceNumber,
    this.billingMonth,
    this.dueDate,
    this.currentReading,
    this.previousReading,
    this.unitsConsumed,
    this.amountDue,
    this.provider,
    this.address,
    this.rawData,
  });
  
  bool get isValid => consumerNumber != null && 
                     (currentReading != null || unitsConsumed != null);
  
  @override
  String toString() {
    return '''
ElectricityBillData(
  Consumer: $consumerNumber
  Provider: $provider
  Month: $billingMonth
  Units: $unitsConsumed
  Current: $currentReading
  Previous: $previousReading
  Amount: Rs $amountDue
  Due: $dueDate
)''';
  }
  
  Map<String, dynamic> toMap() {
    return {
      'consumerNumber': consumerNumber,
      'referenceNumber': referenceNumber,
      'billingMonth': billingMonth,
      'dueDate': dueDate,
      'currentReading': currentReading,
      'previousReading': previousReading,
      'unitsConsumed': unitsConsumed,
      'amountDue': amountDue,
      'provider': provider,
      'address': address,
      'rawData': rawData,
    };
  }
}
