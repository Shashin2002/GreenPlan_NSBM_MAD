import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Simple in-repo localization (no code generation).
/// Supports English (en). Additional locales can be added here.
class AppLocalizations {
  AppLocalizations(this.locale);
  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    final loc = Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(loc != null, 'AppLocalizations not found in widget tree');
    return loc!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const supportedLocales = <Locale>[
    Locale('en'),
  ];

  String get _lang => locale.languageCode;

  String _t(String key) {
    return (_values[_lang] ?? _values['en']!)[key] ??
        _values['en']![key] ??
        key;
  }

  // Strings used in UI
  String get appName => _t('appName');
  String get logout => _t('logout');
  String get settings => _t('settings');
  String get confirmLogoutTitle => _t('confirmLogoutTitle');
  String get confirmLogoutBody => _t('confirmLogoutBody');
  String get cancel => _t('cancel');
  String get createTask => _t('createTask');
  String get createdTasks => _t('createdTasks');
  String get expectedEvents => _t('expectedEvents');

  String get welcomeToApp => _t('welcomeToApp');
  String get tagline => _t('tagline');
  String get createAccount => _t('createAccount');
  String get firstName => _t('firstName');
  String get lastName => _t('lastName');
  String get country => _t('country');
  String get phoneNumber => _t('phoneNumber');
  String get email => _t('email');
  String get password => _t('password');
  String get confirmPassword => _t('confirmPassword');
  String get signUp => _t('signUp');
  String get alreadyHaveAccount => _t('alreadyHaveAccount');
  String get login => _t('login');
  String get dontHaveAccount => _t('dontHaveAccount');

  String get language => _t('language');
  String get languageEnglish => _t('languageEnglish');
  String get save => _t('save');

  String get noCropData => _t('noCropData');
  String get lookSchedule => _t('lookSchedule');
  String get diseaseDetection => _t('diseaseDetection');
  String get fileManager => _t('fileManager');
  String get camera => _t('camera');
  String get detect => _t('detect');
  String get week => _t('week');
  String get days => _t('days');
  String get noCropsFound => _t('noCropsFound');
  String get plantingGuide => _t('plantingGuide');
  String get plantIt => _t('plantIt');
  String get plantItQuestionTitle => _t('plantItQuestionTitle');
  String get plantItQuestionBody => _t('plantItQuestionBody');
  String get agree => _t('agree');
  String get disagree => _t('disagree');
  String get ok => _t('ok');
  String get uploadingPleaseWait => _t('uploadingPleaseWait');
  String get uploadSuccessTitle => _t('uploadSuccessTitle');
  String get uploadFailedTitle => _t('uploadFailedTitle');
  String get profileSaved => _t('profileSaved');

  // Farm Profile
  String get farmProfile => _t('farmProfile');
  String get basicInfo => _t('basicInfo');
  String get farmerName => _t('farmerName');
  String get location => _t('location');
  String get region => _t('region');
  String get zone => _t('zone');
  String get woreda => _t('woreda');
  String get kebele => _t('kebele');
  String get farmDetails => _t('farmDetails');
  String get farmSizeHectares => _t('farmSizeHectares');
  String get soilType => _t('soilType');
  String get irrigationType => _t('irrigationType');
  String get hasWaterAccess => _t('hasWaterAccess');
  String get farmingPractice => _t('farmingPractice');
  String get farmingType => _t('farmingType');
  String get subsistence => _t('subsistence');
  String get commercial => _t('commercial');
  String get mixed => _t('mixed');
  String get experience => _t('experience');
  String get usesChemicalFertilizers => _t('usesChemicalFertilizers');
  String get usesOrganic => _t('usesOrganic');
  String get crops => _t('crops');
  String get currentCrops => _t('currentCrops');
  String get preferredCrops => _t('preferredCrops');
  String get equipment => _t('equipment');
  String get availableEquipment => _t('availableEquipment');
  String get marketAccess => _t('marketAccess');
  String get nearestMarket => _t('nearestMarket');
  String get distanceToMarketKm => _t('distanceToMarketKm');
  String get hasTransport => _t('hasTransport');
  String get saveProfile => _t('saveProfile');

