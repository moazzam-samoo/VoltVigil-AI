import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:voltvigil_ai/core/utils/constants.dart';

/// Firebase Remote Config Service
/// Fetches and manages dynamic tax slabs and rates
class FirebaseConfigService {
  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;
  
  /// Initialize Remote Config with default values and settings
  Future<void> initialize() async {
    try {
      // Set config settings
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: Duration(seconds: AppConstants.apiTimeout),
          minimumFetchInterval: Duration(seconds: AppConstants.remoteConfigCacheExpiry),
        ),
      );
      
      // Set default values
      await _remoteConfig.setDefaults(_getDefaultValues());
      
      // Fetch and activate latest config
      await fetchAndActivate();
    } catch (e) {
      print('Error initializing Firebase Remote Config: $e');
      // App will use default values if remote config fails
    }
  }
  
  /// Fetch latest config from Firebase and activate it
  Future<bool> fetchAndActivate() async {
    try {
      final bool updated = await _remoteConfig.fetchAndActivate();
      if (updated) {
        print('Remote Config updated successfully');
      } else {
        print('Remote Config already up to date');
      }
      return updated;
    } catch (e) {
      print('Error fetching Remote Config: $e');
      return false;
    }
  }
  
  /// Get last fetch time
  DateTime get lastFetchTime => _remoteConfig.lastFetchTime;
  
  /// Get last fetch status
  RemoteConfigFetchStatus get lastFetchStatus => _remoteConfig.lastFetchStatus;
  
  // ==================== Tax Parameters ====================
  
  /// Get GST percentage
  double get gstPercentage {
    return _remoteConfig.getDouble(AppConstants.configGstPercentage);
  }
  
  /// Get current FPA (Fuel Price Adjustment) rate
  double get currentFpa {
    return _remoteConfig.getDouble(AppConstants.configCurrentFpa);
  }
  
  /// Get income tax threshold (units)
  int get incomeTaxThreshold {
    return _remoteConfig.getInt(AppConstants.configIncomeTaxThreshold);
  }
  
  /// Get income tax percentage
  double get incomeTaxPercentage {
    return _remoteConfig.getDouble(AppConstants.configIncomeTaxPercentage);
  }
  
  // ==================== Provider Slabs ====================
  
  /// Get electricity slab rate for a specific provider and range
  /// 
  /// Example: getSlabRate('KE', '1_100') returns rate for K-Electric 1-100 units
  double getSlabRate(String provider, String range) {
    final String key = AppConstants.getSlabKey(provider, range);
    final double rate = _remoteConfig.getDouble(key);
    
    // If remote config doesn't have this key, return default
    if (rate == 0.0) {
      return AppConstants.defaultSlabs[range] ?? 20.0;
    }
    
    return rate;
  }
  
  /// Get all slab rates for a specific provider
  /// Returns a map: {'1_100': 16.0, '101_200': 20.0, ...}
  Map<String, double> getAllSlabs(String provider) {
    return {
      '1_100': getSlabRate(provider, '1_100'),
      '101_200': getSlabRate(provider, '101_200'),
      '201_300': getSlabRate(provider, '201_300'),
      '301_700': getSlabRate(provider, '301_700'),
      '700_plus': getSlabRate(provider, '700_plus'),
    };
  }
  
  // ==================== Default Values ====================
  
  /// Get default values map for Remote Config
  Map<String, dynamic> _getDefaultValues() {
    final Map<String, dynamic> defaults = {
      // Tax parameters
      AppConstants.configGstPercentage: AppConstants.defaultGst,
      AppConstants.configCurrentFpa: AppConstants.defaultFpa,
      AppConstants.configIncomeTaxThreshold: AppConstants.defaultIncomeTaxThreshold,
      AppConstants.configIncomeTaxPercentage: AppConstants.defaultIncomeTax,
    };
    
    // Add default slabs for all providers
    for (String provider in AppConstants.providers) {
      for (String range in AppConstants.defaultSlabs.keys) {
        final String key = AppConstants.getSlabKey(provider, range);
        defaults[key] = AppConstants.defaultSlabs[range];
      }
    }
    
    return defaults;
  }
  
  /// Get a summary of current config values (for settings screen)
  Map<String, dynamic> getConfigSummary() {
    return {
      'gst_percentage': gstPercentage,
      'current_fpa': currentFpa,
      'income_tax_threshold': incomeTaxThreshold,
      'income_tax_percentage': incomeTaxPercentage,
      'last_fetch': lastFetchTime.toString(),
      'fetch_status': lastFetchStatus.toString(),
    };
  }
}
