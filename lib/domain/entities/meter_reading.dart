/// Meter Reading Entity
/// Represents a single electricity meter reading
class MeterReading {
  final String id;
  final String provider; // KE, HESCO, LESCO, etc.
  final int currentReading; // kWh reading from meter
  final int previousReading; // Previous month's reading
  final DateTime readingDate;
  final String? imagePath; // Path to captured meter image
  final String consumerNumber; // Electricity consumer number
  
  const MeterReading({
    required this.id,
    required this.provider,
    required this.currentReading,
    required this.previousReading,
    required this.readingDate,
    this.imagePath,
    required this.consumerNumber,
  });
  
  /// Calculate total units consumed
  int get unitsConsumed => currentReading - previousReading;
  
  /// Copy with method for immutability
  MeterReading copyWith({
    String? id,
    String? provider,
    int? currentReading,
    int? previousReading,
    DateTime? readingDate,
    String? imagePath,
    String? consumerNumber,
  }) {
    return MeterReading(
      id: id ?? this.id,
      provider: provider ?? this.provider,
      currentReading: currentReading ?? this.currentReading,
      previousReading: previousReading ?? this.previousReading,
      readingDate: readingDate ?? this.readingDate,
      imagePath: imagePath ?? this.imagePath,
      consumerNumber: consumerNumber ?? this.consumerNumber,
    );
  }
  
  /// Convert to map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'provider': provider,
      'currentReading': currentReading,
      'previousReading': previousReading,
      'readingDate': readingDate.toIso8601String(),
      'imagePath': imagePath,
      'consumerNumber': consumerNumber,
    };
  }
  
  /// Create from map
  factory MeterReading.fromMap(Map<String, dynamic> map) {
    return MeterReading(
      id: map['id'] as String,
      provider: map['provider'] as String,
      currentReading: map['currentReading'] as int,
      previousReading: map['previousReading'] as int,
      readingDate: DateTime.parse(map['readingDate'] as String),
      imagePath: map['imagePath'] as String?,
      consumerNumber: map['consumerNumber'] as String,
    );
  }
  
  @override
  String toString() {
    return 'MeterReading(id: $id, provider: $provider, units: $unitsConsumed, date: ${readingDate.toString().split(' ')[0]})';
  }
}
