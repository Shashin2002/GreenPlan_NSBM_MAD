import 'package:flutter/material.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/core/services/private_cache_session.dart';
import 'package:smart_gebere/core/services/weather_service.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class CropRecommendationPage extends StatefulWidget {
  const CropRecommendationPage({super.key});

  @override
  State<CropRecommendationPage> createState() => _CropRecommendationPageState();
}

class _CropRecommendationPageState extends State<CropRecommendationPage> {
  static const _green = Color(0xFF2E7D32);
  static const _pale = Color(0xFFF0F7E9);
  Map<String, dynamic>? _weather;
  List<Map<String, dynamic>> _forecast = [];
  bool _loading = true;
  final _cacheSession = PrivateCacheSession.firebase;

  @override
  void initState() {
    super.initState();
    _cacheSession.addListener(_cacheOwnerChanged);
    _loadWeather();
  }

  void _cacheOwnerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _cacheSession.removeListener(_cacheOwnerChanged);
    super.dispose();
  }

  Future<void> _loadWeather() async {
    try {
      final values = await Future.wait([
        WeatherService.instance.getCurrentWeather(forceRefresh: true),
        WeatherService.instance.getWeatherForecast(forceRefresh: true),
      ]);
      final forecastData = values[1]['daily'];
      if (mounted) {
        setState(() {
          _weather = values[0];
          _forecast = forecastData is List
              ? forecastData
                  .whereType<Map<String, dynamic>>()
                  .map(Map<String, dynamic>.from)
                  .toList()
              : [];
          _loading = false;
        });
      }
    } on Object catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  double get _temperature =>
      (_weather?['current']?['temperature_2m'] as num?)?.toDouble() ?? 24;
  int get _humidity =>
      (_weather?['current']?['humidity'] as num?)?.round() ?? 65;
  double get _wind =>
      (_weather?['current']?['wind_speed'] as num?)?.toDouble() ?? 0;
  int get _weatherCode =>
      (_weather?['current']?['weather_code'] as num?)?.round() ?? 2;
  Map<String, dynamic>? get _profile => OfflineStorage.getFarmProfile();

  List<_Recommendation> get _recommendations {
    final crops = <_Recommendation>[
      const _Recommendation('Tomato', '\u{1F345}', 28, 30, 'ideal 28-30 C'),
      const _Recommendation('Cucumber', '\u{1F952}', 26, 29, 'ideal 26-29 C'),
      const _Recommendation(
        'Bell Pepper',
        '\u{1FAD1}',
        24,
        28,
        'ideal 24-28 C',
      ),
      const _Recommendation('Lettuce', '\u{1F96C}', 15, 22, 'ideal 15-22 C'),
    ]..sort(
        (a, b) => b
            .scoreFor(_temperature, _humidity)
            .compareTo(a.scoreFor(_temperature, _humidity)),
      );
    return crops.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final recommended = _recommendations;
    return Scaffold(
      backgroundColor: _pale,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width >= 1000
                  ? 1600
                  : double.infinity,
            ),
            child: RefreshIndicator(
              onRefresh: _loadWeather,
              color: _green,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  _header(),
                  const SizedBox(height: 22),
                  _weatherCard(),
                  const SizedBox(height: 27),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)
                                  .message('uiBestCropsForYourGreenhouse'),
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF205F2C),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppLocalizations.of(context)
                                  .message('uiBasedOnWeatherSizeSeason'),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF9CA5B3),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _showWhy,
                        child: Text(
                          AppLocalizations.of(context).message('uiWhy'),
                          style: const TextStyle(
                            color: _green,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _recommendationGrid(recommended),
                  _companionNotice(),
                  const SizedBox(height: 14),
                  _locationCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() => Row(
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            child: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back, color: _green, size: 26),
              padding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).message('uiCropRecommendation'),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF205F2C),
                  ),
                ),
                Text(
                  AppLocalizations.of(context)
                      .message('uiSeasonClimateCompatibility'),
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF70AC7D),
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            child: IconButton(
              tooltip:
                  AppLocalizations.of(context).message('uiWeatherAlertDetails'),
              onPressed: _showAlertInfo,
              icon: const Icon(
                Icons.notifications_none,
                color: _green,
                size: 26,
              ),
            ),
          ),
        ],
      );

  Widget _weatherCard() {
    final days = _forecast.take(4).toList();
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2A843A), Color(0xFF17A04B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(36),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).message('uiCURRENTWEATHER'),
            style: const TextStyle(
              color: Color(0xFFD5EBD8),
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                _loading ? '—' : '${_temperature.round()}°',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _condition(_weatherCode),
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              Text(
                _weatherIcon(_weatherCode),
                style: const TextStyle(fontSize: 52),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context).message(
              'uiHumidityWindKmH',
              {'value0': _humidity, 'value1': _wind.round()},
            ),
            style: const TextStyle(color: Color(0xFFE1F0E3), fontSize: 14),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: _forecastTile(i < days.length ? days[i] : null, i),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _forecastTile(Map<String, dynamic>? day, int index) {
    final date = DateTime.tryParse(day?['date']?.toString() ?? '');
    final names = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    final label = date == null ? '—' : names[date.weekday - 1];
    final code = (day?['weather_code'] as num?)?.round() ?? 2;
    final temp = (day?['temp_max'] as num?)?.round();
    return Column(
      children: [
        Text(
          AppLocalizations.of(context).catalogText(label),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 13),
        Text(_weatherIcon(code), style: const TextStyle(fontSize: 23)),
        const SizedBox(height: 7),
        Text(
          temp == null ? '—°' : '$temp°',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _recommendationCard(_Recommendation crop) {
    final score = crop.scoreFor(_temperature, _humidity);
    final fit = score >= 90
        ? AppLocalizations.of(context).message('deepExcellentfitefc275')
        : score >= 80
            ? AppLocalizations.of(context).message('deepStrongfit616489')
            : AppLocalizations.of(context).message('deepGoodfite5d42b');
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () => _showCropDetail(crop, score),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 84,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(crop.emoji, style: const TextStyle(fontSize: 43)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).catalogText(crop.name),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF205F2C),
                            ),
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context).inlineText('$score%'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '$fit • ${AppLocalizations.of(context).catalogText(crop.rangeLabel)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9CA5B3),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: score / 100,
                        minHeight: 9,
                        backgroundColor: const Color(0xFFEAF8EE),
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _recommendationGrid(List<_Recommendation> crops) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1100
              ? 3
              : constraints.maxWidth >= 700
                  ? 2
                  : 1;
          final cardWidth =
              (constraints.maxWidth - (columns - 1) * 16) / columns;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final crop in crops)
                SizedBox(width: cardWidth, child: _recommendationCard(crop)),
            ],
          );
        },
      );

  Widget _companionNotice() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0xFFFFE7A0)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 32,
              color: Color(0xFF8D8D8D),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)
                        .message('uiCompanionPlantingWarning'),
                    style: const TextStyle(
                      color: Color(0xFF994500),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    AppLocalizations.of(context)
                        .message('uiAvoidPairingTomatoAndFennelInTheSameBed'),
                    style: const TextStyle(
                      color: Color(0xFFB65F10),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _locationCard() {
    final profile = _profile;
    final region = profile?['region']?.toString();
    final farmSize = (profile?['farmSizeHectares'] as num?)?.toDouble();
    final climate = _temperature >= 25
        ? AppLocalizations.of(context).message('deepWarm63e498')
        : _temperature >= 16
            ? AppLocalizations.of(context).message('deepMild17538a')
            : AppLocalizations.of(context).message('deepCool13cf34');
    final moisture = _humidity >= 65
        ? AppLocalizations.of(context).message('deepHumidf98975')
        : AppLocalizations.of(context).message('deepDryef926a');
    final detail = [
      if (region != null && region.isNotEmpty && region != 'Unknown') region,
      '$climate • $moisture',
      if (farmSize != null && farmSize > 0)
        AppLocalizations.of(context).message(
          'deepValuehafarm0f951c',
          {'value0': farmSize.toStringAsFixed(1)},
        ),
    ].join(' • ');
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).message('uiYOURLOCATIONPROFILE'),
                  style: const TextStyle(
                    color: Color(0xFF9CA5B3),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  profile == null
                      ? AppLocalizations.of(context)
                          .message('uiSetUpYourFarmProfileForBetterMatches')
                      : detail,
                  style: const TextStyle(
                    color: Color(0xFF205F2C),
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.thermostat, color: Colors.deepOrange, size: 28),
          const Icon(Icons.thermostat, color: Colors.lightBlue, size: 28),
        ],
      ),
    );
  }

  String _weatherIcon(int code) {
    if (code == 0) return '\u{2600}\u{FE0F}';
    if (code <= 2) return '\u{1F324}\u{FE0F}';
    if (code == 3) return '\u{2601}\u{FE0F}';
    if (code <= 48) return '\u{1F32B}\u{FE0F}';
    if (code <= 67) return '\u{1F327}\u{FE0F}';
    if (code <= 77) return '\u{2744}\u{FE0F}';
    if (code >= 95) return '\u{26C8}\u{FE0F}';
    return '\u{1F326}\u{FE0F}';
  }

  String _condition(int code) {
    if (code == 0) {
      return AppLocalizations.of(context).catalogText('Sunny');
    }
    if (code <= 2) {
      return AppLocalizations.of(context).message('deepPartlycloudyebf9b7');
    }
    if (code == 3) {
      return AppLocalizations.of(context).message('deepOvercast139327');
    }
    if (code <= 48) {
      return AppLocalizations.of(context).message('deepFoggy88957d');
    }
    if (code <= 67) {
      return AppLocalizations.of(context).message('rain');
    }
    if (code >= 95) {
      return AppLocalizations.of(context).message('deepThunderstormsb57d40');
    }
    return AppLocalizations.of(context).message('deepVariable19de69');
  }

  void _showWhy() => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            AppLocalizations.of(context).message('uiHowCropMatchesWork'),
          ),
          content: Text(
            AppLocalizations.of(context).message(
              'uiScoresCompareTheCurrentLocalTemperatureAndHumidityWith',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context).message('close')),
            ),
          ],
        ),
      );

  void _showAlertInfo() => showModalBottomSheet<void>(
        context: context,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              AppLocalizations.of(context)
                  .message('uiWeatherAlertsWillAppearHereWhenTheLocalForecast'),
            ),
          ),
        ),
      );

  void _showCropDetail(_Recommendation crop, int score) =>
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) => Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(crop.emoji, style: const TextStyle(fontSize: 40)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).catalogText(crop.name),
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: _green,
                        ),
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context).inlineText('$score%'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  AppLocalizations.of(context).message(
                      'uiPreferredTemperatureCurrentLocalTemperatureC', {
                    'value0': AppLocalizations.of(context)
                        .catalogText(crop.rangeLabel),
                    'value1': _temperature.round(),
                  }),
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Color(0xFF5C665E),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    style: FilledButton.styleFrom(backgroundColor: _green),
                    child: Text(AppLocalizations.of(context).message('done')),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Recommendation {
  const _Recommendation(
    this.name,
    this.emoji,
    this.minimum,
    this.maximum,
    this.rangeLabel,
  );
  final String name;
  final String emoji;
  final double minimum;
  final double maximum;
  final String rangeLabel;

  int scoreFor(double temperature, int humidity) {
    final difference = temperature < minimum
        ? minimum - temperature
        : temperature > maximum
            ? temperature - maximum
            : 0;
    final humidityPenalty = humidity < 35 || humidity > 90 ? 5 : 0;
    return (100 - difference * 4 - humidityPenalty).round().clamp(35, 98);
  }
}
