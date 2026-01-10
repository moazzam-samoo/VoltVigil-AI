/// App-wide constants
class AppConstants {
  // App Info
  static const String appName = 'VoltVigil AI';
  static const String appVersion = '1.0.0';
  
  // Database
  static const String isarDbName = 'voltvigil_db';
  
  // Regex Patterns
  static const String kwhReadingPattern = r'\b\d{5,7}\b';
  
  // Shared Preferences Keys
  static const String keyLanguage = 'language';
  static const String keyProvider = 'provider';
  static const String keyProtectedConsumer = 'protected_consumer';
  static const String keyLastSync = 'last_sync';
  
  // Firebase Remote Config Keys
  static const String configGstPercentage = 'gst_percentage';
  static const String configCurrentFpa = 'current_fpa';
  static const String configIncomeTaxThreshold = 'income_tax_threshold';
  static const String configIncomeTaxPercentage = 'income_tax_percentage';
  
  // Provider-specific slab keys (pattern: {provider}_slab_{range})
  static String getSlabKey(String provider, String range) {
    return '${provider.toLowerCase()}_slab_$range';
  }
  
  // Default Tax Values (Fallback)
  static const double defaultGst = 0.18; // 18%
  static const double defaultFpa = 3.5; // Rs 3.5 per unit
  static const int defaultIncomeTaxThreshold = 200; // units
  static const double defaultIncomeTax = 0.075; // 7.5%
  
  // Default Slabs (K-Electric as example)
  static const Map<String, double> defaultSlabs = {
    '1_100': 16.0,
    '101_200': 20.0,
    '201_300': 22.0,
    '301_700': 24.0,
    '700_plus': 30.0,
  };
  
  // Electricity Providers
  static const List<String> providers = [
    'HESCO',
    'KE',
    'LESCO',
    'FESCO',
    'MEPCO',
    'GEPCO',
    'PESCO',
    'IESCO',
    'QESCO',
    'SEPCO',
  ];
  
  // Image Storage
  static const String meterImagesFolder = 'meter_images';
  static const String pdfExportsFolder = 'pdf_exports';
  
  // API Configuration
  static const int apiTimeout = 30; // seconds
  static const int remoteConfigCacheExpiry = 3600; // 1 hour in seconds
}
