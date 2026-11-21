import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/Home/home_dashboard_repository.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class SlideableExpectedEvents extends StatefulWidget {
  const SlideableExpectedEvents({
    super.key,
    this.userId,
    this.ownerUid,
    this.firestore,
    this.dataSource,
  });

  final String? userId;
  final String? ownerUid;
  final FirebaseFirestore? firestore;
  final HomeDashboardDataSource? dataSource;

  @override
  State<SlideableExpectedEvents> createState() =>
      _SlideableExpectedEventsState();
}

class _SlideableExpectedEventsState extends State<SlideableExpectedEvents> {
  final PageController _pageController = PageController(viewportFraction: 0.76);
  int _currentPage = 0;
  late HomeDashboardDataSource _repository;
  late Future<List<Map<String, dynamic>>> _eventsFuture;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;
  StreamSubscription<User?>? _authSubscription;
  Object? _watchError;

  // Color palette for events.
  final List<List<Color>> _gradients = [
    [const Color(0xFFF57C00), const Color(0xFFFFB74D)],
    [const Color(0xFF1565C0), const Color(0xFF42A5F5)],
    [const Color(0xFF6A1B9A), const Color(0xFFAB47BC)],
    [const Color(0xFF00695C), const Color(0xFF4DB6AC)],
    [const Color(0xFFD32F2F), const Color(0xFFEF5350)],
  ];

