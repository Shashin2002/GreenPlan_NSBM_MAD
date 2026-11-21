import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/market_price.dart';
import '../../core/services/connectivity_service.dart';
import '../../l10n/app_localizations.dart';
import '../../settings/app_settings.dart';
import 'market_prices_gateway.dart';

class MarketPricesPage extends StatefulWidget {
  const MarketPricesPage({super.key, this.gateway});

  final MarketPricesGateway? gateway;

  @override
  State<MarketPricesPage> createState() => _MarketPricesPageState();
}

class _MarketPricesPageState extends State<MarketPricesPage> {
  late final MarketPricesGateway _gateway;
  List<MarketPrice> _prices = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _notice;
  String _selectedCrop = '';
  SellRecommendation? _recommendation;
  String? _recommendationError;
  bool _isLoadingRecommendation = false;
  int _recommendationRequest = 0;

  List<String> get _crops => _prices.map((p) => p.cropName).toSet().toList();

  @override
  void initState() {
    super.initState();
    _gateway = widget.gateway ?? GeminiMarketPricesGateway();
    unawaited(_loadPrices());
  }

  @override
  void dispose() {
    if (widget.gateway == null) _gateway.dispose();
    super.dispose();
  }

  void _applyPrices(List<MarketPrice> prices) {
    setState(() {
      _prices = prices;
      _isLoading = false;
      if (!prices.any((price) => price.cropName == _selectedCrop)) {
        _selectedCrop = prices.isEmpty ? '' : prices.first.cropName;
      }
      _recommendationRequest++;
      _recommendation = null;
      _recommendationError = null;
      _isLoadingRecommendation = false;
    });
  }

  Future<void> _loadPrices() async {
    if (_isRefreshing) return;
    final online = context.read<ConnectivityService>().isOnline;
    final language = context.read<AppSettings>().aiLanguageName();
    setState(() {
      _isRefreshing = true;
      _isLoading = _prices.isEmpty;
      _notice = null;
    });
    try {
      try {
        if (_prices.isEmpty) {
          final cached = _gateway.readCached();
          if (cached.isNotEmpty) _applyPrices(cached);
        }
      } on Object {
        // A damaged local cache must not prevent an online refresh.
      }
      if (online && _gateway.isConfigured) {
        final fresh = await _gateway.fetchPrices(language);
        if (!mounted) return;
        if (fresh.isEmpty) throw const FormatException('No prices returned.');
        _applyPrices(fresh);
        try {
          await _gateway.savePrices(fresh);
        } on Object {
          if (!mounted) return;
          setState(
            () => _notice = 'Prices loaded, but could not be saved offline.',
          );
        }
      } else {
        _notice = online
            ? (_prices.isEmpty
                ? 'AI price estimates are unavailable. Configure AI and retry.'
                : 'Showing saved price estimates; AI is not configured.')
            : (_prices.isEmpty
                ? 'Offline. No saved market price estimates are available.'
                : 'Offline. Showing saved market price estimates.');
      }
    } on Object {
      if (!mounted) return;
      _notice = _prices.isEmpty
          ? 'Could not load market price estimates. Tap refresh to retry.'
          : 'Could not refresh prices. Keeping the displayed estimates. Tap refresh to retry.';
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    }
  }

  void _selectCrop(String crop) {
    setState(() {
      _selectedCrop = crop;
      _recommendationRequest++;
      _recommendation = null;
      _recommendationError = null;
      _isLoadingRecommendation = false;
    });
    unawaited(_getSellRecommendation(crop));
  }

