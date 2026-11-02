import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Simple in-repo localization (no code generation).
/// Supports: English (en), Amharic (am), Afaan Oromo (om), Tamil (ta).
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
    Locale('am'),
    Locale('om'),
    Locale('ta'),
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
  String get languageAmharic => _t('languageAmharic');
  String get languageAfanOromo => _t('languageAfanOromo');
  String get languageTamil => _t('languageTamil');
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
  String get myGreenhouses => _t('myGreenhouses');
  String get myGreenhousesSubtitle => _t('myGreenhousesSubtitle');
  String get searchGreenhouses => _t('searchGreenhouses');
  String get clearSearch => _t('clearSearch');
  String get growing => _t('growing');
  String get planned => _t('planned');
  String get createGreenhouse => _t('createGreenhouse');
  String get noGreenhousesYet => _t('noGreenhousesYet');
  String get createFirstGreenhouseDescription =>
      _t('createFirstGreenhouseDescription');
  String get noGreenhouseSearchMatches => _t('noGreenhouseSearchMatches');
  String get noFilterMatches => _t('noFilterMatches');
  String get tryDifferentSearch => _t('tryDifferentSearch');
  String get noFilterMatchesHelp => _t('noFilterMatchesHelp');
  String get signInToManageGreenhouses => _t('signInToManageGreenhouses');
  String get signInGreenhousesDescription =>
      _t('signInGreenhousesDescription');
  String get greenhouseLoadFailed => _t('greenhouseLoadFailed');
  String get structureIdea => _t('structureIdea');
  String get noActiveCrop => _t('noActiveCrop');
  String get addCropToTrack => _t('addCropToTrack');
  String get plantPositions => _t('plantPositions');
  String get squareMeters => _t('squareMeters');
  String get greenhousePendingSync => _t('greenhousePendingSync');
  String get syncNow => _t('syncNow');
  String get pendingSync => _t('pendingSync');
  String get dripIrrigation => _t('dripIrrigation');
  String get sprinkler => _t('sprinkler');
  String get manualWatering => _t('manualWatering');
  String get back => _t('back');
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

  String get dashboardError => _t('dashboardError');
  String get dashboardLoadError => _t('dashboardLoadError');
  String get quickActions => _t('quickActions');
  String get startFarmingJourney => _t('startFarmingJourney');
  String get trackCropProgress => _t('trackCropProgress');
  String get upcomingFarmingActivities => _t('upcomingFarmingActivities');
  String get activeCrops => _t('activeCrops');
  String get totalTasks => _t('totalTasks');
  String get weather => _t('weather');
  String get retry => _t('retry');
  String get scanDisease => _t('scanDisease');
  String get prices => _t('prices');
  String get knowledge => _t('knowledge');
  String get aiDoctor => _t('aiDoctor');
  String get yieldPrediction => _t('yieldPrediction');
  String get fieldMap => _t('fieldMap');
  String get noCropsYet => _t('noCropsYet');
  String get signInToViewCropPlans => _t('signInToViewCropPlans');
  String get backToHome => _t('backToHome');
  String get myCrops => _t('myCrops');
  String get unableToLoadCrops => _t('unableToLoadCrops');
  String get checkConnectionRetry => _t('checkConnectionRetry');
  String get startFirstCropPlan => _t('startFirstCropPlan');
  String get cropLabel => _t('cropLabel');
  String get farmer => _t('farmer');
  String get phoneVerified => _t('phoneVerified');
  String get verifyPhone => _t('verifyPhone');
  String get greetingMorning => _t('greetingMorning');
  String get greetingAfternoon => _t('greetingAfternoon');
  String get greetingEvening => _t('greetingEvening');
  String get home => _t('home');
  String get cropsNav => _t('cropsNav');
  String get add => _t('add');
  String get profileNav => _t('profileNav');
  String get aiCropDoctor => _t('aiCropDoctor');
  String get fieldMapping => _t('fieldMapping');
  String get aiPoweredGuidance => _t('aiPoweredGuidance');
  String get detectDisease => _t('detectDisease');
  String get scanPlantLeaves => _t('scanPlantLeaves');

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
      'languageAmharic': 'Amharic',
      'languageAfanOromo': 'Afaan Oromo',
      'languageTamil': 'Tamil',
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
      'farmProfile': 'Farm Profile',
      'myGreenhouses': 'My Greenhouses',
      'myGreenhousesSubtitle': 'View and manage your created greenhouses',
      'searchGreenhouses': 'Search greenhouses...',
      'clearSearch': 'Clear search',
      'growing': 'Growing',
      'planned': 'Planned',
      'createGreenhouse': 'Create greenhouse',
      'noGreenhousesYet': 'No greenhouses yet',
      'createFirstGreenhouseDescription':
          'Create your first greenhouse to start planning crops, irrigation, and materials.',
      'noGreenhouseSearchMatches': 'No greenhouses match your search',
      'noFilterMatches': 'No greenhouses in this category',
      'tryDifferentSearch': 'Try another name, structure, or location.',
      'noFilterMatchesHelp': 'Choose another filter to see more greenhouses.',
      'signInToManageGreenhouses': 'Sign in to manage your greenhouses',
      'signInGreenhousesDescription':
          'Your greenhouse plans are available only to your account.',
      'greenhouseLoadFailed': 'Unable to load greenhouses',
      'structureIdea': 'Structure idea',
      'noActiveCrop': 'No active crop',
      'addCropToTrack': 'Add a crop to start tracking',
      'plantPositions': 'plant positions',
      'squareMeters': 'm²',
      'greenhousePendingSync': 'Some greenhouse changes are waiting to sync.',
      'syncNow': 'Sync now',
      'pendingSync': 'Pending sync',
      'dripIrrigation': 'Drip irrigation',
      'sprinkler': 'Sprinkler',
      'manualWatering': 'Manual watering',
      'back': 'Back',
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
      'dashboardError': 'Something went wrong',
      'dashboardLoadError': 'Unable to load dashboard',
      'quickActions': 'Quick Actions',
      'startFarmingJourney': 'Start your farming journey',
      'trackCropProgress': 'Track your crop progress',
      'upcomingFarmingActivities': 'Upcoming farming activities',
      'activeCrops': 'Active Crops',
      'totalTasks': 'Total Tasks',
      'weather': 'Weather',
      'retry': 'Retry',
      'scanDisease': 'Scan Disease',
      'prices': 'Prices',
      'knowledge': 'Knowledge',
      'aiDoctor': 'AI Doctor',
      'yieldPrediction': 'Yield Prediction',
      'fieldMap': 'Field Map',
      'noCropsYet': 'No crops yet',
      'signInToViewCropPlans': 'Sign in to view crop plans',
      'backToHome': 'Back to Home',
      'myCrops': 'My Crops',
      'unableToLoadCrops': 'Unable to load crops',
      'checkConnectionRetry': 'Check your connection and retry',
      'startFirstCropPlan': 'Start your first crop plan',
      'cropLabel': 'Crop',
      'farmer': 'Farmer',
      'phoneVerified': 'Phone verified',
      'verifyPhone': 'Verify phone',
      'greetingMorning': 'Good morning',
      'greetingAfternoon': 'Good afternoon',
      'greetingEvening': 'Good evening',
      'home': 'Home',
      'cropsNav': 'Crops',
      'add': 'Add',
      'profileNav': 'Profile',
      'aiCropDoctor': 'AI Crop Doctor',
      'fieldMapping': 'Field Mapping',
      'aiPoweredGuidance': 'AI-powered farming guidance',
      'detectDisease': 'Detect Disease',
      'scanPlantLeaves': 'Scan plant leaves for disease',
    },
    'am': {
      'appName': 'ስማርት ገበሬ',
      'logout': 'ውጣ',
      'settings': 'ቅንብሮች',
      'confirmLogoutTitle': 'መውጣት አረጋግጥ',
      'confirmLogoutBody': 'በእርግጥ መውጣት ትፈልጋለህ?',
      'cancel': 'ሰርዝ',
      'createTask': 'ተግባር ፍጠር',
      'createdTasks': 'የተፈጠሩ ተግባሮች',
      'expectedEvents': 'የሚጠበቁ ክስተቶች',
      'welcomeToApp': 'እንኳን ወደ ስማርት ገበሬ በደህና መጣህ',
      'tagline': 'ገበሬዎችን በስማርት መፍትሄዎች ማበረታታት',
      'createAccount': 'መለያ ፍጠር',
      'firstName': 'ስም',
      'lastName': 'የአባት ስም',
      'country': 'ሀገር',
      'phoneNumber': 'ስልክ ቁጥር',
      'email': 'ኢሜይል',
      'password': 'የይለፍ ቃል',
      'confirmPassword': 'የይለፍ ቃል አረጋግጥ',
      'signUp': 'ይመዝገቡ',
      'alreadyHaveAccount': 'መለያ አለህ?',
      'login': 'ግባ',
      'dontHaveAccount': 'መለያ የለህም?',
      'language': 'ቋንቋ',
      'languageEnglish': 'እንግሊዝኛ',
      'languageAmharic': 'አማርኛ',
      'languageAfanOromo': 'አፋን ኦሮሞ',
      'save': 'አስቀምጥ',
      'noCropData': 'የሰብል መረጃ አልተገኘም።',
      'lookSchedule': 'መርሃ ግብር ተመልከት',
      'diseaseDetection': 'የበሽታ ምርመራ',
      'fileManager': 'ፋይል አስተዳዳሪ',
      'camera': 'ካሜራ',
      'detect': 'ምርመራ',
      'week': 'ሳምንት',
      'days': 'ቀኖች',
      'noCropsFound': 'ሰብል አልተገኘም። እባክዎ ሰብሎችን ያክሉ።',
      'plantingGuide': 'የመተከል መመሪያ',
      'plantIt': 'ተክል',
      'plantItQuestionTitle': 'ተክል?',
      'plantItQuestionBody': 'ይህን ሰብል ለመተከል መቀጠል ትስማማለህ?',
      'agree': 'እስማማለሁ',
      'disagree': 'አልስማማም',
      'ok': 'እሺ',
      'uploadingPleaseWait': 'ውሂብ በመስቀል ላይ... እባክዎ ይጠብቁ',
      'uploadSuccessTitle': 'ተሳክቷል ✅',
      'uploadFailedTitle': 'መስቀል አልተሳካም ❌',
      'aiRespondIn': 'በ{language} ቋንቋ መልስ።',
      'profileSaved': 'መገለጫ በተሳካ ሁኔታ ተቀምጧል!',
      'farmProfile': 'የእርሻ መገለጫ',
      'myGreenhouses': 'የግሪንሀውስ ቤቶቼ',
      'myGreenhousesSubtitle': 'የፈጠሯቸውን ግሪንሀውሶች ይመልከቱ እና ያስተዳድሩ',
      'searchGreenhouses': 'ግሪንሀውሶችን ይፈልጉ...',
      'clearSearch': 'ፍለጋን አጽዳ',
      'growing': 'በማደግ ላይ',
      'planned': 'የታቀደ',
      'createGreenhouse': 'ግሪንሀውስ ፍጠር',
      'noGreenhousesYet': 'እስካሁን ግሪንሀውስ የለም',
      'createFirstGreenhouseDescription':
          'ሰብሎችን፣ መስኖን እና ቁሳቁሶችን ለማቀድ የመጀመሪያዎን ግሪንሀውስ ይፍጠሩ።',
      'noGreenhouseSearchMatches': 'ከፍለጋዎ ጋር የሚዛመድ ግሪንሀውስ የለም',
      'noFilterMatches': 'በዚህ ምድብ ውስጥ ግሪንሀውስ የለም',
      'tryDifferentSearch': 'ሌላ ስም፣ የመዋቅር አይነት ወይም ቦታ ይሞክሩ።',
      'noFilterMatchesHelp': 'ተጨማሪ ግሪንሀውሶችን ለማየት ሌላ ማጣሪያ ይምረጡ።',
      'signInToManageGreenhouses': 'ግሪንሀውሶችዎን ለማስተዳደር ይግቡ',
      'signInGreenhousesDescription': 'የግሪንሀውስ ዕቅዶችዎ ለመለያዎ ብቻ ይገኛሉ።',
      'greenhouseLoadFailed': 'ግሪንሀውሶችን መጫን አልተቻለም',
      'structureIdea': 'የመዋቅር ሀሳብ',
      'noActiveCrop': 'ንቁ ሰብል የለም',
      'addCropToTrack': 'ክትትል ለመጀመር ሰብል ያክሉ',
      'plantPositions': 'የተክል ቦታዎች',
      'squareMeters': 'm²',
      'greenhousePendingSync': 'አንዳንድ የግሪንሀውስ ለውጦች ለማመሳሰል ይጠብቃሉ።',
      'syncNow': 'አሁን አመሳስል',
      'pendingSync': 'ማመሳሰል በመጠባበቅ ላይ',
      'dripIrrigation': 'ጠብታ መስኖ',
      'sprinkler': 'ስፕሪንክለር',
      'manualWatering': 'በእጅ ማጠጣት',
      'back': 'ተመለስ',
      'basicInfo': 'መሰረታዊ መረጃ',
      'farmerName': 'የገበሬው ስም',
      'location': 'አካባቢ',
      'region': 'ክልል',
      'zone': 'ዞን',
      'woreda': 'ወረዳ',
      'kebele': 'ቀበሌ',
      'farmDetails': 'የእርሻ ዝርዝሮች',
      'farmSizeHectares': 'የእርሻ መጠን (ሄክታር)',
      'soilType': 'የአፈር አይነት',
      'irrigationType': 'የመስኖ አይነት',
      'hasWaterAccess': 'የውሃ መዳረሻ አለው',
      'farmingPractice': 'የእርሻ ልማድ',
      'farmingType': 'የእርሻ ዓይነት',
      'subsistence': 'ለራስ ፍጆታ',
      'commercial': 'ንግድ',
      'mixed': 'ድብልቅ',
      'experience': 'ልምድ',
      'usesChemicalFertilizers': 'ኬሚካል ማዳበሪያ ይጠቀማል',
      'usesOrganic': 'ኦርጋኒክ ዘዴዎችን ይጠቀማል',
      'crops': 'ሰብሎች',
      'currentCrops': 'ወቅታዊ ሰብሎች',
      'preferredCrops': 'ተመራጭ ሰብሎች',
      'equipment': 'መሳሪያዎች',
      'availableEquipment': 'ያሉ መሳሪያዎች',
      'marketAccess': 'የገበያ መዳረሻ',
      'nearestMarket': 'ቅርብ ገበያ',
      'distanceToMarketKm': 'ወደ ገበያ ርቀት (ኪ.ሜ)',
      'hasTransport': 'ትራንስፖርት አለው',
      'saveProfile': 'መገለጫ አስቀምጥ',
      'marketPrices': 'የገበያ ዋጋዎች',
      'currentPrices': 'ወቅታዊ ዋጋዎች',
      'priceHistory': 'የዋጋ ታሪክ',
      'sellRecommendation': 'የሽያጭ ምክር',
      'getRecommendation': 'ምክር አግኝ',
      'weatherAdvisor': 'የአየር ሁኔታ አማካሪ',
      'currentWeather': 'ወቅታዊ የአየር ሁኔታ',
      'humidity': 'እርጥበት',
      'rain': 'ዝናብ',
      'wind': 'ነፋስ',
      'weatherAlerts': 'የአየር ሁኔታ ማንቂያዎች',
      'farmingAdvice': 'የእርሻ ምክር',
      'sevenDayForecast': 'የ7 ቀን ትንበያ',
      'today': 'ዛሬ',
      'farmRecords': 'የእርሻ መዝገቦች',
      'records': 'መዝገቦች',
      'analytics': 'ትንታኔ',
      'summary': 'ማጠቃለያ',
      'addRecord': 'መዝገብ ጨምር',
      'noRecords': 'ገና መዝገብ የለም',
      'tapToAddRecord': 'የመጀመሪያ መዝገብዎን ለመጨመር + ን ይጫኑ',
      'recordType': 'የመዝገብ አይነት',
      'crop': 'ሰብል',
      'description': 'ገለጻ',
      'amount': 'መጠን',
      'category': 'ምድብ',
      'quantity': 'ብዛት',
      'date': 'ቀን',
      'notes': 'ማስታወሻዎች',
      'required': 'ይህ መስክ ያስፈልጋል',
      'totalExpenses': 'ጠቅላላ ወጪዎች',
      'totalIncome': 'ጠቅላላ ገቢ',
      'netProfit': 'ንጹህ ትርፍ',
      'laborHours': 'የስራ ሰዓቶች',
      'incomeByMonth': 'በወር ገቢ',
      'harvestByCrop': 'በሰብል ምርት',
      'expensesByCategory': 'በምድብ ወጪዎች',
      'noDataForAnalytics': 'ለትንታኔ ውሂብ የለም',
      'knowledgeBase': 'የእውቀት ማዕከል',
      'searchArticles': 'ጽሁፎችን ይፈልጉ...',
      'all': 'ሁሉም',
      'noArticlesFound': 'ጽሁፎች አልተገኙም',
      'privacySettings': 'ግላዊነት እና ውሂብ',
      'dataCollection': 'ውሂብ መሰብሰብ',
      'usageAnalytics': 'አጠቃቀም ትንታኔ',
      'usageAnalyticsDesc': 'በማንነት የሌለው ውሂብ መተግበሪያውን ለማሻሻል ይረዱ',
      'locationAccess': 'የአካባቢ መዳረሻ',
      'locationAccessDesc': 'ለአየር ሁኔታ እና ለሰብል ምክሮች ይጠቅማል',
      'dataSharing': 'ውሂብ ማጋራት',
      'dataSharingDesc': 'ለምርምር ማንነት የሌለው ውሂብ ያጋሩ',
      'offlineMode': 'ከመስመር ውጪ ሁነታ',
      'offlineModeOnly': 'ከመስመር ውጪ ብቻ',
      'offlineModeOnlyDesc': 'ውሂብን በጭራሽ ወደ ደመና አይላክ',
      'syncStatus': 'የማመሳሰል ሁኔታ',
      'online': 'መስመር ላይ',
      'offline': 'ከመስመር ውጪ',
      'dataManagement': 'ውሂብ አስተዳደር',
      'exportData': 'ውሂቤን ላክ',
      'exportDataDesc': 'ሁሉንም የእርሻ ውሂብዎን ያውርዱ',
      'clearLocalData': 'የአካባቢ መሸጎጫ አጥፋ',
      'clearLocalDataDesc': 'ከመሳሪያው የተሸጎጠ ውሂብን ያስወግዱ',
      'deleteAccount': 'መለያ ሰርዝ',
      'deleteAccountDesc': 'መለያ እና ሁሉንም ውሂብ በቋሚነት ሰርዝ',
      'deleteAccountWarning': 'ይህ እርምጃ መመለስ አይቻልም!',
      'clear': 'አጥፋ',
      'clearLocalDataConfirm': 'ይህ ሁሉንም የተሸጎጠ ውሂብ ያጠፋል። ይቀጥሉ?',
      'localDataCleared': 'የአካባቢ መሸጎጫ ተጠርጓል',
      'exportingData': 'ውሂብዎን በመላክ ላይ...',
      'dataExported': 'ውሂብ በተሳካ ሁኔታ ተልኳል',
      'errorDeletingAccount': 'መለያ በመሰረዝ ላይ ስህተት',
      'consentInfo': 'ውሂብ እና ስምምነት መረጃ',
      'dataWeCollect': 'የምንሰበስበው ውሂብ',
      'profileInfo': 'የመገለጫ መረጃ',
      'locationData': 'የአካባቢ ውሂብ',
      'farmData': 'የእርሻ እና የሰብል ውሂብ',
      'usageData': 'የመተግበሪያ አጠቃቀም ውሂብ',
      'howWeUseData': 'ውሂብዎን እንዴት እንጠቀማለን',
      'dataUsageDesc':
          'ውሂብዎን ለግል ሰብል ምክሮች፣ ለአየር ሁኔታ ማንቂያዎች እና AI ሞዴሎቻችንን ለማሻሻል እንጠቀማለን። ውሂብዎ በደህንነት ይቀመጣል እና በጭራሽ ለሶስተኛ ወገኖች አይሸጥም።',
      'privacyPolicy': 'የግላዊነት ፖሊሲ',
      'termsOfService': 'የአገልግሎት ውሎች',
      'close': 'ዝጋ',
      // Disease Detection Enhanced
      'diseaseDetails': 'የበሽታ ዝርዝሮች',
      'confidence': 'እምነት',
      'high': 'ከፍተኛ',
      'medium': 'መካከለኛ',
      'low': 'ዝቅተኛ',
      'unknown': 'ያልታወቀ',
      'shareResults': 'ውጤቶችን አጋራ',
      'saveToHistory': 'ወደ ታሪክ አስቀምጥ',
      'detectionHistory': 'የምርመራ ታሪክ',
      'noHistoryYet': 'ገና የምርመራ ታሪክ የለም',
      'clearHistory': 'ታሪክ አጥፋ',
      'deleteEntry': 'ግቤት ሰርዝ',
      'healthy': 'ጤናማ',
      'diseased': 'የታመመ',
      'analysisComplete': 'ትንተና ተጠናቋል',
      'selectImageFirst': 'እባክዎ መጀመሪያ ምስል ይምረጡ',
      'modelNotInitialized': 'ሞዴል አልተጀመረም። የAPI ቁልፍዎን ይፈትሹ።',
      'analyzing': 'በመተንተን ላይ...',
      'retryAnalysis': 'ትንተና ድገም',
      'viewDetails': 'ዝርዝሮችን ተመልከት',
      'confirm': 'አረጋግጥ',
      'gallery': 'ጋለሪ',
      'takePhoto': 'ፎቶ አንሳ',
      'chooseSource': 'የምስል ምንጭ ይምረጡ',
      'recentDetections': 'የቅርብ ምርመራዎች',
      'noDiseasesFound': 'ምንም በሽታ አልተገኘም',
      'plantHealthy': 'ተክልዎ ጤናማ ይመስላል!',
      'tapToAnalyze': 'ለመተንተን ምርመራ ይጫኑ',
      'resultsSaved': 'ውጤቶች ወደ ታሪክ ተቀምጠዋል',
      'historyCleared': 'ታሪክ ተጠርጓል',
      // Crop Planning Enhanced
      'timeline': 'የጊዜ መስመር',
      'progress': 'ሂደት',
      'overview': 'አጠቃላይ እይታ',
      'currentWeek': 'ወቅታዊ ሳምንት',
      'upcomingTasks': 'መጪ ተግባሮች',
      'completedTasks': 'የተጠናቀቁ ተግባሮች',
      'pendingTasks': 'በመጠባበቅ ላይ ያሉ ተግባሮች',
      'markComplete': 'እንደተጠናቀቀ ምልክት አድርግ',
      'taskDetails': 'የተግባር ዝርዝሮች',
      'startDate': 'የመጀመሪያ ቀን',
      'endDate': 'የመጨረሻ ቀን',
      'plantingProgress': 'የመተከል ሂደት',
      'weekProgress': 'የሳምንት ሂደት',
      'noTasksYet': 'ገና ምንም ተግባሮች የሉም',
      'generatePlan': 'ዕቅድ ይፍጠሩ',
      'regeneratePlan': 'ዕቅድ እንደገና ይፍጠሩ',
      'savePlan': 'ዕቅድ አስቀምጥ',
      'planSaved': 'ዕቅድ በተሳካ ሁኔታ ተቀምጧል!',
      'viewCalendar': 'ቀን መቁጠሪያ ተመልከት',
      'weekOf': 'የ ሳምንት',
      'tasksForWeek': 'ለሳምንት ተግባሮች',
      'cropCalendar': 'የሰብል ቀን መቁጠሪያ',
      'farmingStage': 'የእርሻ ደረጃ',
      'estimatedDuration': 'የተገመተ ቆይታ',
      'weeks': 'ሳምንታት',
      'ready': 'ዝግጁ',
      'inProgress': 'በሂደት ላይ',
      'completed': 'ተጠናቋል',
      'notStarted': 'አልተጀመረም',
    },
    'om': {
      'appName': 'Smart Gebere',
      'logout': "Ba'i",
      'settings': "Qindaa'ina",
      'confirmLogoutTitle': "Ba'uu Mirkaneessi",
      'confirmLogoutBody': "Dhugumaan keessaa ba'uu barbaaddaa?",
      'cancel': 'Haqi',
      'createTask': 'Hojii Uumi',
      'createdTasks': 'Hojii Uumaman',
      'expectedEvents': 'Taateewwan Eegaman',
      'welcomeToApp': 'Baga nagaan gara Smart Gebere dhuftan',
      'tagline': "Qonnaan bultoota furmaata smart ta'een jabeessuu",
      'createAccount': 'Herrega Uumi',
      'firstName': 'Maqaa',
      'lastName': 'Maqaa Abbaa',
      'country': 'Biyya',
      'phoneNumber': 'Lakkoofsa Bilbilaa',
      'email': 'Iimeelii',
      'password': 'Jecha Darbii',
      'confirmPassword': 'Jecha Darbii Mirkaneessi',
      'signUp': "Galmaa'i",
      'alreadyHaveAccount': 'Herrega qabdaa?',
      'login': 'Seeni',
      'dontHaveAccount': 'Herrega hin qabduu?',
      'language': 'Afaan',
      'languageEnglish': 'English',
      'languageAmharic': 'Afaan Amaaraa',
      'languageAfanOromo': 'Afaan Oromo',
      'save': "Olkaa'i",
      'noCropData': 'Odeeffannoon midhaanii hin jiru.',
      'lookSchedule': 'Sagantaa Ilaali',
      'diseaseDetection': 'Sakatta’iinsa Dhukkuba',
      'fileManager': 'Faayila Filadhu',
      'camera': 'Kaameraa',
      'detect': "Sakatta'i",
      'week': 'Torban',
      'days': 'Guyyoota',
      'noCropsFound': 'Midhaan hin argamne. Mee midhaan dabaluu.',
      'plantingGuide': 'Qajeelfama Dhaabbii',
      'plantIt': 'Dhaabi',
      'plantItQuestionTitle': 'Dhaabi?',
      'plantItQuestionBody':
          'Midhaan kana dhaabuuf itti fufuu irratti walii galaa?',
      'agree': 'Eeyyee',
      'disagree': 'Lakki',
      'ok': 'TOLE',
      'uploadingPleaseWait': "Odeeffannoo olkaa'aa jira... Mee eegi",
      'uploadSuccessTitle': "Milkaa'e ✅",
      'uploadFailedTitle': "Olkaa'uun hin milkoofne ❌",
      'aiRespondIn': 'Afaan {language}tiin deebisi.',
      'profileSaved': "Piroofaayiliin milkaa'inaan olkaa'ame!",
      'farmProfile': 'Piroofaayilii Qonnaa',
      'myGreenhouses': 'Mana biqiltuu koo',
      'myGreenhousesSubtitle': 'Mana biqiltuu ati uumte ilaali fi bulchi',
      'searchGreenhouses': 'Mana biqiltuu barbaadi...',
      'clearSearch': 'Barbaacha qulqulleessi',
      'growing': 'Guddachaa jira',
      'planned': 'Karoorfame',
      'createGreenhouse': 'Mana biqiltuu uumi',
      'noGreenhousesYet': 'Mana biqiltuu hin jiru',
      'createFirstGreenhouseDescription':
          'Midhaan, jallisii fi meeshaalee karoorfachuuf mana biqiltuu kee jalqabaa uumi.',
      'noGreenhouseSearchMatches': 'Mana biqiltuu barbaacha kee wajjin walsimu hin jiru',
      'noFilterMatches': 'Ramaddii kana keessatti mana biqiltuu hin jiru',
      'tryDifferentSearch': 'Maqaa, gosa ijaarsaa ykn bakka biraa yaali.',
      'noFilterMatchesHelp': 'Mana biqiltuu dabalataa argachuuf filannoo biraa filadhu.',
      'signInToManageGreenhouses': 'Mana biqiltuu bulchuuf seeni',
      'signInGreenhousesDescription': 'Karoora mana biqiltuu kee herrega keetiif qofa argama.',
      'greenhouseLoadFailed': 'Mana biqiltuu fe’uun hin danda’amne',
      'structureIdea': 'Yaada ijaarsaa',
      'noActiveCrop': 'Midhaan hojii irra jiru hin jiru',
      'addCropToTrack': 'Hordoffii jalqabuuf midhaan dabali',
      'plantPositions': 'iddoowwan biqiltuu',
      'squareMeters': 'm²',
      'greenhousePendingSync': 'Jijjiiramoonni mana biqiltuu tokko tokko wal-simsiisuu eeggatu.',
      'syncNow': 'Amma wal-simsiisi',
      'pendingSync': 'Wal-simsiisuu eeggata',
      'dripIrrigation': 'Jallisii cophaatiin',
      'sprinkler': 'Sprinkler',
      'manualWatering': 'Harkaan obaasuu',
      'back': 'Deebi’i',
      'basicInfo': "Odeeffannoo Bu'uuraa",
      'farmerName': 'Maqaa Qonnaan Bulaa',
      'location': 'Bakka',
      'region': 'Naannoo',
      'zone': 'Godina',
      'woreda': 'Aanaa',
      'kebele': 'Ganda',
      'farmDetails': "Bal'ina Qonnaa",
      'farmSizeHectares': "Bal'ina Lafa (Heektaara)",
      'soilType': 'Gosa Biyyee',
      'irrigationType': 'Gosa Jallisii',
      'hasWaterAccess': 'Bishaan Argachuu',
      'farmingPractice': 'Gocha Qonnaa',
      'farmingType': 'Gosa Qonnaa',
      'subsistence': 'Ofii Fayyadamuuf',
      'commercial': 'Daldalaa',
      'mixed': 'Makaa',
      'experience': 'Muuxannoo',
      'usesChemicalFertilizers': "Xaa'oo Keemikaalaa Fayyadama",
      'usesOrganic': 'Mala Orgaanikii Fayyadama',
      'crops': 'Midhaanota',
      'currentCrops': 'Midhaanota Ammaa',
      'preferredCrops': 'Midhaanota Filataman',
      'equipment': 'Meeshaalee',
      'availableEquipment': 'Meeshaalee Jiran',
      'marketAccess': 'Gabaa Argachuu',
      'nearestMarket': 'Gabaa Dhihoo',
      'distanceToMarketKm': 'Fageenya Gabaa (km)',
      'hasTransport': 'Geejjiba Qaba',
      'saveProfile': "Piroofaayilii Olkaa'i",
      'marketPrices': 'Gatii Gabaa',
      'currentPrices': 'Gatii Ammaa',
      'priceHistory': 'Seenaa Gatii',
      'sellRecommendation': 'Gorsa Gurgurtaa',
      'getRecommendation': 'Gorsa Argadhu',
      'weatherAdvisor': 'Gorsaa Haala Qilleensaa',
      'currentWeather': 'Haala Qilleensaa Ammaa',
      'humidity': 'Jiidhina',
      'rain': 'Rooba',
      'wind': 'Bubbee',
      'weatherAlerts': 'Akeekkachiisa Qilleensaa',
      'farmingAdvice': 'Gorsa Qonnaa',
      'sevenDayForecast': 'Tilmaama Guyyaa 7',
      'today': "Har'a",
      'farmRecords': 'Galmee Qonnaa',
      'records': 'Galmeewwan',
      'analytics': 'Xiinxala',
      'summary': 'Cuunfaa',
      'addRecord': 'Galmee Dabali',
      'noRecords': 'Ammas galmeen hin jiru',
      'tapToAddRecord': 'Galmee jalqabaa dabaluuf + tuqi',
      'recordType': 'Gosa Galmee',
      'crop': 'Midhaan',
      'description': 'Ibsa',
      'amount': "Baay'ina",
      'category': 'Ramaddii',
      'quantity': 'Hamma',
      'date': 'Guyyaa',
      'notes': 'Yaadannoo',
      'required': 'Kutaan kun barbaachisaa dha',
      'totalExpenses': 'Baasii Waliigalaa',
      'totalIncome': 'Galii Waliigalaa',
      'netProfit': "Bu'aa Qulqulluu",
      'laborHours': "Sa'aatii Hojii",
      'incomeByMonth': "Galii Ji'aan",
      'harvestByCrop': 'Oomisha Midhaaniin',
      'expensesByCategory': 'Baasii Ramaddiiin',
      'noDataForAnalytics': 'Xiinxalaaf odeeffannoon hin jiru',
      'knowledgeBase': 'Kuusaa Beekumsaa',
      'searchArticles': 'Barruulee barbaadi...',
      'all': 'Hundaa',
      'noArticlesFound': 'Barruuleen hin argamne',
      'privacySettings': 'Iccitii fi Odeeffannoo',
      'dataCollection': 'Odeeffannoo Walitti Qabuu',
      'usageAnalytics': 'Xiinxala Itti Fayyadama',
      'usageAnalyticsDesc': 'Odeeffannoo maqaa malee app fooyyessuuf gargaari',
      'locationAccess': 'Bakka Argachuu',
      'locationAccessDesc': 'Haala qilleensaa fi gorsa midhaaniif fayyada',
      'dataSharing': 'Odeeffannoo Qooduu',
      'dataSharingDesc': 'Qorannoof odeeffannoo maqaa malee qoodi',
      'offlineMode': 'Haalata Offline',
      'offlineModeOnly': 'Offline Qofa',
      'offlineModeOnlyDesc':
          'Odeeffannoo yeroo kamuu gara duumeessaatti hin ergiin',
      'syncStatus': 'Haala Walsimsiisuu',
      'online': 'Sarara irra',
      'offline': 'Sarara alaa',
      'dataManagement': 'Bulchiinsa Odeeffannoo',
      'exportData': 'Odeeffannoo Koo Ergi',
      'exportDataDesc': 'Odeeffannoo qonnaa kee hunda buufadhu',
      'clearLocalData': 'Kuusaa Naannoo Haqi',
      'clearLocalDataDesc': 'Odeeffannoo kuufame meeshaa irraa haqi',
      'deleteAccount': 'Herrega Haqi',
      'deleteAccountDesc': 'Herrega fi odeeffannoo hunda yeroo hundaaf haqi',
      'deleteAccountWarning': "Gocha kana deebisuu hin danda'amu!",
      'clear': 'Haqi',
      'clearLocalDataConfirm':
          'Kun odeeffannoo kuufame hunda ni haqa. Itti fufi?',
      'localDataCleared': 'Kuusaan naannoo haqame',
      'exportingData': 'Odeeffannoo kee ergaa jira...',
      'dataExported': "Odeeffannoon milkaa'inaan ergame",
      'errorDeletingAccount': 'Herrega haquurratti dogoggora',
      'consentInfo': 'Odeeffannoo fi Walii Galtee',
      'dataWeCollect': 'Odeeffannoo Walitti Qabnu',
      'profileInfo': 'Odeeffannoo piroofaayilii',
      'locationData': 'Odeeffannoo bakka',
      'farmData': 'Odeeffannoo qonnaa fi midhaanii',
      'usageData': 'Odeeffannoo itti fayyadama app',
      'howWeUseData': 'Odeeffannoo Kee Akkamitti Fayyadamna',
      'dataUsageDesc':
          'Odeeffannoo kee gorsa midhaan dhuunfaa, akeekkachiisa qilleensaa, fi moodela AI keenya fooyyessuuf fayyadamna. Odeeffannoon kee nageenyaan kuufama, qaamota sadaffaaf hin gurguramne.',
      'privacyPolicy': 'Imaammata Iccitii',
      'termsOfService': 'Haala Tajaajilaa',
      'close': 'Cufi',
      // Disease Detection Enhanced
      'diseaseDetails': "Bal'ina Dhukkuba",
      'confidence': 'Amantaa',
      'high': "Ol'aanaa",
      'medium': 'Giddu-galeessa',
      'low': 'Gadi-aanaa',
      'unknown': 'Hin beekamne',
      'shareResults': "Bu'aa Qoodi",
      'saveToHistory': "Seenaa keessa Olkaa'i",
      'detectionHistory': "Seenaa Sakatta'iinsa",
      'noHistoryYet': "Ammas seenaan sakatta'iinsaa hin jiru",
      'clearHistory': 'Seenaa Haqi',
      'deleteEntry': 'Galmee Haqi',
      'healthy': 'Fayyaa',
      'diseased': 'Dhukkubsate',
      'analysisComplete': 'Xiinxalli Xumuurame',
      'selectImageFirst': 'Mee jalqaba suuraa filadhu',
      'modelNotInitialized':
          'Moodelli hin eegalamne. Furtuu API kee mirkaneessi.',
      'analyzing': 'Xiinxalaa jira...',
      'retryAnalysis': "Xiinxala Irradeebi'i",
      'viewDetails': "Bal'ina Ilaali",
      'confirm': 'Mirkaneessi',
      'gallery': 'Gaalaarii',
      'takePhoto': 'Suuraa Kaasi',
      'chooseSource': 'Madda Suuraa Filadhu',
      'recentDetections': "Sakatta'iinsa Dhihoo",
      'noDiseasesFound': 'Dhukkubni hin argamne',
      'plantHealthy': 'Biqiltuun kee fayyaa fakkaata!',
      'tapToAnalyze': "Xiinxaluuf Sakatta'i tuqi",
      'resultsSaved': "Bu'aan seenaa keessa olkaa'ame",
      'historyCleared': 'Seenaan haqame',
      // Crop Planning Enhanced
      'timeline': 'Sarara Yeroo',
      'progress': "Fooyya'iinsa",
      'overview': 'Haala Waliigalaa',
      'currentWeek': 'Torban Ammaa',
      'upcomingTasks': 'Hojii Dhufaa',
      'completedTasks': 'Hojii Xumurame',
      'pendingTasks': 'Hojii Eegaa Jiru',
      'markComplete': 'Akka Xumurametti Mallatteessi',
      'taskDetails': "Bal'ina Hojii",
      'startDate': 'Guyyaa Jalqabaa',
      'endDate': 'Guyyaa Xumuraa',
      'plantingProgress': "Fooyya'iinsa Dhaabbii",
      'weekProgress': "Fooyya'iinsa Torbanaa",
      'noTasksYet': 'Ammas hojiin hin jiru',
      'generatePlan': 'Karoora Uumi',
      'regeneratePlan': "Karoora Irra deebi'ii Uumi",
      'savePlan': "Karoora Olkaa'i",
      'planSaved': "Karoorri milkaa'inaan olkaa'ame!",
      'viewCalendar': "Kalaa'andarii Ilaali",
      'weekOf': 'Torban kan',
      'tasksForWeek': 'Hojii Torbanaa',
      'cropCalendar': "Kalaa'andarii Midhaanii",
      'farmingStage': 'Sadarkaa Qonnaa',
      'estimatedDuration': 'Turmaata Tilmaamame',
      'weeks': 'torbanota',
      'ready': "Qophaa'e",
      'inProgress': 'Hojjatamaa Jira',
      'completed': 'Xumuurame',
      'notStarted': 'Hin eegalamne',
    },
    'ta': {
      'appName': 'GreenPlan',
      'logout': 'வெளியேறு',
      'settings': 'அமைப்புகள்',
      'confirmLogoutTitle': 'வெளியேறுவதை உறுதிப்படுத்து',
      'confirmLogoutBody': 'நிச்சயமாக வெளியேற விரும்புகிறீர்களா?',
      'cancel': 'ரத்து செய்',
      'createTask': 'பணியை உருவாக்கு',
      'createdTasks': 'உருவாக்கப்பட்ட பணிகள்',
      'expectedEvents': 'எதிர்பார்க்கப்படும் நிகழ்வுகள்',
      'welcomeToApp': 'GreenPlan-க்கு வரவேற்கிறோம்',
      'tagline': 'இலங்கை விவசாயிகளுக்கான விவசாயத் திட்டமிடல்',
      'createAccount': 'கணக்கை உருவாக்கு',
      'firstName': 'முதல் பெயர்',
      'lastName': 'கடைசி பெயர்',
      'country': 'நாடு',
      'phoneNumber': 'தொலைபேசி எண்',
      'email': 'மின்னஞ்சல்',
      'password': 'கடவுச்சொல்',
      'confirmPassword': 'கடவுச்சொல்லை உறுதிப்படுத்து',
      'signUp': 'பதிவு செய்',
      'alreadyHaveAccount': 'ஏற்கனவே கணக்கு உள்ளதா?',
      'login': 'உள்நுழை',
      'dontHaveAccount': 'கணக்கு இல்லையா?',
      'language': 'மொழி',
      'languageEnglish': 'ஆங்கிலம்',
      'languageAmharic': 'அம்ஹாரிக்',
      'languageAfanOromo': 'அஃபான் ஓரோமோ',
      'languageTamil': 'தமிழ்',
      'save': 'சேமி',
      'camera': 'கேமரா',
      'detect': 'கண்டறி',
      'week': 'வாரம்',
      'days': 'நாட்கள்',
      'noCropsFound': 'பயிர்கள் எதுவும் இல்லை. பயிர்களைச் சேர்க்கவும்.',
      'plantingGuide': 'நடவு வழிகாட்டி',
      'plantIt': 'நடவு செய்',
      'agree': 'ஏற்கிறேன்',
      'disagree': 'ஏற்கவில்லை',
      'ok': 'சரி',
      'profileSaved': 'சுயவிவரம் வெற்றிகரமாகச் சேமிக்கப்பட்டது!',
      'farmProfile': 'பண்ணை சுயவிவரம்',
      'myGreenhouses': 'எனது பசுமைக்குடில்கள்',
      'myGreenhousesSubtitle': 'நீங்கள் உருவாக்கிய பசுமைக்குடில்களைப் பார்க்கவும் நிர்வகிக்கவும்',
      'searchGreenhouses': 'பசுமைக்குடில்களைத் தேடுங்கள்...',
      'clearSearch': 'தேடலை அழி',
      'growing': 'வளர்கிறது',
      'planned': 'திட்டமிடப்பட்டது',
      'createGreenhouse': 'பசுமைக்குடிலை உருவாக்கு',
      'noGreenhousesYet': 'இன்னும் பசுமைக்குடில்கள் இல்லை',
      'createFirstGreenhouseDescription':
          'பயிர்கள், நீர்ப்பாசனம் மற்றும் பொருட்களைத் திட்டமிட உங்கள் முதல் பசுமைக்குடிலை உருவாக்குங்கள்.',
      'noGreenhouseSearchMatches': 'உங்கள் தேடலுக்கு பசுமைக்குடில்கள் எதுவும் பொருந்தவில்லை',
      'noFilterMatches': 'இந்த வகையில் பசுமைக்குடில்கள் இல்லை',
      'tryDifferentSearch': 'வேறு பெயர், கட்டமைப்பு அல்லது இடத்தை முயற்சிக்கவும்.',
      'noFilterMatchesHelp': 'மேலும் பசுமைக்குடில்களைப் பார்க்க வேறு வடிகட்டியைத் தேர்ந்தெடுக்கவும்.',
      'signInToManageGreenhouses': 'உங்கள் பசுமைக்குடில்களை நிர்வகிக்க உள்நுழைக',
      'signInGreenhousesDescription': 'உங்கள் பசுமைக்குடில் திட்டங்கள் உங்கள் கணக்கிற்கு மட்டுமே கிடைக்கும்.',
      'greenhouseLoadFailed': 'பசுமைக்குடில்களை ஏற்ற முடியவில்லை',
      'structureIdea': 'கட்டமைப்பு பரிந்துரை',
      'noActiveCrop': 'செயலில் உள்ள பயிர் இல்லை',
      'addCropToTrack': 'கண்காணிப்பைத் தொடங்க பயிரைச் சேர்க்கவும்',
      'plantPositions': 'நடவு இடங்கள்',
      'squareMeters': 'm²',
      'greenhousePendingSync': 'சில பசுமைக்குடில் மாற்றங்கள் ஒத்திசைக்கக் காத்திருக்கின்றன.',
      'syncNow': 'இப்போது ஒத்திசை',
      'pendingSync': 'ஒத்திசைவு நிலுவையில்',
      'dripIrrigation': 'சொட்டு நீர்ப்பாசனம்',
      'sprinkler': 'தெளிப்பான்',
      'manualWatering': 'கைமுறை நீர்ப்பாசனம்',
      'back': 'பின்',
      'basicInfo': 'அடிப்படை தகவல்',
      'farmerName': 'விவசாயியின் பெயர்',
      'location': 'இடம்',
      'region': 'பகுதி',
      'zone': 'மண்டலம்',
      'farmDetails': 'பண்ணை விவரங்கள்',
      'soilType': 'மண் வகை',
      'crops': 'பயிர்கள்',
      'marketPrices': 'சந்தை விலைகள்',
      'currentPrices': 'தற்போதைய விலைகள்',
      'weatherAdvisor': 'வானிலை ஆலோசகர்',
      'currentWeather': 'தற்போதைய வானிலை',
      'humidity': 'ஈரப்பதம்',
      'rain': 'மழை',
      'wind': 'காற்று',
      'today': 'இன்று',
      'farmRecords': 'பண்ணை பதிவுகள்',
      'records': 'பதிவுகள்',
      'analytics': 'பகுப்பாய்வு',
      'summary': 'சுருக்கம்',
      'addRecord': 'பதிவைச் சேர்',
      'noRecords': 'இதுவரை பதிவுகள் இல்லை',
      'crop': 'பயிர்',
      'description': 'விளக்கம்',
      'amount': 'தொகை',
      'category': 'வகை',
      'quantity': 'அளவு',
      'date': 'தேதி',
      'notes': 'குறிப்புகள்',
      'required': 'இந்தப் புலம் அவசியம்',
      'knowledgeBase': 'அறிவுத் தளம்',
      'searchArticles': 'கட்டுரைகளைத் தேடு...',
      'all': 'அனைத்தும்',
      'noArticlesFound': 'கட்டுரைகள் எதுவும் இல்லை',
      'privacyPolicy': 'தனியுரிமைக் கொள்கை',
      'termsOfService': 'சேவை விதிமுறைகள்',
      'close': 'மூடு',
      'diseaseDetails': 'நோய் விவரங்கள்',
      'confidence': 'நம்பகத்தன்மை',
      'healthy': 'ஆரோக்கியமானது',
      'diseased': 'நோய் பாதித்தது',
      'gallery': 'புகைப்படத் தொகுப்பு',
      'takePhoto': 'புகைப்படம் எடு',
      'timeline': 'காலவரிசை',
      'progress': 'முன்னேற்றம்',
      'overview': 'கண்ணோட்டம்',
      'upcomingTasks': 'வரவிருக்கும் பணிகள்',
      'completedTasks': 'முடிக்கப்பட்ட பணிகள்',
      'pendingTasks': 'நிலுவையிலுள்ள பணிகள்',
      'startDate': 'தொடக்க தேதி',
      'endDate': 'முடிவு தேதி',
      'generatePlan': 'திட்டத்தை உருவாக்கு',
      'savePlan': 'திட்டத்தைச் சேமி',
      'planSaved': 'திட்டம் வெற்றிகரமாகச் சேமிக்கப்பட்டது!',
      'dashboardError': 'ஏதோ தவறு ஏற்பட்டது',
      'dashboardLoadError': 'டாஷ்போர்டை ஏற்ற முடியவில்லை',
      'quickActions': 'விரைவு செயல்கள்',
      'startFarmingJourney': 'உங்கள் விவசாயப் பயணத்தைத் தொடங்குங்கள்',
      'trackCropProgress': 'பயிர் வளர்ச்சியைக் கண்காணிக்கவும்',
      'upcomingFarmingActivities': 'வரவிருக்கும் விவசாய நடவடிக்கைகள்',
      'activeCrops': 'செயலில் உள்ள பயிர்கள்',
      'totalTasks': 'மொத்த பணிகள்',
      'weather': 'வானிலை',
      'retry': 'மீண்டும் முயற்சி செய்',
      'scanDisease': 'நோயைக் கண்டறி',
      'prices': 'விலைகள்',
      'knowledge': 'அறிவு',
      'aiDoctor': 'AI மருத்துவர்',
      'yieldPrediction': 'விளைச்சல் கணிப்பு',
      'fieldMap': 'வயல் வரைபடம்',
      'noCropsYet': 'இன்னும் பயிர்கள் இல்லை',
      'signInToViewCropPlans': 'பயிர் திட்டங்களைப் பார்க்க உள்நுழையவும்',
      'backToHome': 'முகப்புக்குத் திரும்பு',
      'myCrops': 'எனது பயிர்கள்',
      'unableToLoadCrops': 'பயிர்களை ஏற்ற முடியவில்லை',
      'checkConnectionRetry': 'இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்',
      'startFirstCropPlan': 'முதல் பயிர் திட்டத்தைத் தொடங்குங்கள்',
      'cropLabel': 'பயிர்',
      'farmer': 'விவசாயி',
      'phoneVerified': 'தொலைபேசி சரிபார்க்கப்பட்டது',
      'verifyPhone': 'தொலைபேசியைச் சரிபார்க்கவும்',
      'greetingMorning': 'காலை வணக்கம்',
      'greetingAfternoon': 'மதிய வணக்கம்',
      'greetingEvening': 'மாலை வணக்கம்',
      'home': 'முகப்பு',
      'cropsNav': 'பயிர்கள்',
      'add': 'சேர்',
      'profileNav': 'சுயவிவரம்',
      'aiCropDoctor': 'AI பயிர் மருத்துவர்',
      'fieldMapping': 'வயல் வரைபடம்',
      'aiPoweredGuidance': 'AI மூலம் விவசாய வழிகாட்டுதல்',
      'detectDisease': 'நோயைக் கண்டறி',
      'scanPlantLeaves': 'தாவர இலைகளில் நோயைச் சரிபார்க்கவும்',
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