  String? get _userId =>
      widget.userId ??
      widget.ownerUid ??
      FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _repository = widget.dataSource ??
        HomeDashboardRepository(firestore: widget.firestore);
    _eventsFuture = _fetchEvents();
    _listenForChanges();
    _listenForAuthChanges();
  }

  @override
  void didUpdateWidget(covariant SlideableExpectedEvents oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.ownerUid != widget.ownerUid ||
        oldWidget.firestore != widget.firestore ||
        oldWidget.dataSource != widget.dataSource) {
      _subscription?.cancel();
      _subscription = null;
      _authSubscription?.cancel();
      _authSubscription = null;
      _repository = widget.dataSource ??
          HomeDashboardRepository(firestore: widget.firestore);
      _watchError = null;
      _currentPage = 0;
      _eventsFuture = _fetchEvents();
      _listenForChanges();
      _listenForAuthChanges();
    }
  }

  void _listenForAuthChanges() {
    if (widget.dataSource != null || widget.firestore != null) return;
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      if (!mounted) return;
      _subscription?.cancel();
      _subscription = null;
      setState(() {
        _currentPage = 0;
        _watchError = null;
        _eventsFuture = _fetchEvents();
      });
      _listenForChanges();
    });
  }

  void _listenForChanges() {
    // Injected data sources remain testable without a live Firestore stream.
    if (widget.dataSource != null || widget.firestore != null) return;
    final uid = _userId;
    if (uid == null || FirebaseAuth.instance.currentUser?.uid != uid) return;

    _subscription = (widget.firestore ?? FirebaseFirestore.instance)
        .collection('Farmers')
        .doc(uid)
        .snapshots()
        .listen(
      (_) {
        if (!mounted ||
            _userId != uid ||
            FirebaseAuth.instance.currentUser?.uid != uid) {
          return;
        }
        setState(() {
          _watchError = null;
          _eventsFuture = _fetchEvents();
        });
      },
      onError: (Object error) {
        debugPrint('[ExpectedEvents] Firestore watch failed: $error');
        if (mounted && _userId == uid) {
          setState(() => _watchError = error);
        }
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _authSubscription?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _fetchEvents() async {
    final uid = _userId;
    if (uid == null) return <Map<String, dynamic>>[];

    // Production must not display a previous farmer's information after logout.
    if (widget.dataSource == null &&
        widget.firestore == null &&
        FirebaseAuth.instance.currentUser?.uid != uid) {
      return <Map<String, dynamic>>[];
    }

    final events = await _repository.loadExpectedEvents(uid);
    if (!mounted ||
        _userId != uid ||
        (widget.dataSource == null &&
            widget.firestore == null &&
            FirebaseAuth.instance.currentUser?.uid != uid)) {
      return <Map<String, dynamic>>[];
    }
    return events;
  }

  void _refreshEvents() {
    if (!mounted) return;
    setState(() {
      _watchError = null;
      _eventsFuture = _fetchEvents();
    });
  }

  static Set<int> _completedIndexes(Object? value) {
    if (value is! Iterable) return <int>{};
    return value.whereType<num>().map((index) => index.toInt()).toSet();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _eventsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFF57C00)),
          );
        }

        if (snapshot.hasError || _watchError != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocalizations.of(context).message(
                    'uiExpectedEventsCouldNotBeLoadedCheckYourConnection',
                  ),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: Colors.grey[600]),
                ),
                TextButton.icon(
                  onPressed: _refreshEvents,
                  icon: const Icon(Icons.refresh),
                  label: Text(AppLocalizations.of(context).message('retry')),
                ),
              ],
            ),
          );
        }

        final events = snapshot.data ?? [];
        if (events.isEmpty) {
          return _buildEmptyState();
        }

        return Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: events.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  return _buildEventCard(events[index], index);
                },
              ),
            ),
            const SizedBox(height: 4),
            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                events.length > 5 ? 5 : events.length,
                (index) {
                  final visibleCount = events.length > 5 ? 5 : events.length;
                  final first = _currentPage > 2 ? _currentPage - 2 : 0;
                  final lastStart = events.length - visibleCount;
                  final offset = first > lastStart ? lastStart : first;
                  final eventIndex = offset + index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 5,
                    width: _currentPage == eventIndex ? 24 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == eventIndex
                          ? const Color(0xFFF57C00)
                          : const Color(0xFFBDBDBD),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.event_available,
              color: Color(0xFF9AA3A9),
              size: 30,
            ),
            const SizedBox(height: 5),
            Text(
              AppLocalizations.of(context).text('noUpcomingEvents'),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      );

  Widget _buildEventCard(Map<String, dynamic> event, int index) {
    final end = DateTime.tryParse(event['end_date']?.toString() ?? '');
    final start = DateTime.tryParse(event['start_date']?.toString() ?? '');
    final gradient = _gradients[
        end != null && DateTime.now().isAfter(end.add(const Duration(days: 1)))
            ? 4
            : event['isOngoing'] == true || event['inProgress'] == true
                ? 1
                : 0];
    final tasks = event['tasks'] as List<dynamic>? ?? [];
    final completed = _completedIndexes(event['completedTasks'])
        .where((index) => index >= 0 && index < tasks.length)
        .length;
    final days = (event['daysLeft'] as num?)?.toInt() ?? 0;
    final name = event['name']?.toString() ?? '';
    final rice = name.toLowerCase().contains('rice') ||
        name.toLowerCase().contains('paddy');
    return InkWell(
      onTap: () => _showTaskDialog(event, gradient),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: rice
                  ? Image.asset(
                      'assets/dashboard_crops.png',
                      width: 43,
                      height: 46,
                      fit: BoxFit.cover,
                    )
                  : const Icon(Icons.grass, color: Colors.white, size: 35),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          completed == tasks.length && tasks.isNotEmpty
                              ? AppLocalizations.of(context).completed
                              : start != null && DateTime.now().isBefore(start)
                                  ? AppLocalizations.of(context)
                                      .text('dashboardUpcoming')
                                  : days < 0
                                      ? AppLocalizations.of(context)
                                          .text('dashboardOverdue')
                                      : AppLocalizations.of(context).inProgress,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      // Task progress indicator
                      SizedBox(
                        width: 55,
                        height: 55,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: tasks.isNotEmpty
                                  ? completed / tasks.length
                                  : 0,
                              strokeWidth: 5,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.3),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppLocalizations.of(context)
                                      .inlineText('$completed/${tasks.length}'),
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  AppLocalizations.of(context).text('done'),
                                  style: GoogleFonts.poppins(
                                    fontSize: 8,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white70, size: 23),
          ],
        ),
      ),
    );
  }

  void _showTaskDialog(Map<String, dynamic> event, List<Color> gradient) {
    final messenger = ScaffoldMessenger.of(context);
    final taskValues = event['tasks'];
    final tasks = taskValues is List
        ? taskValues.map((task) => task.toString()).toList()
        : <String>[];
    final completedValues = event['completedTasks'];
    var completedTasks = _completedIndexes(completedValues)
      ..removeWhere((index) => index < 0 || index >= tasks.length);
    var saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final completedCount = completedTasks.length;
          final totalTasks = tasks.length;
          final progress = totalTasks > 0 ? completedCount / totalTasks : 0.0;

          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradient),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event['name']?.toString() ?? '',
                                  style: GoogleFonts.poppins(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  event['stage']?.toString() ?? '',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Progress circle
                          SizedBox(
                            width: 70,
                            height: 70,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CircularProgressIndicator(
                                  value: progress,
                                  strokeWidth: 6,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.3),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context).inlineText(
                                        '${(progress * 100).toInt()}%',
                                      ),
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Date range
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.date_range,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              AppLocalizations.of(context).inlineText(
                                "${event['start_date']} - ${event['end_date']}",
                              ),
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Tasks list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final isCompleted = completedTasks.contains(index);

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          final operationL10n = AppLocalizations.of(context);

                          if (saving) return;
                          final previous = Set<int>.from(completedTasks);
                          final sheetContext = context;
                          setModalState(() {
                            saving = true;
                            if (isCompleted) {
                              completedTasks.remove(index);
                            } else {
                              completedTasks.add(index);
                            }
                          });

                          try {
                            await _updateTaskCompletion(
                              event['userId']?.toString(),
                              event['cropIndex'] as int,
                              event['weekIndex'] as int,
                              completedTasks.toList(),
                            );
                            _refreshEvents();
                          } on Object catch (error) {
                            if (sheetContext.mounted) {
                              setModalState(() {
                                completedTasks = previous;
                              });
                            }
                            if (mounted && messenger.mounted) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    operationL10n.message(
                                      'uiCouldNotUpdateTasksCheckYourConnectionAndTry',
                                    ),
                                  ),
                                ),
                              );
                            }
                            debugPrint(
                              '[ExpectedEvents] Save failed: $error',
                            );
                          } finally {
                            if (sheetContext.mounted) {
                              setModalState(() {
                                saving = false;
                              });
                            }
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? gradient[0].withValues(alpha: 0.1)
                                : Colors.grey[50],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isCompleted
                                  ? gradient[0].withValues(alpha: 0.3)
                                  : Colors.grey[200]!,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              // Checkbox
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color:
                                      isCompleted ? gradient[0] : Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isCompleted
                                        ? gradient[0]
                                        : Colors.grey[400]!,
                                    width: 2,
                                  ),
                                  boxShadow: isCompleted
                                      ? [
                                          BoxShadow(
                                            color: gradient[0]
                                                .withValues(alpha: 0.4),
                                            blurRadius: 8,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: isCompleted
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 20,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 14),
                              // Task text
                              Expanded(
                                child: Text(
                                  tasks[index],
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: isCompleted
                                        ? Colors.grey[500]
                                        : Colors.grey[800],
                                    decoration: isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                              // Task number
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  AppLocalizations.of(context)
                                      .inlineText('#${index + 1}'),
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Bottom actions
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: saving
                              ? null
                              : () async {
                                  final operationL10n =
                                      AppLocalizations.of(context);

                                  final previous =
                                      Set<int>.from(completedTasks);
                                  final sheetContext = context;
                                  setModalState(() {
                                    saving = true;
                                    completedTasks = Set<int>.from(
                                      List.generate(tasks.length, (i) => i),
                                    );
                                  });
                                  try {
                                    await _updateTaskCompletion(
                                      event['userId']?.toString(),
                                      event['cropIndex'] as int,
                                      event['weekIndex'] as int,
                                      completedTasks.toList(),
                                    );
                                    _refreshEvents();
                                  } on Object catch (error) {
                                    if (sheetContext.mounted) {
                                      setModalState(() {
                                        completedTasks = previous;
                                      });
                                    }
                                    if (mounted && messenger.mounted) {
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            operationL10n.message(
                                              'uiCouldNotUpdateTasksCheckYourConnectionAndTry',
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                    debugPrint(
                                      '[ExpectedEvents] Save failed: $error',
                                    );
                                  } finally {
                                    if (sheetContext.mounted) {
                                      setModalState(() {
                                        saving = false;
                                      });
                                    }
                                  }
                                },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: gradient[0]),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(context).text('completeAll'),
                            style: GoogleFonts.poppins(
                              color: gradient[0],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: saving
                              ? null
                              : () {
                                  Navigator.pop(context);
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: gradient[0],
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(context).text('done'),
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _updateTaskCompletion(
    String? expectedUserId,
    int cropIndex,
    int weekIndex,
    List<int> completedTasks,
  ) async {
    final activeUid = _userId;
    final userId = expectedUserId ?? activeUid;
    if (userId == null) throw StateError('You are no longer signed in.');
    if (activeUid != userId ||
        FirebaseAuth.instance.currentUser?.uid != userId) {
      throw StateError(
        'Your account changed. Reload the dashboard to continue.',
      );
    }
    await _repository.updateTaskCompletion(
      userId: userId,
      cropIndex: cropIndex,
      weekIndex: weekIndex,
      completedTasks: completedTasks,
    );
  }
}
