import 'package:get/get.dart';

/// VoltVigil AI Translations
/// Supports English (en_US) and Urdu (ur_PK)
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': enUS,
        'ur_PK': urPK,
      };

  // English Translations
  static const Map<String, String> enUS = {
    // App Name
    'app_name': 'VoltVigil AI',
    'app_tagline': 'Your Smart Electricity Bill Auditor',
    
    // Navigation
    'nav_dashboard': 'Dashboard',
    'nav_scan': 'Scan Meter',
    'nav_history': 'History',
    'nav_settings': 'Settings',
    
    // Dashboard
    'dashboard_title': 'Dashboard',
    'current_status': 'Current Status',
    'last_reading': 'Last Reading',
    'units_consumed': 'Units Consumed',
    'estimated_cost': 'Estimated Cost',
    'no_readings': 'No readings yet',
    'scan_first_meter': 'Scan your first meter to get started',
    'ai_audit': 'AI Audit',
    'view_details': 'View Details',
    
    // Scanner
    'scan_meter': 'Scan Meter',
    'scanning': 'Scanning...',
    'point_camera': 'Point camera at your electricity meter',
    'looking_for_reading': 'Looking for kWh reading...',
    'reading_detected': 'Reading Detected!',
    'confirm_reading': 'Confirm Reading',
    'detected_value': 'Detected Value',
    'manual_entry': 'Or enter manually',
    'confirm': 'Confirm',
    'cancel': 'Cancel',
    'retake': 'Retake',
    
    // Bill Calculation
    'bill_breakdown': 'Bill Breakdown',
    'base_cost': 'Base Cost',
    'gst': 'GST',
    'fpa': 'FPA',
    'income_tax': 'Income Tax',
    'total_bill': 'Total Bill',
    'slab_details': 'Slab Details',
    
    // History
    'history_title': 'Reading History',
    'consumption_trend': 'Consumption Trend',
    'monthly_view': 'Monthly',
    'weekly_view': 'Weekly',
    'no_history': 'No history available',
    'kwh': 'kWh',
    'rs': 'Rs',
    'export_pdf': 'Export PDF',
    'view_image': 'View Image',
    
    // Settings
    'settings_title': 'Settings',
    'language': 'Language',
    'select_language': 'Select Language',
    'english': 'English',
    'urdu': 'اردو (Urdu)',
    'provider': 'Electricity Provider',
    'select_provider': 'Select your provider',
    'protected_consumer': 'Protected Consumer',
    'protected_consumer_desc': 'Enable if you\'re a protected consumer',
    'sync_rates': 'Sync Tax Rates',
    'sync_rates_desc': 'Fetch latest rates from server',
    'syncing': 'Syncing...',
    'last_synced': 'Last synced',
    'theme': 'Theme',
    'dark_mode': 'Dark Mode',
    'about': 'About',
    'app_version': 'App Version',
    
    // Providers
    'hesco': 'HESCO',
    'ke': 'K-Electric',
    'lesco': 'LESCO',
    'fesco': 'FESCO',
    'mepco': 'MEPCO',
    'gepco': 'GEPCO',
    'pesco': 'PESCO',
    'iesco': 'IESCO',
    'qesco': 'QESCO',
    'sepco': 'SEPCO',
    
    // PDF Export
    'generating_pdf': 'Generating PDF...',
    'pdf_generated': 'PDF Generated Successfully',
    'share_pdf': 'Share PDF',
    'print_pdf': 'Print PDF',
    'save_pdf': 'Save PDF',
    
    // Errors & Validations
    'error': 'Error',
    'success': 'Success',
    'warning': 'Warning',
    'camera_permission_denied': 'Camera permission denied',
    'camera_permission_required': 'Camera permission is required to scan meters',
    'grant_permission': 'Grant Permission',
    'no_reading_detected': 'No reading detected',
    'invalid_reading': 'Invalid reading value',
    'enter_valid_reading': 'Please enter a valid reading (5-7 digits)',
    'network_error': 'Network error. Please check your connection.',
    'ai_unavailable': 'AI service temporarily unavailable',
    'sync_failed': 'Failed to sync rates',
    'try_again': 'Try Again',
    
    // General
    'loading': 'Loading...',
    'save': 'Save',
    'close': 'Close',
    'back': 'Back',
    'next': 'Next',
    'done': 'Done',
    'yes': 'Yes',
    'no': 'No',
    'ok': 'OK',
  };

  // Urdu Translations (Roman Urdu)
  static const Map<String, String> urPK = {
    // App Name
    'app_name': 'VoltVigil AI',
    'app_tagline': 'Aapka Smart Bijli Bill Auditor',
    
    // Navigation
    'nav_dashboard': 'Dashboard',
    'nav_scan': 'Meter Scan Karen',
    'nav_history': 'History',
    'nav_settings': 'Settings',
    
    // Dashboard
    'dashboard_title': 'Dashboard',
    'current_status': 'Mojuda Haalat',
    'last_reading': 'Aakhri Reading',
    'units_consumed': 'Units Istemal Hue',
    'estimated_cost': 'Andaza Bill',
    'no_readings': 'Abhi koi reading nahi',
    'scan_first_meter': 'Shuru karne ke liye apna pehla meter scan karen',
    'ai_audit': 'AI Audit',
    'view_details': 'Tafseel Dekhein',
    
    // Scanner
    'scan_meter': 'Meter Scan Karen',
    'scanning': 'Scan ho raha hai...',
    'point_camera': 'Camera ko bijli meter par lagayen',
    'looking_for_reading': 'kWh reading dhoondh rahe hain...',
    'reading_detected': 'Reading Mil Gayi!',
    'confirm_reading': 'Reading Confirm Karen',
    'detected_value': 'Mili Hui Value',
    'manual_entry': 'Ya khud darj karen',
    'confirm': 'Confirm Karen',
    'cancel': 'Cancel Karen',
    'retake': 'Dubara Scan Karen',
    
    // Bill Calculation
    'bill_breakdown': 'Bill Ki Tafseel',
    'base_cost': 'Asli Qeemat',
    'gst': 'GST',
    'fpa': 'FPA',
    'income_tax': 'Income Tax',
    'total_bill': 'Total Bill',
    'slab_details': 'Slab Ki Tafseel',
    
    // History
    'history_title': 'Reading History',
    'consumption_trend': 'Istemal Ka Trend',
    'monthly_view': 'Mahana',
    'weekly_view': 'Haftawari',
    'no_history': 'Koi history mojud nahi',
    'kwh': 'kWh',
    'rs': 'Rs',
    'export_pdf': 'PDF Export Karen',
    'view_image': 'Tasveer Dekhein',
    
    // Settings
    'settings_title': 'Settings',
    'language': 'Zaban',
    'select_language': 'Zaban Chunein',
    'english': 'English',
    'urdu': 'اردو (Urdu)',
    'provider': 'Bijli Company',
    'select_provider': 'Apni company chunein',
    'protected_consumer': 'Protected Consumer',
    'protected_consumer_desc': 'Agar aap protected consumer hain to enable karen',
    'sync_rates': 'Rates Update Karen',
    'sync_rates_desc': 'Server se latest rates layen',
    'syncing': 'Update ho raha hai...',
    'last_synced': 'Aakhri update',
    'theme': 'Theme',
    'dark_mode': 'Dark Mode',
    'about': 'Hamara Baray Mein',
    'app_version': 'App Version',
    
    // Providers
    'hesco': 'HESCO',
    'ke': 'K-Electric',
    'lesco': 'LESCO',
    'fesco': 'FESCO',
    'mepco': 'MEPCO',
    'gepco': 'GEPCO',
    'pesco': 'PESCO',
    'iesco': 'IESCO',
    'qesco': 'QESCO',
    'sepco': 'SEPCO',
    
    // PDF Export
    'generating_pdf': 'PDF ban rahi hai...',
    'pdf_generated': 'PDF Ban Gayi',
    'share_pdf': 'PDF Share Karen',
    'print_pdf': 'PDF Print Karen',
    'save_pdf': 'PDF Save Karen',
    
    // Errors & Validations
    'error': 'Kharabi',
    'success': 'Kamyabi',
    'warning': 'Khobardari',
    'camera_permission_denied': 'Camera ki ijazat nahi mili',
    'camera_permission_required': 'Meter scan karne ke liye camera ki ijazat zaroori hai',
    'grant_permission': 'Ijazat Dein',
    'no_reading_detected': 'Koi reading nahi mili',
    'invalid_reading': 'Ghalat reading value',
    'enter_valid_reading': 'Meherbani karke sahi reading darj karen (5-7 digits)',
    'network_error': 'Network ki kharabi. Apna connection check karen.',
    'ai_unavailable': 'AI service filhal uplabdh nahi',
    'sync_failed': 'Rates update nahi ho sake',
    'try_again': 'Dubara Koshish Karen',
    
    // General
    'loading': 'Load ho raha hai...',
    'save': 'Save Karen',
    'close': 'Band Karen',
    'back': 'Wapas',
    'next': 'Aagay',
    'done': 'Ho Gaya',
    'yes': 'Haan',
    'no': 'Nahi',
    'ok': 'Theek Hai',
  };
}
