// ignore_for_file: camel_case_types

// ignore_for_file: directives_ordering

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/Home/created_task.dart';
import 'package:smart_gebere/Home/expected_event.dart';
import 'package:smart_gebere/settings/settings_page.dart';
import 'package:smart_gebere/features/farm_profile/my_profile_page.dart';
import 'package:smart_gebere/features/farm_records/farm_records_page.dart';
import 'package:smart_gebere/features/weather_advisor/weather_advisor_page.dart';
import 'package:smart_gebere/features/knowledge_base/knowledge_base_page.dart';
import 'package:smart_gebere/features/privacy/privacy_page.dart';
import 'package:smart_gebere/features/ai_doctor/ai_crop_doctor_page.dart';
import 'package:smart_gebere/features/yield_prediction/yield_prediction_page.dart';
import 'package:smart_gebere/features/field_mapping/field_mapping_page.dart';
import 'package:smart_gebere/Disease_page/DiseaseDetection.dart' as disease;
import 'package:smart_gebere/Home/created_task.dart';
import 'package:smart_gebere/Home/dashboard_summary.dart';
import 'package:smart_gebere/Home/expected_event.dart';
import 'package:smart_gebere/Home/widgets/dashboard_stat_card.dart';
import 'package:smart_gebere/Home/widgets/home_feature_sections.dart';
import 'package:smart_gebere/Home/widgets/reference_dashboard.dart';
import 'package:smart_gebere/auth/phone_verification/verify_otp_page.dart';
import 'package:smart_gebere/core/services/connectivity_service.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/core/services/weather_service.dart';
import 'package:smart_gebere/Home/home_dashboard_repository.dart';
import 'package:smart_gebere/core/widgets/green_plan_bottom_navigation_bar.dart';
import 'package:smart_gebere/features/ai_doctor/ai_crop_doctor_page.dart';
import 'package:smart_gebere/features/crop_library/crop_library_page.dart';
import 'package:smart_gebere/features/crop_recommendation/crop_recommendation_page.dart';
import 'package:smart_gebere/features/farm_profile/farm_profile_page.dart';
import 'package:smart_gebere/features/farm_records/farm_records_page.dart';
import 'package:smart_gebere/features/farming_calendar/farming_agenda_page.dart';
import 'package:smart_gebere/features/farming_calendar/farming_calendar_page.dart';
import 'package:smart_gebere/features/field_mapping/field_mapping_page.dart';
import 'package:smart_gebere/features/finance/finance_page.dart';
import 'package:smart_gebere/features/growing_operations/data/firestore_fertilizer_inventory_repository.dart';
import 'package:smart_gebere/features/growing_operations/data/firestore_fertilizer_recipe_repository.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_inventory_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_designer_module.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/my_greenhouses_page.dart';
import 'package:smart_gebere/features/growing_operations/data/firestore_fertilizer_schedule_repository.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_schedule_page.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/features/harvest/data/harvest_repository.dart';
import 'package:smart_gebere/features/harvest/harvest_calendar_page.dart';
import 'package:smart_gebere/features/harvest/log_harvest_page.dart';
import 'package:smart_gebere/features/knowledge_base/knowledge_base_page.dart';
import 'package:smart_gebere/features/market_prices/market_prices_page.dart';
import 'package:smart_gebere/features/notifications/notification_inbox.dart';
import 'package:smart_gebere/features/notifications/notifications_page.dart';
import 'package:smart_gebere/features/privacy/privacy_page.dart';
import 'package:smart_gebere/features/weather_advisor/weather_advisor_page.dart';
import 'package:smart_gebere/features/yield_prediction/yield_prediction_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/settings_page.dart';
import 'package:smart_gebere/task_management/descrition.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

class Home_Screen extends StatefulWidget {
  const Home_Screen({super.key});

  @override
  State<Home_Screen> createState() => _Home_ScreenState();
}