  // Market Prices
  String get marketPrices => _t('marketPrices');
  String get currentPrices => _t('currentPrices');
  String get priceHistory => _t('priceHistory');
  String get sellRecommendation => _t('sellRecommendation');
  String get getRecommendation => _t('getRecommendation');

  // Weather
  String get weatherAdvisor => _t('weatherAdvisor');
  String get currentWeather => _t('currentWeather');
  String get humidity => _t('humidity');
  String get rain => _t('rain');
  String get wind => _t('wind');
  String get weatherAlerts => _t('weatherAlerts');
  String get farmingAdvice => _t('farmingAdvice');
  String get sevenDayForecast => _t('sevenDayForecast');
  String get today => _t('today');

  // Farm Records
  String get farmRecords => _t('farmRecords');
  String get records => _t('records');
  String get analytics => _t('analytics');
  String get summary => _t('summary');
  String get addRecord => _t('addRecord');
  String get noRecords => _t('noRecords');
  String get tapToAddRecord => _t('tapToAddRecord');
  String get recordType => _t('recordType');
  String get crop => _t('crop');
  String get description => _t('description');
  String get amount => _t('amount');
  String get category => _t('category');
  String get quantity => _t('quantity');
  String get date => _t('date');
  String get notes => _t('notes');
  String get required => _t('required');
  String get totalExpenses => _t('totalExpenses');
  String get totalIncome => _t('totalIncome');
  String get netProfit => _t('netProfit');
  String get laborHours => _t('laborHours');
  String get incomeByMonth => _t('incomeByMonth');
  String get harvestByCrop => _t('harvestByCrop');
  String get expensesByCategory => _t('expensesByCategory');
  String get noDataForAnalytics => _t('noDataForAnalytics');

  // Knowledge Base
  String get knowledgeBase => _t('knowledgeBase');
  String get searchArticles => _t('searchArticles');
  String get all => _t('all');
  String get noArticlesFound => _t('noArticlesFound');

  // Privacy
  String get privacySettings => _t('privacySettings');
  String get dataCollection => _t('dataCollection');
  String get usageAnalytics => _t('usageAnalytics');
  String get usageAnalyticsDesc => _t('usageAnalyticsDesc');
  String get locationAccess => _t('locationAccess');
  String get locationAccessDesc => _t('locationAccessDesc');
  String get dataSharing => _t('dataSharing');
  String get dataSharingDesc => _t('dataSharingDesc');
  String get offlineMode => _t('offlineMode');
  String get offlineModeOnly => _t('offlineModeOnly');
  String get offlineModeOnlyDesc => _t('offlineModeOnlyDesc');
  String get syncStatus => _t('syncStatus');
  String get online => _t('online');
  String get offline => _t('offline');
  String get dataManagement => _t('dataManagement');
  String get exportData => _t('exportData');
  String get exportDataDesc => _t('exportDataDesc');
  String get clearLocalData => _t('clearLocalData');
  String get clearLocalDataDesc => _t('clearLocalDataDesc');
  String get deleteAccount => _t('deleteAccount');
  String get deleteAccountDesc => _t('deleteAccountDesc');
  String get deleteAccountWarning => _t('deleteAccountWarning');
  String get clear => _t('clear');
  String get clearLocalDataConfirm => _t('clearLocalDataConfirm');
  String get localDataCleared => _t('localDataCleared');
  String get exportingData => _t('exportingData');
  String get dataExported => _t('dataExported');
  String get errorDeletingAccount => _t('errorDeletingAccount');
  String get consentInfo => _t('consentInfo');
  String get dataWeCollect => _t('dataWeCollect');
  String get profileInfo => _t('profileInfo');
  String get locationData => _t('locationData');
  String get farmData => _t('farmData');
  String get usageData => _t('usageData');
  String get howWeUseData => _t('howWeUseData');
  String get dataUsageDesc => _t('dataUsageDesc');
  String get privacyPolicy => _t('privacyPolicy');
  String get termsOfService => _t('termsOfService');
  String get close => _t('close');

