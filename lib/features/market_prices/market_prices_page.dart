import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/market_price.dart';
import '../../core/services/ai_reliability.dart';
import '../../core/services/connectivity_service.dart';
import '../../l10n/app_localizations.dart';
import '../../settings/app_settings.dart';
import 'market_prices_gateway.dart';

class MarketPricesPage extends StatefulWidget {
  const MarketPricesPage({
    super.key,
    this.gateway,
  });

  final MarketPricesGateway? gateway;

  @override
  State<MarketPricesPage> createState() => _MarketPricesPageState();
}

class _MarketPricesPageState extends State<MarketPricesPage> {
  List<MarketPrice> _prices = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCrop = 'Teff';
  SellRecommendation? _recommendation;
  String? _recommendationError;
  bool _isLoadingRecommendation = false;
  late final MarketPricesGateway _gateway;

  final List<String> _crops = [
    'Teff',
    'Wheat',
    'Maize',
    'Sorghum',
    'Barley',
    'Coffee',
    'Sesame',
    'Chickpea',
    'Lentil',
    'Faba Bean',
  ];

  @override
  void initState() {
    super.initState();
    _gateway = widget.gateway ?? GeminiMarketPricesGateway();
    _loadPrices();
  }

  Future<void> _loadPrices() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final cached = _gateway.readCached();
    if (cached.isNotEmpty && mounted) {
      setState(() {
        _prices = cached;
        _isLoading = false;
      });
    }

    final connectivity =
        Provider.of<ConnectivityService>(context, listen: false);
    if (connectivity.isOnline && _gateway.isConfigured) {
      try {
        final settings = Provider.of<AppSettings>(context, listen: false);
        final prices = await _gateway.fetchPrices(settings.aiLanguageName());
        await _gateway.savePrices(prices);
        if (mounted) setState(() => _prices = prices);
      } on Object catch (error) {
        debugPrint('[MarketPrices] Price refresh error: $error');
        if (mounted && _prices.isNotEmpty) {
          setState(
            () => _error =
                'Keeping the displayed estimates. Refresh to try again.',
          );
        }
      }
    } else {
      if (_prices.isEmpty) _useFallbackPrices();
      if (!_gateway.isConfigured && mounted) {
        setState(
          () => _error = 'AI is not configured. Showing sample estimates.',
        );
      }
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _useFallbackPrices() {
    final fallback = AIReliability.fallbackMarketPrices();
    if (!mounted) return;
    setState(() {
      _prices = fallback.map(MarketPrice.fromJson).toList();
    });
  }

  Future<void> _getSellRecommendation(String cropName) async {
    setState(() {
      _isLoadingRecommendation = true;
      _recommendation = null;
      _recommendationError = null;
    });

    if (!_gateway.isConfigured) {
      if (mounted) {
        setState(() {
          _recommendationError = 'AI is not configured.';
          _isLoadingRecommendation = false;
        });
      }
      return;
    }

    final settings = Provider.of<AppSettings>(context, listen: false);
    final language = settings.aiLanguageName();

    final cropPrice = _prices.firstWhere(
      (p) => p.cropName.toLowerCase() == cropName.toLowerCase(),
      orElse: () => _prices.first,
    );

    try {
      final recommendation = await _gateway.recommend(cropPrice, language);
      if (mounted && _selectedCrop == cropName) {
        setState(() => _recommendation = recommendation);
      }
    } on Object catch (error) {
      debugPrint('[MarketPrices] Recommendation error: $error');
      if (mounted && _selectedCrop == cropName) {
        setState(() => _recommendationError = error.toString());
      }
    }

    if (mounted) {
      setState(() => _isLoadingRecommendation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final connectivity = Provider.of<ConnectivityService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.marketPrices),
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
            onPressed: _loadPrices,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPrices,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) ...[
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.orange),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Text(
                    'Prices and chart trends are illustrative estimates, not a live market feed. Verify prices locally before selling.',
                  ),
                  const SizedBox(height: 16),
                  // Price Chart
                  _buildPriceChart(),
                  const SizedBox(height: 24),

                  // Crop Selector
                  _buildCropSelector(),
                  const SizedBox(height: 16),

                  // Sell Recommendation
                  _buildSellRecommendation(),
                  const SizedBox(height: 24),

                  // Price List
                  Text(
                    loc.currentPrices,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._prices.map(_buildPriceCard),
                ],
              ),
            ),
    );
  }

  Widget _buildPriceChart() {
    final loc = AppLocalizations.of(context);

    // Generate mock historical data for chart
    final selectedPrices = _prices
        .where(
          (p) => p.cropName.toLowerCase() == _selectedCrop.toLowerCase(),
        )
        .toList();

    if (selectedPrices.isEmpty) {
      return const SizedBox.shrink();
    }

    final currentPrice = selectedPrices.first.price;

    // Generate 6 months of mock data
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
            '$_selectedCrop ${loc.priceHistory}',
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
                        final months = [
                          'Jun',
                          'Jul',
                          'Aug',
                          'Sep',
                          'Oct',
                          'Nov',
                        ];
                        if (value.toInt() < months.length) {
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
                  setState(() => _selectedCrop = crop);
                  _getSellRecommendation(crop);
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
                  '${loc.sellRecommendation}: $_selectedCrop',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                _recommendation!.displayRecommendation,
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
          ] else if (_recommendationError != null)
            Container(
              key: const ValueKey('recommendation-error'),
              padding: const EdgeInsets.all(12),
              color: Colors.red.withValues(alpha: 0.08),
              child: Text(_recommendationError!),
            )
          else
            ElevatedButton.icon(
              onPressed: () => _getSellRecommendation(_selectedCrop),
              icon: const Icon(Icons.lightbulb_outline),
              label: Text(loc.getRecommendation),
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
          setState(() => _selectedCrop = price.cropName);
          _getSellRecommendation(price.cropName);
        },
      ),
    );
  }

  @override
  void dispose() {
    _gateway.dispose();
    super.dispose();
  }
}
