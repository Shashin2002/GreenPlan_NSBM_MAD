import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/Home/home_dashboard_repository.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class SlideableExpectedEvents extends StatefulWidget {
  const SlideableExpectedEvents({
    super.key,
    this.userId,
    this.dataSource,
  });

  final String? userId;
  final HomeDashboardDataSource? dataSource;

  @override
  State<SlideableExpectedEvents> createState() =>
      _SlideableExpectedEventsState();
}

class _SlideableExpectedEventsState extends State<SlideableExpectedEvents> {
  final PageController _pageController = PageController(viewportFraction: 0.92);
  int _currentPage = 0;
  late final HomeDashboardDataSource _repository =
      widget.dataSource ?? HomeDashboardRepository();
  late Future<List<Map<String, dynamic>>> _eventsFuture;

  // Color palette for events
  final List<List<Color>> _gradients = [
    [const Color(0xFFF57C00), const Color(0xFFFFB74D)],
    [const Color(0xFF1565C0), const Color(0xFF42A5F5)],
    [const Color(0xFF6A1B9A), const Color(0xFFAB47BC)],
    [const Color(0xFF00695C), const Color(0xFF4DB6AC)],
    [const Color(0xFFD32F2F), const Color(0xFFEF5350)],
  ];

  @override
  void initState() {
    super.initState();
    _eventsFuture = _fetchEvents();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _fetchEvents() async {
    final userId = widget.userId ?? FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return [];
    return _repository.loadExpectedEvents(userId);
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

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppLocalizations.of(context).inlineText('Expected events could not be loaded. Check your connection and try again.'),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: Colors.grey[600]),
                ),
                TextButton.icon(
                  onPressed: () => setState(() {
                    _eventsFuture = _fetchEvents();
                  }),
                  icon: const Icon(Icons.refresh),
                  label: Text(AppLocalizations.of(context).inlineText('Retry')),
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
            const SizedBox(height: 12),
            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                events.length > 5 ? 5 : events.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? const Color(0xFFF57C00)
                        : const Color(0xFFBDBDBD),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF57C00).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_available,
              size: 40,
              color: Color(0xFFF57C00),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).text('noUpcomingEvents'),
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event, int index) {
    final gradient = _gradients[index % _gradients.length];
    final daysLeft = event['daysLeft'] as int? ?? 0;
    final isOngoing = event['isOngoing'] as bool? ?? false;
    final tasks = event['tasks'] as List<dynamic>? ?? [];
    final completedTasks = event['completedTasks'] as Set<int>? ?? <int>{};
    final completedCount = completedTasks.length;
    final totalTasks = tasks.length;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => _showTaskDialog(event, gradient),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withValues(alpha: 0.4),
              offset: const Offset(0, 8),
              blurRadius: 16,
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
                Icons.event,
                size: 120,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event['name']?.toString() ?? '',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            // Status badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isOngoing
                                    ? Colors.greenAccent.withValues(alpha: 0.3)
                                    : Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isOngoing
                                    ? AppLocalizations.of(context).inProgress
                                    : daysLeft > 0
                                        ? '📅 ${AppLocalizations.of(context).text('daysUntil').replaceAll('{n}', '$daysLeft')}'
                                        : '? ${AppLocalizations.of(context).completed}',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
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
                              value: totalTasks > 0
                                  ? completedCount / totalTasks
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
                                Text(AppLocalizations.of(context).inlineText('$completedCount/$totalTasks'),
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
                  const Spacer(),
                  // Stage info
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.touch_app,
                          size: 18,
                          color: gradient[0],
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context)
                                .text('tapToManageTasks'),
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: gradient[0],
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 12,
                          color: Colors.grey[400],
                        ),
                      ],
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

  void _showTaskDialog(Map<String, dynamic> event, List<Color> gradient) {
    final messenger = ScaffoldMessenger.of(context);
    final taskValues = event['tasks'];
    final tasks = taskValues is List
        ? taskValues.map((task) => task.toString()).toList()
        : <String>[];
    final completedValues = event['completedTasks'];
    var completedTasks = completedValues is Iterable
        ? completedValues.whereType<num>().map((value) => value.toInt()).toSet()
        : <int>{};

    showModalBottomSheet(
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
                                    Text(AppLocalizations.of(context).inlineText('${(progress * 100).toInt()}%'),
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
                      const SizedBox(height: 12),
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
                            Text(AppLocalizations.of(context).inlineText("${event['start_date']} - ${event['end_date']}"),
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
                          final previous = Set<int>.from(completedTasks);
                          setModalState(() {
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
                            if (mounted) {
                              setState(() => _eventsFuture = _fetchEvents());
                            }
                          } on Object catch (error) {
                            setModalState(() => completedTasks = previous);
                            if (mounted) {
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text(AppLocalizations.of(context).inlineText('Could not update tasks. Check your connection and try again.'),
                                  ),
                                ),
                              );
                            }
                            debugPrint(
                              '[ExpectedEvents] Save failed: $error',
                            );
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
                                child: Text(AppLocalizations.of(context).inlineText('#${index + 1}'),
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
                          onPressed: () async {
                            final previous = Set<int>.from(completedTasks);
                            setModalState(() {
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
                              if (mounted) {
                                setState(() => _eventsFuture = _fetchEvents());
                              }
                            } on Object catch (error) {
                              setModalState(() => completedTasks = previous);
                              if (mounted) {
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text(AppLocalizations.of(context).inlineText('Could not update tasks. Check your connection and try again.'),
                                    ),
                                  ),
                                );
                              }
                              debugPrint(
                                '[ExpectedEvents] Save failed: $error',
                              );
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
                          onPressed: () => Navigator.pop(context),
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
    final userId = expectedUserId;
    if (userId == null) throw StateError('You are no longer signed in.');
    if (FirebaseAuth.instance.currentUser?.uid != userId) {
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