class _Home_ScreenState extends State<Home_Screen>
    with TickerProviderStateMixin {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _inbox = NotificationInbox();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int _selectedIndex = 0;
  Map<String, dynamic>? _weatherData;
  bool _weatherLoading = true;
  int _taskCount = 0;
  int _cropCount = 0;
  bool _isLoading = true;
  String? _dashboardError;
  String? _activeUserId;
  int _dashboardRequest = 0;
  int _dashboardContentRevision = 0;
  bool _hasHandledAuthState = false;
  bool _isOpeningDestination = false;
  late final StreamSubscription<User?> _authSubscription;
  final DashboardGateway _dashboardGateway = FirestoreDashboardGateway();
  final HomeDashboardDataSource _homeDashboardRepository =
      HomeDashboardRepository();
  final PersonalProfileGateway _personalProfileGateway =
      PersonalProfileRepository();
  Stream<PersonalProfile?> _personalProfileStream =
      Stream<PersonalProfile?>.value(null);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
    _authSubscription =
        FirebaseAuth.instance.userChanges().listen(_onAuthChanged);
  }

  @override
  void dispose() {
    _inbox.dispose();
    _authSubscription.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _onAuthChanged(User? user) {
    final userId = user?.uid;
    if (_hasHandledAuthState && _activeUserId == userId) return;
    _hasHandledAuthState = true;
    _connectInbox(userId);
    _dashboardRequest++;
    if (mounted) {
      setState(() {
        _activeUserId = userId;
        _personalProfileStream = userId == null
            ? Stream<PersonalProfile?>.value(null)
            : _personalProfileGateway.watchCurrent();
        _cropCount = 0;
        _taskCount = 0;
        _dashboardError = null;
        _isLoading = userId != null;
      });
    } else {
      _activeUserId = userId;
      _personalProfileStream = userId == null
          ? Stream<PersonalProfile?>.value(null)
          : _personalProfileGateway.watchCurrent();
    }
    if (userId != null) {
      unawaited(_loadDashboardData(userId, _dashboardRequest));
    }
  }

  Future<void> _loadDashboardData(String userId, int request) async {
    // Load cached weather first for instant display
    final cachedWeather = OfflineStorage.getCachedWeather('current');
    if (cachedWeather != null && mounted) {
      setState(() => _weatherData = cachedWeather);
    }

    // Fetch fresh weather in background
    unawaited(_fetchWeatherData());

    try {
      final summary = await _dashboardGateway.loadSummary(userId);
      if (!_isCurrentDashboardRequest(userId, request)) return;
      setState(() {
        _cropCount = summary.cropCount;
        _taskCount = summary.taskCount;
        _isLoading = false;
      });
    } on FirebaseException catch (error) {
      if (!_isCurrentDashboardRequest(userId, request)) return;
      setState(() {
        _dashboardError = error.code == 'permission-denied'
            ? AppLocalizations.of(context).dashboardError
            : AppLocalizations.of(context).dashboardLoadError;
        _isLoading = false;
      });
    } on Object catch (error) {
      if (!_isCurrentDashboardRequest(userId, request)) return;
      debugPrint('[Home] Error loading dashboard data: $error');
      setState(() {
        _dashboardError = AppLocalizations.of(context).dashboardLoadError;
        _isLoading = false;
      });
    }
  }

  bool _isCurrentDashboardRequest(String userId, int request) =>
      mounted && _activeUserId == userId && _dashboardRequest == request;

  void _retryDashboard() {
    final userId = _activeUserId;
    if (userId == null) return;
    final request = ++_dashboardRequest;
    setState(() {
      _dashboardError = null;
      _isLoading = true;
    });
    unawaited(_loadDashboardData(userId, request));
  }

  /// Prevents a double tap from placing the same protected page on the stack.
  Future<void> _openDestination(
    Widget page, {
    bool refreshDashboardOnReturn = true,
  }) async {
    if (_isOpeningDestination || !mounted) return;
    setState(() => _isOpeningDestination = true);
    try {
      await Navigator.of(context)
          .push(MaterialPageRoute<Widget>(builder: (_) => page));
    } finally {
      if (mounted) {
        setState(() => _isOpeningDestination = false);
        if (refreshDashboardOnReturn) _refreshDashboardContent();
      }
    }
  }

  Future<void> _openProfile() async {
    if (!mounted || FirebaseAuth.instance.currentUser == null) return;
    await _openDestination(
      _buildProfilePage(AppLocalizations.of(context)),
      refreshDashboardOnReturn: false,
    );
  }

  void _refreshDashboardContent() {
    if (!mounted) return;
    setState(() => _dashboardContentRevision++);
    if (_activeUserId != null) _retryDashboard();
  }

  String _displayName(PersonalProfile? profile, User? user) {
    final profileName =
        '${profile?.firstName ?? ''} ${profile?.lastName ?? ''}'.trim();
    if (profileName.isNotEmpty) return profileName;
    final authName = user?.displayName?.trim();
    if (authName != null && authName.isNotEmpty) return authName;
    final email = profile?.email.trim();
    if (email != null && email.isNotEmpty) return email;
    final authEmail = user?.email?.trim();
    if (authEmail != null && authEmail.isNotEmpty) return authEmail;
    return 'Farmer';
  }

  Future<void> _showNotificationsUnavailable() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).inlineText('Notifications unavailable')),
        content: Text(AppLocalizations.of(context).inlineText('GreenPlan does not currently have a notification inbox or unread-notification service.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).inlineText('Close')),
          ),
        ],
      ),
    );
  }

  Future<void> _fetchWeatherData() async {
    if (mounted) setState(() => _weatherLoading = true);
    try {
      final weather = await WeatherService.instance.getCurrentWeather();
      if (mounted) {
        setState(() {
          _weatherData = weather;
          _weatherLoading = false;
        });
      }
    } on Object catch (e) {
      debugPrint('[Home] Error fetching weather: $e');
      // Weather display will show '--' if no data available
      if (mounted) setState(() => _weatherLoading = false);
    }
  }

  String _getWeatherTemperature() {
    if (_weatherData == null) return '--\u00B0C';
    final temp = _weatherData!['current']?['temperature_2m'];
    if (temp == null) return '--\u00B0C';
    return '${temp.toStringAsFixed(0)}\u00B0C';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final connectivity = Provider.of<ConnectivityService>(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final navigationWidth = screenWidth < homeDashboardMaxWidth
        ? screenWidth
        : homeDashboardMaxWidth;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFEFFAF2),
      drawer: _buildDrawer(context, l10n),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: _buildBodyContent(_selectedIndex, l10n, connectivity),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: SizedBox(
          width: navigationWidth,
          child: GreenPlanBottomNavigationBar(
            currentIndex: _selectedIndex,
            onDestinationSelected: _selectPrimaryDestination,
          ),
        ),
      ),
      floatingActionButtonLocation: const _HomeContentFabLocation(),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => _openDestination(const AgriculturePage()),
              backgroundColor: const Color(0xFF159800),
              shape: const StadiumBorder(),
              icon: const Icon(Icons.add, color: Colors.white),
              label: Text(
                l10n.createTask,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildBodyContent(
    int index,
    AppLocalizations l10n,
    ConnectivityService connectivity,
  ) {
    switch (index) {
      case 0:
        return _buildHomePage(l10n, connectivity);
      case 1:
        return GreenhouseDesignerModule(
          key:
              ValueKey(_activeUserId ?? FirebaseAuth.instance.currentUser?.uid),
          ownerUid: _activeUserId ?? FirebaseAuth.instance.currentUser?.uid,
        );
      case 2:
        return AICropDoctorPage(
          onDestinationSelected: _selectPrimaryDestination,
          onNotifications: () => _openNotifications(
            FirebaseAuth.instance.currentUser?.displayName ?? l10n.farmerName,
          ),
        );
      case 3:
        return _buildCalendarPage(l10n);
      case 4:
        return _buildAnalyticsPage(l10n);
      default:
        return _buildHomePage(l10n, connectivity);
    }
  }

  void _selectPrimaryDestination(int index) {
    // Re-selecting an item is deliberately a no-op: it avoids duplicate
    // routes while keeping the selected tab stable for Android back behavior.
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  /* Widget _buildCalendarPage(AppLocalizations l10n) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).inlineText('Calendar'),
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  size: 64,
                  color: Color(0xFF2E7D32),
                ),
                const SizedBox(height: 16),
                Text(AppLocalizations.of(context).inlineText('Crop calendar'),
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(AppLocalizations.of(context).inlineText('Create or open a crop plan in Designer to view its existing planting timeline and calendar.'),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: Colors.grey[700]),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => _selectPrimaryDestination(1),
                  icon: const Icon(Icons.agriculture_rounded),
                  label: Text(l10n.createTask),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  } */
  Widget _buildCalendarPage(AppLocalizations l10n) => FarmingCalendarPage(
        ownerUid: _activeUserId,
        displayName:
            FirebaseAuth.instance.currentUser?.displayName ?? l10n.farmerName,
        onMenu: () => _scaffoldKey.currentState?.openDrawer(),
        onProfile: () => unawaited(_openProfile()),
        onNotifications: () => _openNotifications(l10n.farmerName),
        unreadCount: _inbox.unreadCount,
        onDesigner: () => _selectPrimaryDestination(1),
  );

  // ===================== HOME PAGE =====================
  Widget _buildHomePage(
    AppLocalizations l10n,
    ConnectivityService connectivity,
  ) {
    final user = FirebaseAuth.instance.currentUser;

    // Modern dashboard: reference UI with authenticated data sources.
    return StreamBuilder<PersonalProfile?>(
      stream: _personalProfileStream,
      builder: (context, snapshot) => AnimatedBuilder(
        animation: _inbox,
        builder: (context, _) => ReferenceDashboard(
          displayName: _displayName(snapshot.data, user),
          profilePhotoPath: snapshot.data?.photoPath,
          profilePhotoUrl: snapshot.data?.profileImage?.secureUrl,
          onNotifications: () => _openNotifications(
            _displayName(snapshot.data, user),
          ),
          unreadCount: _inbox.unreadCount,
          greeting: _getGreeting(),
          temperature: _getWeatherTemperature(),
          condition: (_weatherData?['condition'] as String?) ?? l10n.weather,
          weatherData: _weatherData,
          weatherLoading: _weatherLoading,
          onRetryWeather: _fetchWeatherData,
          onSettings: () => unawaited(_openProfile()),
          onGreenhouses: () => unawaited(_openMyGreenhouses()),
          onOpenSettings: () => unawaited(
            _openDestination(
              const SettingsPage(),
              refreshDashboardOnReturn: false,
            ),
          ),
          onEvents: () => _selectPrimaryDestination(3),
          onLogout: () => unawaited(_confirmLogout(context, l10n)),
          onWeather: () => _openDestination(const WeatherAdvisorPage()),
          onCrops: () => _openDestination(_buildCropsPage(l10n)),
          stats: _buildStatsRow(l10n),
          actions: _buildQuickActionsRow(l10n),
          error: _dashboardError == null ? null : _buildDashboardError(l10n),
          createdTasks: SizedBox(
            height: 160 * MediaQuery.textScalerOf(context).scale(1),
            child: SlideableCreatedTasks(
              key:
                  ValueKey('created-$_activeUserId-$_dashboardContentRevision'),
              onDataChanged: _refreshDashboardContent,
              userId: _activeUserId,
              dataSource: _homeDashboardRepository,
            ),
          ),
          expectedEvents: SizedBox(
            height: 95 * MediaQuery.textScalerOf(context).scale(1),
            child: SlideableExpectedEvents(
              key: ValueKey('events-$_activeUserId-$_dashboardContentRevision'),
              userId: _activeUserId,
              dataSource: _homeDashboardRepository,
            ),
          ),
        ),
      ),
    );
  }

  void _connectInbox(String? uid) {
    unawaited(
      _inbox.connect(
        uid,
        reminders:
            uid == null ? null : HarvestRepository.instance.watchReminders(),
      ),
    );
  }

  Future<void> _openNotifications(String displayName) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (notificationContext) => NotificationsPage(
            inbox: _inbox,
            displayName: displayName,
            onRetry: () => _connectInbox(_activeUserId),
            onMenu: () {
              Navigator.pop(notificationContext);
              _scaffoldKey.currentState?.openDrawer();
            },
            onProfile: () => unawaited(_openProfile()),
            onDestination: (index) {
              Navigator.pop(notificationContext);
              _selectPrimaryDestination(index);
            },
            onOpen: (destination) {
              switch (destination) {
                case NoticeDestination.calendar:
                  _selectPrimaryDestination(3);
                case NoticeDestination.harvest:
                  _openDestination(const HarvestCalendarPage());
                case NoticeDestination.schedule:
                  _openDestination(
                    _buildCropsPage(AppLocalizations.of(context)),
                  );
                case NoticeDestination.weather:
                  _openDestination(const WeatherAdvisorPage());
                case NoticeDestination.knowledge:
                  _openDestination(const KnowledgeBasePage());
              }
            },
          ),
        ),
      );

  Widget _buildStatsRow(AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: _buildEnhancedStatCard(
            icon: Icons.grass,
            label: l10n.activeCrops,
            value: _isLoading
                ? '...'
                : _dashboardError != null
                    ? '—'
                    : '$_cropCount',
            color: const Color(0xFF4CAF50),
            gradient: [const Color(0xFF65CE00), const Color(0xFF008314)],
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _buildEnhancedStatCard(
            icon: Icons.task_alt,
            label: l10n.totalTasks,
            value: _isLoading
                ? '...'
                : _dashboardError != null
                    ? '—'
                    : '$_taskCount',
            color: const Color(0xFF2196F3),
            gradient: [const Color(0xFF22CDEB), const Color(0xFF0060F4)],
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardError(AppLocalizations l10n) {
    return Semantics(
      label: l10n.dashboardError,
      child: Material(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _dashboardError!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.red.shade900,
                  ),
                ),
              ),
              TextButton(
                onPressed: _retryDashboard,
                child: Text(AppLocalizations.of(context).text('tryAgain')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required List<Color> gradient,
  }) {
    return DashboardStatCard(
      icon: icon,
      label: label,
      value: value,
      colors: gradient,
    );
  }

  Widget _buildQuickActionsRow(AppLocalizations l10n) {
    // Keep the dev-provided primary actions and insert the additional
    // screenshot actions without changing their established destinations.
    final actions = <HomeQuickAction>[
      ...homePrimaryActions(
        l10n: l10n,
        onOpen: (destination) {
          final Widget page = switch (destination) {
            HomePrimaryDestination.createTask => const AgriculturePage(),
            HomePrimaryDestination.scanDisease => const disease.ImageAnalyzer(),
            HomePrimaryDestination.weather => const WeatherAdvisorPage(),
            HomePrimaryDestination.knowledge => const KnowledgeBasePage(),
            HomePrimaryDestination.aiDoctor => const AICropDoctorPage(),
            HomePrimaryDestination.yieldPrediction =>
              const YieldPredictionPage(),
            HomePrimaryDestination.fieldMap => const FieldMappingPage(),
          };
          unawaited(_openDestination(page));
        },
      ),
    ];

    final designerAction = HomeQuickAction(
      label: l10n.text('dashboardDesigner'),
      icon: Icons.eco_outlined,
      color: const Color(0xFF176B45),
      onTap: () => _selectPrimaryDestination(1),
    );
    final pricesAction = HomeQuickAction(
      label: l10n.prices,
      icon: Icons.trending_up,
      color: const Color(0xFF1565C0),
      onTap: () => unawaited(_openDestination(const MarketPricesPage())),
    );

    // Existing homePrimaryActions begins with Create Task and Scan Disease.
    // Insert Designer second and Prices fourth, matching the reference image.
    actions.insert(actions.isEmpty ? 0 : 1, designerAction);
    actions.insert(actions.length < 3 ? actions.length : 3, pricesAction);
    return HomeQuickActions(
      referenceLayout: true,
      onOpenFeature: _openHomeFeature,
      existingActions: actions,
    );
  }

  void _openHomeFeature(HomeFeatureDestination destination) {
    final Widget page;
    switch (destination) {
      case HomeFeatureDestination.reminders:
        page = const FarmingAgendaPage(agenda: FarmingAgenda.reminders);
        break;
      case HomeFeatureDestination.myGreenhouses:
        unawaited(_openMyGreenhouses());
        return;
      case HomeFeatureDestination.mixCalculator:
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid == null) return;
        page = FertilizerMixCalculatorPage(
          recipeRepository: FirestoreFertilizerRecipeRepository(
            ownerUid: uid,
          ),
        );
        break;
      case HomeFeatureDestination.incomeTracker:
        page = const IncomeTrackerPage();
        break;
      case HomeFeatureDestination.fertilizerSchedule:
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid == null) return;
        page = FertilizerSchedulePage(
          repository: FirestoreFertilizerScheduleRepository(ownerUid: uid),
        );
        break;
      case HomeFeatureDestination.inventory:
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid == null) {
          GreenPlanPopupTheme.showSnackBar(
            context,
            message:
                AppLocalizations.of(context).text('fertilizerInventorySignIn'),
            tone: GreenPlanFeedbackTone.warning,
            icon: Icons.lock_outline,
          );
          return;
        }
        page = FertilizerInventoryPage(
          repository: FirestoreFertilizerInventoryRepository(ownerUid: uid),
        );
        break;
      case HomeFeatureDestination.costAnalysis:
        page = const CostAnalysisPage();
        break;
      case HomeFeatureDestination.cropAdvisor:
        page = const CropRecommendationPage();
        break;
      case HomeFeatureDestination.cropLibrary:
        page = const CropLibraryPage();
        break;
      case HomeFeatureDestination.newPlan:
      case HomeFeatureDestination.plantingLog:
      case HomeFeatureDestination.growthCalendar:
        return;
      case HomeFeatureDestination.harvestCalendar:
        page = const HarvestCalendarPage();
        break;
      case HomeFeatureDestination.logHarvest:
        page = const LogHarvestPage();
        break;
    }
    _openDestination(page);
  }

  Future<void> _openMyGreenhouses() {
    final ownerUid = FirebaseAuth.instance.currentUser?.uid;
    return _openDestination(MyGreenhousesPage.forOwner(ownerUid));
  }

  Widget _buildEnhancedSectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with gradient
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.1),
                  color.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withValues(alpha: 0.8), color],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[400],
                  size: 16,
                ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  // ===================== CROPS PAGE =====================
  // ignore: unused_element
  Widget _buildCropsPage(AppLocalizations l10n) {
    final userId = _activeUserId;
    if (userId == null) {
      return _buildEmptyState(
        icon: Icons.grass,
        title: l10n.text('noCropsYet'),
        subtitle: l10n.text('signInToViewCropPlans'),
        buttonText: l10n.text('backToHome'),
        onPressed: () => setState(() => _selectedIndex = 0),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          l10n.text('myCrops'),
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('Farmers')
            .doc(userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildEmptyState(
              icon: Icons.error_outline,
              title: l10n.text('unableToLoadCrops'),
              subtitle: l10n.text('checkConnectionRetry'),
              buttonText: l10n.text('retry'),
              onPressed: () => setState(() {}),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return _buildEmptyState(
              icon: Icons.grass,
              title: l10n.text('noCropsYet'),
              subtitle: l10n.text('createFirstCropPlan'),
              buttonText: l10n.createTask,
              onPressed: () => _openDestination(const AgriculturePage()),
            );
          }

          final crops = snapshot.data!.data();
          final cropList = (crops?['crops'] as List?)
                  ?.whereType<Map<String, dynamic>>()
                  .map(Map<String, dynamic>.from)
                  .toList() ??
              const <Map<String, dynamic>>[];

          if (cropList.isEmpty) {
            return _buildEmptyState(
              icon: Icons.grass,
              title: l10n.text('noCropsYet'),
              subtitle: l10n.text('createFirstCropPlan'),
              buttonText: l10n.createTask,
              onPressed: () => _openDestination(const AgriculturePage()),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: cropList.length,
            itemBuilder: (context, index) {
              return _buildCropCard(cropList[index], l10n);
            },
          );
        },
      ),
    );
  }

  Widget _buildCropCard(Map<String, dynamic> crop, AppLocalizations l10n) {
    final weeks = crop['weeks'] as List<dynamic>? ?? [];
    final progress = _calculateCropProgress(weeks);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF43A047).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Crop icon
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.eco, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 16),
            // Crop info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (crop['name'] as String?) ?? l10n.cropLabel,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n
                        .text('weeksPlanned')
                        .replaceAll('{n}', '${weeks.length}'),
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            // Progress indicator
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    value: progress / 100,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 5,
                  ),
                ),
                Text(AppLocalizations.of(context).inlineText('$progress%'),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _calculateCropProgress(List<dynamic> weeks) {
    if (weeks.isEmpty) return 0;
    final now = DateTime.now();
    var completed = 0;
    for (final week in weeks) {
      final dateRange = week['date_range'] as List<dynamic>?;
      if (dateRange != null && dateRange.length >= 2) {
        final endDate = DateTime.tryParse(dateRange[1].toString());
        if (endDate != null && now.isAfter(endDate)) {
          completed++;
        }
      }
    }
    return ((completed / weeks.length) * 100).round();
  }

  // ===================== ANALYTICS PAGE =====================
  Widget _buildAnalyticsPage(AppLocalizations l10n) {
    return const FinancePage(embedded: true, dashboardOnly: true);
  }

  // ===================== PROFILE PAGE =====================
  Widget _buildProfilePage(AppLocalizations l10n) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF2E7D32),
            flexibleSpace: FlexibleSpaceBar(
              background: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: Text(
                            (user?.displayName?.isNotEmpty ?? false)
                                ? user!.displayName![0].toUpperCase()
                                : 'F',
                            style: GoogleFonts.poppins(
                              fontSize: 36,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      StreamBuilder<PersonalProfile?>(
                        stream: PersonalProfileRepository().watchCurrent(),
                        builder: (context, snapshot) => Text(
                          _displayName(snapshot.data, user),
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildProfileMenuItem(
                    icon: Icons.verified_user_outlined,
                    title: user?.phoneNumber?.isNotEmpty ?? false
                        ? l10n.phoneVerified
                        : l10n.verifyPhone,
                    onTap: () => _openPhoneVerification(user),
                  ),
                  _buildProfileMenuItem(
                    icon: Icons.person_outline,
                    title: l10n.myProfile,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<Widget>(
                        builder: (_) => const MyProfilePage(),
                      ),
                    ),
                  ),
                  _buildProfileMenuItem(
                    icon: Icons.settings,
                    title: l10n.settings,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<Widget>(
                        builder: (_) => const SettingsPage(),
                      ),
                    ),
                  ),
                  _buildProfileMenuItem(
                    icon: Icons.privacy_tip_outlined,
                    title: l10n.privacySettings,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<Widget>(
                        builder: (_) => const PrivacyPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmLogout(context, l10n),
                      icon: const Icon(Icons.logout),
                      label: Text(l10n.logout),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: GreenPlanPopupTheme.destructiveSurface,
                        foregroundColor: GreenPlanPopupTheme.error,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openPhoneVerification(User? user) async {
    if (user == null) return;
    try {
      final personal = await _personalProfileGateway.watchCurrent().first;
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != user.uid) {
        return;
      }
      final phone = personal?.phone;
      if (user.phoneNumber?.isNotEmpty ?? false) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).text('phoneVerified')),
          ),
        );
      } else if (phone == null || phone.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(AppLocalizations.of(context).text('addSriLankanPhone')),
          ),
        );
      } else {
        unawaited(_openDestination(VerifyOtpPage(phoneNumber: phone)));
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(AppLocalizations.of(context).text('profileLoadFailed')),
          ),
        );
      }
    }
  }

  Widget _buildProfileMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF2E7D32)),
          ),
          title: Text(
            title,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 64, color: const Color(0xFF4CAF50)),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: GoogleFonts.poppins(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child:
                  Text(buttonText, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final l10n = AppLocalizations.of(context);
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 17) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }

  Widget _buildDrawer(BuildContext context, AppLocalizations l10n) {
    final user = FirebaseAuth.instance.currentUser;

    return Drawer(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
            stops: [0.0, 0.3],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header
            Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 20,
                left: 20,
                right: 20,
                bottom: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StreamBuilder<PersonalProfile?>(
                    stream: _personalProfileStream,
                    builder: (context, snapshot) {
                      final displayName = _displayName(snapshot.data, user);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: Colors.white,
                            child: Text(
                              displayName[0].toUpperCase(),
                              style: GoogleFonts.poppins(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2E7D32),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            displayName,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  Text(
                    user?.email ?? '',
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            Material(
              color: Colors.white,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildDrawerItem(
                    context,
                    icon: Icons.warehouse_outlined,
                    title: l10n.myGreenhouses,
                    color: const Color(0xFF2E7D32),
                    onTap: () => unawaited(_openMyGreenhouses()),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.person_outline,
                    title: l10n.myProfile,
                    color: const Color(0xFF2E7D32),
                    page: const MyProfilePage(),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.book_outlined,
                    title: l10n.farmRecords,
                    color: const Color(0xFF2E7D32),
                    page: const FarmRecordsPage(),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.trending_up,
                    title: l10n.prices,
                    color: const Color(0xFF1565C0),
                    page: const MarketPricesPage(),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.cloud,
                    title: l10n.weatherAdvisor,
                    color: const Color(0xFF0277BD),
                    page: const WeatherAdvisorPage(),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.library_books,
                    title: l10n.knowledgeBase,
                    color: const Color(0xFF00695C),
                    page: const KnowledgeBasePage(),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Divider(),
                  ),
                  // AI & Advanced Features Section
                  _buildDrawerItem(
                    context,
                    icon: Icons.medical_services,
                    title: l10n.text('aiCropDoctor'),
                    color: const Color(0xFF9C27B0),
                    page: const AICropDoctorPage(),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.auto_graph,
                    title: l10n.text('yieldPrediction'),
                    color: const Color(0xFF3F51B5),
                    page: const YieldPredictionPage(),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.map,
                    title: l10n.text('fieldMapping'),
                    color: const Color(0xFF795548),
                    page: const FieldMappingPage(),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Divider(),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.settings,
                    title: l10n.settings,
                    color: Colors.grey[700] ?? Colors.grey,
                    page: const SettingsPage(),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.privacy_tip,
                    title: l10n.privacySettings,
                    color: const Color(0xFF37474F),
                    page: const PrivacyPage(),
                  ),
                  const SizedBox(height: 20),
                  // Logout button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmLogout(context, l10n),
                        icon: const Icon(Icons.logout, color: Colors.red),
                        label: Text(
                          l10n.logout,
                          style: const TextStyle(color: Colors.red),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    Widget? page,
    VoidCallback? onTap,
  }) {
    assert(page != null || onTap != null);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          title: Text(
            title,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
          onTap: () {
            Navigator.pop(context);
            if (onTap != null) {
              onTap();
            } else {
              unawaited(_openDestination(page!));
            }
          },
        ),
      ),
    );
  }

  Future<void> _confirmLogout(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.logout, color: Colors.red),
            ),
            const SizedBox(width: 12),
            Text(l10n.confirmLogoutTitle),
          ],
        ),
        content: Text(l10n.confirmLogoutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: GreenPlanPopupTheme.destructiveSurface,
              foregroundColor: GreenPlanPopupTheme.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        // The root AuthSessionGate owns signed-out routing. Removing all
        // pushed feature pages prevents a back gesture reaching protected UI.
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }
}

