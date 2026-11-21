import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/Home/cropdetailpage.dart';
import 'package:smart_gebere/Home/home_dashboard_repository.dart';
import 'package:smart_gebere/Home/widgets/dashboard_crop_overview.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/task_management/descrition.dart';

class SlideableCreatedTasks extends StatefulWidget {
  const SlideableCreatedTasks({
    super.key,
    this.onDataChanged,
    this.userId,
    this.ownerUid,
    this.firestore,
    this.dataSource,
  });

  final VoidCallback? onDataChanged;
  final String? userId;
  final String? ownerUid;
  final FirebaseFirestore? firestore;
  final HomeDashboardDataSource? dataSource;

  @override
  State<SlideableCreatedTasks> createState() => _SlideableCreatedTasksState();
}

class _SlideableCreatedTasksState extends State<SlideableCreatedTasks> {
  final PageController _pageController = PageController(viewportFraction: 0.92);
  int _currentPage = 0;
  List<Map<String, dynamic>> cropsData = [];
  bool _isLoading = true;
  String? _loadError;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;
  late HomeDashboardDataSource _repository;
  int _loadVersion = 0;

  String? get _effectiveUserId =>
      widget.userId ??
      widget.ownerUid ??
      FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _repository = widget.dataSource ??
        HomeDashboardRepository(firestore: widget.firestore);
    _startLoading();
  }

  @override
  void didUpdateWidget(covariant SlideableCreatedTasks oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId == widget.userId &&
        oldWidget.ownerUid == widget.ownerUid &&
        oldWidget.firestore == widget.firestore &&
        oldWidget.dataSource == widget.dataSource) {
      return;
    }

    // Switching the owner or the injected data source must not keep data
    // displayed from the previous account.
    _subscription?.cancel();
    _subscription = null;
    _loadVersion++;
    _repository = widget.dataSource ??
        HomeDashboardRepository(firestore: widget.firestore);
    cropsData = <Map<String, dynamic>>[];
    _currentPage = 0;
    _loadError = null;
    _isLoading = true;
    _startLoading();
  }

  void _startLoading() {
    final uid = _effectiveUserId;
    if (uid == null) {
      _isLoading = false;
      cropsData = <Map<String, dynamic>>[];
      return;
    }

    if (widget.dataSource != null) {
      unawaited(_fetchCropsData());
      return;
    }

    // Listen for changes, but load through the repository. This preserves
    // the repository's normalized crop structure and owner-scoped reads.
    _subscription = (widget.firestore ?? FirebaseFirestore.instance)
        .collection('Farmers')
        .doc(uid)
        .snapshots()
        .listen(
      (_) => unawaited(_fetchCropsData()),
      onError: (Object error) {
        debugPrint('[CreatedTasks] Error watching crops: $error');
        if (!mounted || uid != _effectiveUserId) return;
        _loadVersion++;
        setState(() {
          _loadError = AppLocalizations.of(context).dashboardLoadError;
          _isLoading = false;
        });
      },
    );
  }

  @override
  void dispose() {
    _loadVersion++;
    _subscription?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchCropsData() async {
    if (!mounted) return;
    final userId = _effectiveUserId;
    final request = ++_loadVersion;
    setState(() {
      // Keep existing cards visible during background snapshot refreshes.
      _isLoading = cropsData.isEmpty;
      _loadError = null;
    });
    try {
      final crops = userId == null
          ? <Map<String, dynamic>>[]
          : await _repository.loadCreatedCrops(userId);
      if (!_isCurrentUser(userId) || request != _loadVersion) return;
      final updated = crops.map((crop) {
        final progress = DashboardCropProgress(crop);
        final fraction = progress.fraction?.clamp(0.0, 1.0);
        return <String, dynamic>{
          ...crop,
          'progressPercentage':
              fraction == null ? null : (fraction * 100).round(),
          'currentStage': progress.stage,
          'daysRemainingInStage': progress.daysRemaining,
        };
      }).toList();
      setState(() {
        cropsData = updated;
        if (_currentPage >= updated.length) {
          _currentPage = updated.isEmpty ? 0 : updated.length - 1;
        }
        _isLoading = false;
      });
    } on Object catch (e) {
      debugPrint('[CreatedTasks] Error fetching crops: $e');
      if (!_isCurrentUser(userId) || request != _loadVersion) return;
      setState(() {
        _loadError = AppLocalizations.of(context).dashboardLoadError;
        _isLoading = false;
      });
    }
  }

  bool _isCurrentUser(String? userId) => mounted && userId == _effectiveUserId;

  Color _getProgressColor(int progress) {
    if (progress < 30) return const Color(0xFF4CAF50);
    if (progress < 70) return const Color(0xFF2196F3);
    return const Color(0xFFFF9800);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
      );
    }

    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_loadError!, textAlign: TextAlign.center),
            TextButton.icon(
              onPressed: _fetchCropsData,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context).message('retry')),
            ),
          ],
        ),
      );
    }

    if (cropsData.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: cropsData.length,
            onPageChanged: (index) {
              if (mounted) setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  var value = 1.0;
                  if (_pageController.position.haveDimensions) {
                    value = _pageController.page! - index;
                    value = (1 - (value.abs() * 0.15)).clamp(0.0, 1.0);
                  }
                  return Transform.scale(
                    scale: Curves.easeOut.transform(value),
                    child: _buildCropCard(context, cropsData[index]),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Page indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            cropsData.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 8,
              width: _currentPage == index ? 24 : 8,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? const Color(0xFF2E7D32)
                    : const Color(0xFFBDBDBD),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.grass,
              size: 40,
              color: Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.noCropsFound,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          TextButton.icon(
            onPressed: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const AgriculturePage(),
                ),
              );
              if (mounted) unawaited(_fetchCropsData());
            },
            icon: const Icon(Icons.add),
            label: Text(l10n.createTask),
          ),
        ],
      ),
    );
  }

  Widget _buildCropCard(BuildContext context, Map<String, dynamic> crop) {
    final daysRemaining = (crop['daysRemainingInStage'] as num?)?.toInt();
    final progressPercentage = (crop['progressPercentage'] as num?)?.toInt();
    final progressColor = _getProgressColor(progressPercentage ?? 0);
    final weeks = crop['weeks'] as List<dynamic>? ?? <dynamic>[];
    final currentStage =
        crop['currentStage']?.toString() ?? _getCurrentStage(weeks);

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () async {
        final changed = await Navigator.push<bool>(
          context,
          MaterialPageRoute<bool>(
            builder: (context) => CropDetailPage(event: crop),
          ),
        );
        if (!mounted) return;
        widget.onDataChanged?.call();
        if (!mounted) return;
        // Editing, completing or deleting can update crop subdocuments without
        // changing the watched parent document. Refresh after navigation too.
        unawaited(_fetchCropsData());
        if (changed ?? false) {
          // This is the BuildContext passed to _buildCropCard, not State.context.
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text(AppLocalizations.of(context).message('uiCropDeleted')),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1B5E20),
              Color(0xFF43A047),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B5E20).withValues(alpha: 0.35),
              offset: const Offset(0, 8),
              blurRadius: 16,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background pattern
            Positioned(
              right: -30,
              top: -30,
              child: Icon(
                Icons.eco,
                size: 140,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Left side - Crop info
                  Expanded(
                    flex: 3,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Crop name
                          Text(
                            crop['cropName']?.toString() ??
                                AppLocalizations.of(context).message('crop'),
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          // Current stage badge
                          if (currentStage.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                currentStage,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          const SizedBox(height: 10),
                          // Days info
                          if (daysRemaining != null)
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.1),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        size: 14,
                                        color: Color(0xFF2E7D32),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        AppLocalizations.of(context)
                                            .text('daysCount')
                                            .replaceAll(
                                              '{n}',
                                              '$daysRemaining',
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF2E7D32),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  // Right side - Progress
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: progressPercentage == null
                          ? const Icon(
                              Icons.eco_outlined,
                              color: Colors.white70,
                              size: 48,
                            )
                          : Stack(
                              alignment: Alignment.center,
                              children: [
                                // Outer glow
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: progressColor.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 20,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                                // Background circle
                                SizedBox(
                                  width: 80,
                                  height: 80,
                                  child: CircularProgressIndicator(
                                    value: 1,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.2),
                                    strokeWidth: 8,
                                  ),
                                ),
                                // Progress circle
                                SizedBox(
                                  width: 80,
                                  height: 80,
                                  child: CircularProgressIndicator(
                                    value: progressPercentage / 100,
                                    backgroundColor: Colors.transparent,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                    strokeWidth: 8,
                                    strokeCap: StrokeCap.round,
                                  ),
                                ),
                                // Percentage text
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$progressPercentage%',
                                      style: GoogleFonts.poppins(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      AppLocalizations.of(context)
                                          .text('progressLabel'),
                                      style: GoogleFonts.poppins(
                                        fontSize: 9,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
            // Tap indicator
            Positioned(
              bottom: 12,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios,
                  size: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCurrentStage(List<dynamic> weeks) {
    if (weeks.isEmpty) return '';
    final now = DateTime.now();
    for (final week in weeks) {
      final dateRange = week['dateRange'] as List<dynamic>?;
      if (dateRange != null && dateRange.length >= 2) {
        final start = DateTime.tryParse(dateRange[0].toString());
        final end = DateTime.tryParse(dateRange[1].toString());
        if (start != null && end != null) {
          if (now.isAfter(start.subtract(const Duration(days: 1))) &&
              now.isBefore(end.add(const Duration(days: 1)))) {
            return week['stage']?.toString() ?? '';
          }
        }
      }
    }
    return '';
  }
}