  // Disease Detection Enhanced
  String get diseaseDetails => _t('diseaseDetails');
  String get confidence => _t('confidence');
  String get high => _t('high');
  String get medium => _t('medium');
  String get low => _t('low');
  String get unknown => _t('unknown');
  String get shareResults => _t('shareResults');
  String get saveToHistory => _t('saveToHistory');
  String get detectionHistory => _t('detectionHistory');
  String get noHistoryYet => _t('noHistoryYet');
  String get clearHistory => _t('clearHistory');
  String get deleteEntry => _t('deleteEntry');
  String get healthy => _t('healthy');
  String get diseased => _t('diseased');
  String get analysisComplete => _t('analysisComplete');
  String get selectImageFirst => _t('selectImageFirst');
  String get modelNotInitialized => _t('modelNotInitialized');
  String get analyzing => _t('analyzing');
  String get retryAnalysis => _t('retryAnalysis');
  String get viewDetails => _t('viewDetails');
  String get confirm => _t('confirm');
  String get gallery => _t('gallery');
  String get takePhoto => _t('takePhoto');
  String get chooseSource => _t('chooseSource');
  String get recentDetections => _t('recentDetections');
  String get noDiseasesFound => _t('noDiseasesFound');
  String get plantHealthy => _t('plantHealthy');
  String get tapToAnalyze => _t('tapToAnalyze');
  String get resultsSaved => _t('resultsSaved');
  String get historyCleared => _t('historyCleared');

  // Crop Planning Enhanced
  String get timeline => _t('timeline');
  String get progress => _t('progress');
  String get overview => _t('overview');
  String get currentWeek => _t('currentWeek');
  String get upcomingTasks => _t('upcomingTasks');
  String get completedTasks => _t('completedTasks');
  String get pendingTasks => _t('pendingTasks');
  String get markComplete => _t('markComplete');
  String get taskDetails => _t('taskDetails');
  String get startDate => _t('startDate');
  String get endDate => _t('endDate');
  String get plantingProgress => _t('plantingProgress');
  String get weekProgress => _t('weekProgress');
  String get noTasksYet => _t('noTasksYet');
  String get generatePlan => _t('generatePlan');
  String get regeneratePlan => _t('regeneratePlan');
  String get savePlan => _t('savePlan');
  String get planSaved => _t('planSaved');
  String get viewCalendar => _t('viewCalendar');
  String get weekOf => _t('weekOf');
  String get tasksForWeek => _t('tasksForWeek');
  String get cropCalendar => _t('cropCalendar');
  String get farmingStage => _t('farmingStage');
  String get estimatedDuration => _t('estimatedDuration');
  String get weeks => _t('weeks');
  String get ready => _t('ready');
  String get inProgress => _t('inProgress');
  String get completed => _t('completed');
  String get notStarted => _t('notStarted');

  String aiRespondIn(String language) {
    final template = _t('aiRespondIn');
    return template.replaceAll('{language}', language);
  }

