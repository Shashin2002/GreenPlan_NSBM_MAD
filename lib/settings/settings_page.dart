import 'package:smart_gebere/settings/settings_card.dart';
import 'package:smart_gebere/settings/about_us_page.dart';
import 'package:smart_gebere/settings/settings_change_password_dialog.dart';
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/l10n/localized_text.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/core/services/weather_alert_service.dart';
import 'package:smart_gebere/features/personal_profile/edit_personal_profile_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({this.authGateway, super.key});

  final LoginAuthGateway? authGateway;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Settings state
  bool _notificationsEnabled = true;
  // ignore: unused_field - reserved for future dark mode implementation
  bool _darkMode = false;
  bool _offlineModeEnabled = true;
  bool _autoSync = true;
  bool _locationEnabled = true;
  bool _analyticsEnabled = true;
  String _measurementUnit = 'hectares';
  String _temperatureUnit = 'celsius';
  double _cacheSize = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
    _loadSettings();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final notifications =
        OfflineStorage.getUserPref<bool>('notifications_enabled');
    final darkMode = OfflineStorage.getUserPref<bool>('dark_mode');
    final offlineMode =
        OfflineStorage.getUserPref<bool>('offline_mode_enabled');
    final autoSync = OfflineStorage.getUserPref<bool>('auto_sync');
    final location = OfflineStorage.getUserPref<bool>('location_enabled');
    final analytics = OfflineStorage.getUserPref<bool>('analytics_enabled');
    final measureUnit = OfflineStorage.getUserPref<String>('measurement_unit');
    final tempUnit = OfflineStorage.getUserPref<String>('temperature_unit');

    if (mounted) {
      setState(() {
        _notificationsEnabled = notifications ?? true;
        _darkMode = darkMode ?? false;
        _offlineModeEnabled = offlineMode ?? true;
        _autoSync = autoSync ?? true;
        _locationEnabled = location ?? true;
        _analyticsEnabled = analytics ?? true;
        _measurementUnit = measureUnit ?? 'hectares';
        _temperatureUnit = tempUnit ?? 'celsius';
      });
    }

    _calculateCacheSize();
  }

  Future<void> _calculateCacheSize() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) {
      setState(() {
        _cacheSize = 12.5;
      });
    }
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    await OfflineStorage.setUserPref(key, value);
    HapticFeedback.lightImpact();
  }

  Future<void> _showWeatherAlertsDialog() async {
    final initial = WeatherAlertService.preferences;
    final values = Map<String, dynamic>.from(initial);
    var checking = false;
    String? status;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Weather alerts'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enable weather alerts'),
                    subtitle: const Text('Check the local 7-day forecast'),
                    value: values['enabled'] as bool,
                    onChanged: (value) =>
                        setDialogState(() => values['enabled'] = value),
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Heavy rain'),
                    subtitle: Text(
                      'Alert at ${values['rainThreshold'].round()} mm/day',
                    ),
                    value: values['heavyRain'] as bool,
                    onChanged: (value) =>
                        setDialogState(() => values['heavyRain'] = value),
                  ),
                  if (values['heavyRain'] == true)
                    Slider(
                      min: 5,
                      max: 80,
                      divisions: 15,
                      label: '${values['rainThreshold'].round()} mm',
                      value: (values['rainThreshold'] as num).toDouble(),
                      onChanged: (value) => setDialogState(
                        () => values['rainThreshold'] = value,
                      ),
                    ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Thunderstorms'),
                    value: values['storms'] as bool,
                    onChanged: (value) =>
                        setDialogState(() => values['storms'] = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Extreme heat'),
                    subtitle: Text(
                      'Alert at ${values['heatThreshold'].round()}°C',
                    ),
                    value: values['extremeHeat'] as bool,
                    onChanged: (value) =>
                        setDialogState(() => values['extremeHeat'] = value),
                  ),
                  if (values['extremeHeat'] == true)
                    Slider(
                      min: 30,
                      max: 45,
                      divisions: 15,
                      label: '${values['heatThreshold'].round()}°C',
                      value: (values['heatThreshold'] as num).toDouble(),
                      onChanged: (value) => setDialogState(
                        () => values['heatThreshold'] = value,
                      ),
                    ),
                  if (status != null) ...[
                    const SizedBox(height: 8),
                    Text(status!, style: TextStyle(color: Colors.grey[700])),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: checking
                  ? null
                  : () async {
                      if (values['enabled'] != true) {
                        setDialogState(
                          () => status = 'Enable alerts to check the forecast.',
                        );
                        return;
                      }
                      await WeatherAlertService.savePreferences(values);
                      setDialogState(() {
                        checking = true;
                        status = 'Checking local forecast…';
                      });
                      try {
                        final warnings =
                            await WeatherAlertService.checkForecast();
                        setDialogState(() {
                          status = warnings.isEmpty
                              ? 'No matching weather alerts in the 7-day forecast.'
                              : warnings.join('\n');
                        });
                      } catch (_) {
                        setDialogState(
                          () => status = 'Could not load the forecast. '
                              'Check location permission and internet access.',
                        );
                      } finally {
                        setDialogState(() => checking = false);
                      }
                    },
              child: checking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Check forecast'),
            ),
            TextButton(
              onPressed: checking
                  ? null
                  : () async {
                      await WeatherAlertService.savePreferences(values);
                      if (mounted) Navigator.pop(dialogContext);
                    },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<AppSettings>();
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: const Color(0xFF2E7D32),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.settings,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.settings,
                                  style: GoogleFonts.poppins(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  l10n.text('customizeExperience'),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ═══════════════════════════════════════════════════════
                    // Account Section
                    // ═══════════════════════════════════════════════════════
                    _buildSectionHeader(
                      '👤',
                      l10n.text('account'),
                      l10n.text('manageYourProfile'),
                    ),
                    _buildSettingsCard([
                      _buildAccountTile(user),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.person_outline,
                        title: l10n.text('editProfile'),
                        subtitle: l10n.text('updatePersonalInformation'),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const EditPersonalProfilePage(),
                          ),
                        ),
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.lock_outline,
                        title: l10n.text('changePassword'),
                        subtitle: l10n.text('updateSecurityCredentials'),
                        onTap: () => _showChangePasswordDialog(user),
                      ),
                    ]),
                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════════════════
                    // Language & Region
                    // ═══════════════════════════════════════════════════════
                    _buildSectionHeader(
                      '🌍',
                      l10n.text('languageRegion'),
                      l10n.text('localizationSettings'),
                    ),
                    _buildSettingsCard([
                      _buildLanguageSelector(settings, l10n),
                      ListTile(
                        leading: const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFF2E7D32),
                        ),
                        title: Text(l10n.text('aiLanguage')),
                        subtitle: Text(l10n.text('languageForAiResponses')),
                        trailing: DropdownButton<String>(
                          value: settings.aiLanguageCode,
                          items: [
                            DropdownMenuItem(
                              value: 'en',
                              child: Text(l10n.languageEnglish),
                            ),
                            DropdownMenuItem(
                              value: 'si',
                              child: Text(l10n.languageSinhala),
                            ),
                            DropdownMenuItem(
                              value: 'ta',
                              child: Text(l10n.languageTamil),
                            ),
                          ],
                          onChanged: (code) async {
                            if (code != null) {
                              await settings.setAiLanguage(code);
                            }
                          },
                        ),
                      ),
                      _buildDivider(),
                      _buildDropdownTile(
                        icon: Icons.straighten,
                        title: l10n.text('measurementUnit'),
                        subtitle: l10n.text('forFieldSizes'),
                        value: _measurementUnit,
                        items: [
                          DropdownMenuItem(
                            value: 'hectares',
                            child: Text(l10n.text('hectares')),
                          ),
                          DropdownMenuItem(
                            value: 'acres',
                            child: Text(l10n.text('acres')),
                          ),
                          DropdownMenuItem(
                            value: 'timad',
                            child: Text(l10n.text('timad')),
                          ),
                        ],
                        onChanged: (value) async {
                          if (value == null) return;
                          setState(() => _measurementUnit = value);
                          await _saveSetting('measurement_unit', value);
                        },
                      ),
                      _buildDivider(),
                      _buildDropdownTile(
                        icon: Icons.thermostat,
                        title: l10n.text('temperatureUnit'),
                        subtitle: l10n.text('forWeatherDisplay'),
                        value: _temperatureUnit,
                        items: [
                          DropdownMenuItem(
                            value: 'celsius',
                            child: Text(l10n.text('celsius')),
                          ),
                          DropdownMenuItem(
                            value: 'fahrenheit',
                            child: Text(l10n.text('fahrenheit')),
                          ),
                        ],
                        onChanged: (value) async {
                          if (value == null) return;
                          setState(() => _temperatureUnit = value);
                          await _saveSetting('temperature_unit', value);
                        },
                      ),
                    ]),
                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════════════════
                    // Notifications
                    // ═══════════════════════════════════════════════════════
                    _buildSectionHeader(
                      '🔔',
                      l10n.text('notifications'),
                      l10n.text('alertPreferences'),
                    ),
                    _buildSettingsCard([
                      _buildSwitchTile(
                        icon: Icons.notifications_active,
                        title: l10n.text('pushNotifications'),
                        subtitle: l10n.text('receiveTaskReminders'),
                        value: _notificationsEnabled,
                        onChanged: (value) async {
                          setState(() => _notificationsEnabled = value);
                          await _saveSetting('notifications_enabled', value);
                        },
                      ),
                      if (_notificationsEnabled) ...[
                        _buildDivider(),
                        _buildNavigationTile(
                          icon: Icons.schedule,
                          title: l10n.text('reminderTime'),
                          subtitle: l10n.text('setDailyReminderTime'),
                          trailing: Text(
                            '8:00 AM',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF2E7D32),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: () =>
                              _showComingSoon(l10n.text('reminderTime')),
                        ),
                        _buildDivider(),
                        _buildNavigationTile(
                          icon: Icons.wb_sunny,
                          title: l10n.text('weatherAlertsSetting'),
                          subtitle: l10n.text('weatherChangesNotification'),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Colors.grey,
                          ),
                          onTap: _showWeatherAlertsDialog,
                        ),
                      ],
                    ]),
                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════════════════
                    // Data & Storage
                    // ═══════════════════════════════════════════════════════
                    _buildSectionHeader(
                      '💾',
                      l10n.text('dataStorage'),
                      l10n.text('manageAppData'),
                    ),
                    _buildSettingsCard([
                      _buildSwitchTile(
                        icon: Icons.wifi_off,
                        title: l10n.offlineMode,
                        subtitle: l10n.text('downloadForOfflineUse'),
                        value: _offlineModeEnabled,
                        onChanged: (value) async {
                          setState(() => _offlineModeEnabled = value);
                          await _saveSetting('offline_mode_enabled', value);
                        },
                      ),
                      _buildDivider(),
                      _buildSwitchTile(
                        icon: Icons.sync,
                        title: l10n.text('autoSync'),
                        subtitle: l10n.text('automaticallySyncWhenOnline'),
                        value: _autoSync,
                        onChanged: (value) async {
                          setState(() => _autoSync = value);
                          await _saveSetting('auto_sync', value);
                        },
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.storage,
                        title: l10n.text('cacheSize'),
                        subtitle: l10n.text('cacheSizeUsed').replaceFirst(
                              '{size}',
                              _cacheSize.toStringAsFixed(1),
                            ),
                        trailing: TextButton(
                          onPressed: _clearCache,
                          child: Text(
                            l10n.clear,
                            style: GoogleFonts.poppins(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        onTap: _clearCache,
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.download,
                        title: l10n.text('exportDataTitle'),
                        subtitle: l10n.text('downloadFarmData'),
                        onTap: () =>
                            _showComingSoon(l10n.text('exportDataTitle')),
                      ),
                    ]),
                    const SizedBox(height: 24),
                    _buildSectionHeader(
                      '🔒',
                      'Privacy & Security',
                      'Data protection',
                    ),
                    _buildSettingsCard([
                      _buildSwitchTile(
                        icon: Icons.location_on,
                        title: l10n.text('locationServices'),
                        subtitle: l10n.text('allowLocationAccess'),
                        value: _locationEnabled,
                        onChanged: (value) async {
                          setState(() => _locationEnabled = value);
                          await _saveSetting('location_enabled', value);
                        },
                      ),
                      _buildDivider(),
                      _buildSwitchTile(
                        icon: Icons.analytics,
                        title: l10n.text('analytics'),
                        subtitle: l10n.text('helpImproveApp'),
                        value: _analyticsEnabled,
                        onChanged: (value) async {
                          setState(() => _analyticsEnabled = value);
                          await _saveSetting('analytics_enabled', value);
                        },
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.policy,
                        title: l10n.text('privacyPolicy'),
                        subtitle: l10n.text('readPrivacyPolicy'),
                        onTap: () =>
                            _showComingSoon(l10n.text('privacyPolicy')),
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.description,
                        title: l10n.text('termsOfService'),
                        subtitle: l10n.text('readTerms'),
                        onTap: () =>
                            _showComingSoon(l10n.text('termsOfService')),
                      ),
                    ]),
                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════════════════
                    // AI Settings
                    // ═══════════════════════════════════════════════════════
                    _buildSectionHeader(
                      '🤖',
                      l10n.text('aiAssistant'),
                      l10n.text('configureAiFeatures'),
                    ),
                    _buildSettingsCard([
                      _buildNavigationTile(
                        icon: Icons.psychology,
                        title: l10n.text('aiLanguage'),
                        subtitle: l10n.text('languageForAiResponses'),
                        trailing: Text(
                          settings.aiLanguageName(),
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onTap: () {},
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.history,
                        title: l10n.text('chatHistory'),
                        subtitle: l10n.text('clearAiConversationHistory'),
                        onTap: _clearAIHistory,
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.bug_report,
                        title: l10n.text('reportAiIssue'),
                        subtitle: l10n.text('helpImproveAiAccuracy'),
                        onTap: () =>
                            _showComingSoon(l10n.text('reportAiIssue')),
                      ),
                    ]),
                    const SizedBox(height: 24),

                    // ═══════════════════════════════════════════════════════
                    // About
                    // ═══════════════════════════════════════════════════════
                    _buildSectionHeader(
                      'ℹ️',
                      l10n.text('about'),
                      l10n.text('appInformation'),
                    ),
                    _buildSettingsCard([
                      _buildNavigationTile(
                        icon: Icons.groups_outlined,
                        title: 'About Us',
                        subtitle: 'Meet GreenPlan and our purpose',
                        onTap: () => Navigator.push<void>(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const AboutUsPage(),
                          ),
                        ),
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.info_outline,
                        title: l10n.text('appVersion'),
                        subtitle: l10n.text('appVersionSubtitle'),
                        onTap: () {},
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.star_outline,
                        title: l10n.text('rateApp'),
                        subtitle: l10n.text('shareFeedback'),
                        onTap: () => _showComingSoon(l10n.text('rateApp')),
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.share,
                        title: l10n.text('shareApp'),
                        subtitle: l10n.text('inviteFarmers'),
                        onTap: () => _showComingSoon(l10n.text('shareApp')),
                      ),
                      _buildDivider(),
                      _buildNavigationTile(
                        icon: Icons.help_outline,
                        title: l10n.text('helpSupport'),
                        subtitle: l10n.text('getHelpWithApp'),
                        onTap: () => _showComingSoon(l10n.text('helpSupport')),
                      ),
                    ]),
                    const SizedBox(height: 32),
                    _buildLogoutButton(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String emoji, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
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
        ],
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return SettingsCard(children: children);
  }

  Widget _buildDivider() {
    return Divider(height: 1, indent: 60, color: Colors.grey[200]);
  }

  Widget _buildAccountTile(User? user) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            user?.email?.substring(0, 1).toUpperCase() ?? 'F',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      title: Text(
        user?.displayName ?? 'Farmer',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        user?.email ?? 'Not signed in',
        style: GoogleFonts.poppins(
          color: Colors.grey[500],
          fontSize: 13,
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          AppLocalizations.of(context).text('active'),
          style: GoogleFonts.poppins(
            color: const Color(0xFF2E7D32),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(AppSettings settings, AppLocalizations l10n) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.language, color: Color(0xFF2E7D32)),
      ),
      title: Text(
        l10n.language,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        l10n.languageDescription,
        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: settings.locale.languageCode,
            items: [
              DropdownMenuItem(
                value: 'en',
                child: Text(l10n.languageEnglish),
              ),
              DropdownMenuItem(
                value: 'si',
                child: Text(l10n.languageSinhala),
              ),
              DropdownMenuItem(
                value: 'ta',
                child: Text(l10n.languageTamil),
              ),
            ],
            onChanged: (code) async {
              if (code == null) return;
              await context.read<AppSettings>().setLocale(
                    code == 'si' ? const Locale('si', 'LK') : Locale(code),
                  );
              HapticFeedback.selectionClick();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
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
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: const Color(0xFF2E7D32),
      ),
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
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
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildDropdownTile<T>({
    required IconData icon,
    required String title,
    required String subtitle,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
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
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            items: items,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: _showLogoutDialog,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout, color: Colors.red),
            const SizedBox(width: 12),
            Text(
              AppLocalizations.of(context).text('signOut'),
              style: GoogleFonts.poppins(
                color: Colors.red,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)
              .text('comingSoon')
              .replaceFirst('{feature}', feature),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _clearCache() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(AppLocalizations.of(context).text('clearCacheQuestion')),
        content:
            Text(AppLocalizations.of(context).text('clearCacheConfirmation')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await OfflineStorage.clearBox(OfflineStorage.weatherCacheBox);
              await OfflineStorage.clearBox(OfflineStorage.cropSuggestionsBox);
              if (mounted) {
                setState(() => _cacheSize = 0.0);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text(AppLocalizations.of(context).text('cacheCleared')),
                    backgroundColor: const Color(0xFF2E7D32),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(AppLocalizations.of(context).clear),
          ),
        ],
      ),
    );
  }

  void _clearAIHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title:
            Text(AppLocalizations.of(context).text('clearAiHistoryQuestion')),
        content: Text(
          AppLocalizations.of(context).text('clearAiHistoryConfirmation'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context).text('aiHistoryCleared'),
                  ),
                  backgroundColor: const Color(0xFF2E7D32),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
            ),
            child: Text(AppLocalizations.of(context).clear),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(User? user) {
    showDialog<void>(
      context: context,
      builder: (_) => SettingsChangePasswordDialog(
        user: user,
        authGateway: widget.authGateway ?? FirebaseLoginAuthGateway(),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        var signingOut = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final l10n = AppLocalizations.of(context);
            Future<void> confirm() async {
              if (signingOut) return;
              setDialogState(() => signingOut = true);
              try {
                await FirebaseAuth.instance.signOut();
                if (!mounted || !context.mounted) return;
                Navigator.of(context).pop();
                Navigator.of(this.context).popUntil((route) => route.isFirst);
              } on Object {
                if (!mounted || !context.mounted) return;
                setDialogState(() => signingOut = false);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                        '${l10n.text('signOut')} ${l10n.text('tryAgain')}'),
                    backgroundColor: const Color(0xFFB91C1C),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }

            return Dialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.logout_rounded,
                            color: Color(0xFFB91C1C)),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        l10n.confirmLogoutTitle,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF14532D),
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.confirmLogoutBody,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF526359),
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 24),
                      LayoutBuilder(
                        builder: (context, constraints) => Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            OutlinedButton(
                              onPressed: signingOut
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF14532D),
                                side:
                                    const BorderSide(color: Color(0xFF86A897)),
                                minimumSize: const Size(112, 48),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(l10n.cancel),
                            ),
                            FilledButton(
                              onPressed: signingOut ? null : confirm,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFB91C1C),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(112, 48),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: signingOut
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white),
                                    )
                                  : Text(l10n.text('signOut')),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