  Future<void> _getSellRecommendation(String cropName) async {
    final price = _prices.where((p) => p.cropName == cropName).firstOrNull;
    if (price == null) return;
    if (!_gateway.isConfigured ||
        !context.read<ConnectivityService>().isOnline) {
      setState(
        () => _recommendationError = AppLocalizations.of(context)
            .message('uiConnectToTheInternetAndConfigureAIToGet'),
      );
      return;
    }
    final language = context.read<AppSettings>().aiLanguageName();
    final request = ++_recommendationRequest;
    setState(() {
      _isLoadingRecommendation = true;
      _recommendation = null;
      _recommendationError = null;
    });
    try {
      final recommendation = await _gateway.recommend(price, language);
      if (!mounted || request != _recommendationRequest) return;
      setState(() => _recommendation = recommendation);
    } on Object {
      if (!mounted || request != _recommendationRequest) return;
      setState(
        () => _recommendationError = AppLocalizations.of(context)
            .message('uiCouldNotLoadARecommendationPleaseRetry'),
      );
    } finally {
      if (mounted && request == _recommendationRequest) {
        setState(() => _isLoadingRecommendation = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final connectivity = Provider.of<ConnectivityService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.text('marketPrices')),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          if (!connectivity.isOnline)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.cloud_off, color: Colors.orange),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isRefreshing ? null : _loadPrices,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPrices,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    AppLocalizations.of(context).message(
                      'uiPricesAndChartTrendsAreIllustrativeEstimatesNotA',
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_notice != null) ...[
                    Text(
                      loc.catalogText(_notice!),
                      key: const ValueKey('market-notice'),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_prices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context).message(
                            'uiNoMarketPriceEstimatesAvailableCheckYourConnectionOr',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else ...[
                    // Chart points are illustrative, not historical records.
                    _buildPriceChart(),
                    const SizedBox(height: 24),
                    _buildCropSelector(),
                    const SizedBox(height: 16),
                    _buildSellRecommendation(),
                    const SizedBox(height: 24),
                    Text(
                      loc.text('currentPrices'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._prices.map(_buildPriceCard),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildPriceChart() {
    // Generate clearly labelled illustrative data for the chart.
    final selectedPrices = _prices
        .where(
          (p) => p.cropName.toLowerCase() == _selectedCrop.toLowerCase(),
        )
        .toList();

    if (selectedPrices.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentPrice = selectedPrices.first.price;

    // Six illustrative points; these are not dated market observations.
    final chartData = List.generate(6, (i) {
      final variance = (i - 3) * (currentPrice * 0.05);
      return FlSpot(i.toDouble(), currentPrice + variance);
    });

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).message(
              'uiIllustrativeTrendForNotHistoricalData',
              {'value0': _selectedCrop},
            ),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}',
                          style: const TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final months = ['1', '2', '3', '4', '5', '6'];
                        if (value.isFinite &&
                            value == value.roundToDouble() &&
                            value >= 0 &&
                            value < months.length) {
                          return Text(
                            months[value.toInt()],
                            style: const TextStyle(fontSize: 10),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: chartData,
                    isCurved: true,
                    color: const Color(0xFF1565C0),
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF1565C0).withValues(alpha: 0.1),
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

  Widget _buildCropSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _crops.map((crop) {
          final isSelected = _selectedCrop == crop;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(crop),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  _selectCrop(crop);
                }
              },
              selectedColor: const Color(0xFF1565C0),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSellRecommendation() {
    final loc = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _recommendation != null
              ? [
                  Color(_recommendation!.colorHex).withValues(alpha: 0.1),
                  Color(_recommendation!.colorHex).withValues(alpha: 0.05),
                ]
              : const [Color(0xFFF5F5F5), Color(0xFFFAFAFA)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _recommendation != null
              ? Color(_recommendation!.colorHex)
              : Colors.grey[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.insights,
                color: _recommendation != null
                    ? Color(_recommendation!.colorHex)
                    : Colors.grey,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  loc
                      .text('sellRecommendationFor')
                      .replaceAll('{label}', loc.text('sellRecommendation'))
                      .replaceAll('{crop}', _selectedCrop),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_recommendationError != null) ...[
            Text(
              _recommendationError!,
              key: const ValueKey('recommendation-error'),
            ),
            const SizedBox(height: 8),
          ],
          if (_isLoadingRecommendation)
            const Center(child: CircularProgressIndicator())
          else if (_recommendation != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Color(_recommendation!.colorHex),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                loc.catalogText(_recommendation!.displayRecommendation),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _recommendation!.reason,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ] else
            ElevatedButton.icon(
              onPressed: _prices.isEmpty
                  ? null
                  : () => _getSellRecommendation(_selectedCrop),
              icon: const Icon(Icons.lightbulb_outline),
              label: Text(loc.text('getRecommendation')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPriceCard(MarketPrice price) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Color(price.trendColorHex).withValues(alpha: 0.1),
            child: Text(
              price.trendIcon,
              style: TextStyle(
                fontSize: 20,
                color: Color(price.trendColorHex),
              ),
            ),
          ),
          title: Text(
            price.cropName,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('${price.market} • ${price.source}'),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price.formattedPrice,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              if (price.changePercent != null)
                Text(
                  '${price.changePercent! > 0 ? '+' : ''}${price.changePercent!.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: Color(price.trendColorHex),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          onTap: () {
            _selectCrop(price.cropName);
          },
        ),
      ),
    );
  }
}