  static const Map<String, Map<String, String>> _values = {
    'en': {
      'appName': 'GreenPlan',
      'logout': 'Logout',
      'settings': 'Settings',
      'confirmLogoutTitle': 'Confirm Logout',
      'confirmLogoutBody': 'Are you sure you want to log out?',
      'cancel': 'Cancel',
      'createTask': 'Create Task',
      'createdTasks': 'Created Tasks',
      'expectedEvents': 'Expected Events',
      'welcomeToApp': 'Welcome to GreenPlan',
      'tagline': 'Greenhouse planning for Sri Lankan growers',
      'createAccount': 'Create Account',
      'firstName': 'First Name',
      'lastName': 'Last Name',
      'country': 'Country',
      'phoneNumber': 'Phone Number',
      'email': 'Email',
      'password': 'Password',
      'confirmPassword': 'Confirm Password',
      'signUp': 'Sign Up',
      'alreadyHaveAccount': 'Already have an account?',
      'login': 'Login',
      'dontHaveAccount': "Don't have an account?",
      'language': 'Language',
      'languageEnglish': 'English',
      'save': 'Save',
      'noCropData': 'No crop data available.',
      'lookSchedule': 'Look Schedule',
      'diseaseDetection': 'Disease Detection',
      'fileManager': 'File Manager',
      'camera': 'Camera',
      'detect': 'Detect',
      'week': 'Week',
      'days': 'Days',
      'noCropsFound': 'No crops found. Please add crops.',
      'plantingGuide': 'Planting Guide',
      'plantIt': 'Plant It',
      'plantItQuestionTitle': 'Plant It?',
      'plantItQuestionBody': 'Do you agree to proceed with planting this crop?',
      'agree': 'Agree',
      'disagree': 'Disagree',
      'ok': 'OK',
      'uploadingPleaseWait': 'Uploading data... Please wait',
      'uploadSuccessTitle': 'Success ✅',
      'uploadFailedTitle': 'Upload Failed ❌',
      'aiRespondIn': 'Respond in {language}.',
      'profileSaved': 'Profile saved successfully!',
      'farmProfile': 'My Greenhouse',
      'basicInfo': 'Basic Information',
      'farmerName': 'Farmer Name',
      'location': 'Location',
      'region': 'Region',
      'zone': 'Zone',
      'woreda': 'Woreda',
      'kebele': 'Kebele',
      'farmDetails': 'Farm Details',
      'farmSizeHectares': 'Farm Size (Hectares)',
      'soilType': 'Soil Type',
      'irrigationType': 'Irrigation Type',
      'hasWaterAccess': 'Has Water Access',
      'farmingPractice': 'Farming Practice',
      'farmingType': 'Farming Type',
      'subsistence': 'Subsistence',
      'commercial': 'Commercial',
      'mixed': 'Mixed',
      'experience': 'Experience',
      'usesChemicalFertilizers': 'Uses Chemical Fertilizers',
      'usesOrganic': 'Uses Organic Methods',
      'crops': 'Crops',
      'currentCrops': 'Current Crops',
      'preferredCrops': 'Preferred Crops',
      'equipment': 'Equipment',
      'availableEquipment': 'Available Equipment',
      'marketAccess': 'Market Access',
      'nearestMarket': 'Nearest Market',
      'distanceToMarketKm': 'Distance to Market (km)',
      'hasTransport': 'Has Transport',
      'saveProfile': 'Save Profile',
      'marketPrices': 'Market Prices',
      'currentPrices': 'Current Prices',
      'priceHistory': 'Price History',
      'sellRecommendation': 'Sell Recommendation',
      'getRecommendation': 'Get Recommendation',
      'weatherAdvisor': 'Weather Advisor',
      'currentWeather': 'Current Weather',
      'humidity': 'Humidity',
      'rain': 'Rain',
      'wind': 'Wind',
      'weatherAlerts': 'Weather Alerts',
      'farmingAdvice': 'Farming Advice',
      'sevenDayForecast': '7-Day Forecast',
      'today': 'Today',
      'farmRecords': 'Farm Records',
      'records': 'Records',
      'analytics': 'Analytics',
      'summary': 'Summary',
      'addRecord': 'Add Record',
      'noRecords': 'No records yet',
      'tapToAddRecord': 'Tap + to add your first record',
      'recordType': 'Record Type',
      'crop': 'Crop',
      'description': 'Description',
      'amount': 'Amount',
      'category': 'Category',
      'quantity': 'Quantity',
      'date': 'Date',
      'notes': 'Notes',
      'required': 'This field is required',
      'totalExpenses': 'Total Expenses',
      'totalIncome': 'Total Income',
      'netProfit': 'Net Profit',
      'laborHours': 'Labor Hours',
      'incomeByMonth': 'Income by Month',
      'harvestByCrop': 'Harvest by Crop',
      'expensesByCategory': 'Expenses by Category',
      'noDataForAnalytics': 'No data for analytics',
      'knowledgeBase': 'Knowledge Base',
      'searchArticles': 'Search articles...',
      'all': 'All',
      'noArticlesFound': 'No articles found',
      'privacySettings': 'Privacy & Data',
      'dataCollection': 'Data Collection',
      'usageAnalytics': 'Usage Analytics',
      'usageAnalyticsDesc': 'Help improve the app with anonymous usage data',
      'locationAccess': 'Location Access',
      'locationAccessDesc': 'Used for weather and crop recommendations',
      'dataSharing': 'Data Sharing',
      'dataSharingDesc': 'Share anonymized data for research',
      'offlineMode': 'Offline Mode',
      'offlineModeOnly': 'Offline Mode Only',
      'offlineModeOnlyDesc': 'Never sync data to cloud',
      'syncStatus': 'Sync Status',
      'online': 'Online',
      'offline': 'Offline',
      'dataManagement': 'Data Management',
      'exportData': 'Export My Data',
      'exportDataDesc': 'Download all your farm data',
      'clearLocalData': 'Clear Local Cache',
      'clearLocalDataDesc': 'Remove cached data from device',
      'deleteAccount': 'Delete Account',
      'deleteAccountDesc': 'Permanently delete account and all data',
      'deleteAccountWarning': 'This action cannot be undone!',
      'clear': 'Clear',
      'clearLocalDataConfirm': 'This will clear all cached data. Continue?',
      'localDataCleared': 'Local cache cleared',
      'exportingData': 'Exporting your data...',
      'dataExported': 'Data exported successfully',
      'errorDeletingAccount': 'Error deleting account',
      'consentInfo': 'Data & Consent Information',
      'dataWeCollect': 'Data We Collect',
      'profileInfo': 'Profile information',
      'locationData': 'Location data',
      'farmData': 'Farm and crop data',
      'usageData': 'App usage data',
      'howWeUseData': 'How We Use Your Data',
      'dataUsageDesc':
          'We use your data to provide personalized crop recommendations, weather alerts, and improve our AI models. Your data is stored securely and never sold to third parties.',
      'privacyPolicy': 'Privacy Policy',
      'termsOfService': 'Terms of Service',
      'close': 'Close',
      // Disease Detection Enhanced
      'diseaseDetails': 'Disease Details',
      'confidence': 'Confidence',
      'high': 'High',
      'medium': 'Medium',
      'low': 'Low',
      'unknown': 'Unknown',
      'shareResults': 'Share Results',
      'saveToHistory': 'Save to History',
      'detectionHistory': 'Detection History',
      'noHistoryYet': 'No detection history yet',
      'clearHistory': 'Clear History',
      'deleteEntry': 'Delete Entry',
      'healthy': 'Healthy',
      'diseased': 'Diseased',
      'analysisComplete': 'Analysis Complete',
      'selectImageFirst': 'Please select an image first',
      'modelNotInitialized': 'Model not initialized. Check your API key.',
      'analyzing': 'Analyzing...',
      'retryAnalysis': 'Retry Analysis',
      'viewDetails': 'View Details',
      'confirm': 'Confirm',
      'gallery': 'Gallery',
      'takePhoto': 'Take Photo',
      'chooseSource': 'Choose Image Source',
      'recentDetections': 'Recent Detections',
      'noDiseasesFound': 'No diseases detected',
      'plantHealthy': 'Your plant appears healthy!',
      'tapToAnalyze': 'Tap Detect to analyze',
      'resultsSaved': 'Results saved to history',
      'historyCleared': 'History cleared',
      // Crop Planning Enhanced
      'timeline': 'Timeline',
      'progress': 'Progress',
      'overview': 'Overview',
      'currentWeek': 'Current Week',
      'upcomingTasks': 'Upcoming Tasks',
      'completedTasks': 'Completed Tasks',
      'pendingTasks': 'Pending Tasks',
      'markComplete': 'Mark Complete',
      'taskDetails': 'Task Details',
      'startDate': 'Start Date',
      'endDate': 'End Date',
      'plantingProgress': 'Planting Progress',
      'weekProgress': 'Week Progress',
      'noTasksYet': 'No tasks yet',
      'generatePlan': 'Generate Plan',
      'regeneratePlan': 'Regenerate Plan',
      'savePlan': 'Save Plan',
      'planSaved': 'Plan saved successfully!',
      'viewCalendar': 'View Calendar',
      'weekOf': 'Week of',
      'tasksForWeek': 'Tasks for Week',
      'cropCalendar': 'Crop Calendar',
      'farmingStage': 'Farming Stage',
      'estimatedDuration': 'Estimated Duration',
      'weeks': 'weeks',
      'ready': 'Ready',
      'inProgress': 'In Progress',
      'completed': 'Completed',
      'notStarted': 'Not Started',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales
      .any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