// ===================== ENHANCED TASK CREATION SECTION =====================
class EnhancedTaskCreationSection extends StatelessWidget {
  const EnhancedTaskCreationSection({
    required this.onCreateTask,
    super.key,
  });

  final VoidCallback onCreateTask;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        Expanded(
          child: _buildEnhancedTaskCard(
            context: context,
            title: l10n.createTask,
            subtitle: l10n.text('aiPoweredGuidance'),
            icon: Icons.agriculture,
            gradientColors: [const Color(0xFF43A047), const Color(0xFF66BB6A)],
            onTap: onCreateTask,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildEnhancedTaskCard(
            context: context,
            title: l10n.text('detectDisease'),
            subtitle: l10n.text('scanPlantLeaves'),
            icon: Icons.document_scanner,
            gradientColors: [const Color(0xFFE91E63), const Color(0xFFF06292)],
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<Widget>(
                builder: (context) => const disease.ImageAnalyzer(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedTaskCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradientColors[0].withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background pattern
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                icon,
                size: 100,
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: Colors.white, size: 26),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeContentFabLocation extends FloatingActionButtonLocation {
  const _HomeContentFabLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    const contentMaxWidth = homeDashboardMaxWidth;
    const horizontalInset = 16.0;
    const bottomInset = 16.0;
    final availableWidth = geometry.scaffoldSize.width;
    final contentWidth =
        availableWidth < contentMaxWidth ? availableWidth : contentMaxWidth;
    final contentLeft = (availableWidth - contentWidth) / 2;
    final x = geometry.textDirection == TextDirection.ltr
        ? contentLeft +
            contentWidth -
            geometry.floatingActionButtonSize.width -
            horizontalInset
        : contentLeft + horizontalInset;
    final y = geometry.contentBottom -
        geometry.floatingActionButtonSize.height -
        bottomInset;
    return Offset(x, y);
  }
}

// ===================== FARM PATTERN PAINTER =====================
// ignore: unused_element
class _FarmPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Draw wheat/plant pattern
    for (var i = 0; i < 8; i++) {
      final x = (size.width / 8) * i + 30;
      final baseY = size.height - 30;

      // Stem
      final path = Path()
        ..moveTo(x, baseY)
        ..lineTo(x, baseY - 60)
        ..moveTo(x, baseY - 20)
        ..quadraticBezierTo(x + 15, baseY - 30, x + 20, baseY - 15)
        ..moveTo(x, baseY - 35)
        ..quadraticBezierTo(x - 15, baseY - 45, x - 20, baseY - 30)
        ..moveTo(x, baseY - 50)
        ..quadraticBezierTo(x + 12, baseY - 58, x + 15, baseY - 45);

      canvas.drawPath(path, paint);

      // Sun rays
      if (i == 6) {
        final sunCenter = Offset(x, baseY - 100);
        canvas.drawCircle(sunCenter, 20, paint);
        for (var j = 0; j < 8; j++) {
          final angle = (j * 45) * 3.14159 / 180;
          canvas.drawLine(
            Offset(
              sunCenter.dx + 25 * cos(angle),
              sunCenter.dy + 25 * sin(angle),
            ),
            Offset(
              sunCenter.dx + 35 * cos(angle),
              sunCenter.dy + 35 * sin(angle),
            ),
            paint,
          );
        }
      }
    }
  }

  double cos(double angle) => _cos(angle);
  double sin(double angle) => _sin(angle);

  double _cos(double x) {
    return 1 -
        (x * x) / 2 +
        (x * x * x * x) / 24 -
        (x * x * x * x * x * x) / 720;
  }

  double _sin(double x) {
    return x -
        (x * x * x) / 6 +
        (x * x * x * x * x) / 120 -
        (x * x * x * x * x * x * x) / 5040;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
