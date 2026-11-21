// Legacy filename retained for existing imports.
// ignore_for_file: file_names

import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_gebere/core/models/detection_history.dart';
import 'package:smart_gebere/core/services/disease_analysis_service.dart';
import 'package:smart_gebere/core/services/private_cache_session.dart';
import 'package:smart_gebere/features/ai_doctor/disease_history_repository.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/ai_language.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

class ImageAnalyzer extends StatefulWidget {
  const ImageAnalyzer({
    super.key,
    this.onDetectionSaved,
    this.analysisService,
    this.cacheSession,
    this.historyRepository,
  });

  final ValueChanged<DetectionEntry>? onDetectionSaved;
  final DiseaseAnalysisService? analysisService;
  final PrivateCacheSession? cacheSession;
  final DiseaseHistoryRepository? historyRepository;

  @override
  State<ImageAnalyzer> createState() => ImageAnalyzerState();
}

class ImageAnalyzerState extends State<ImageAnalyzer>
    with SingleTickerProviderStateMixin {
  Uint8List? _imageBytes;
  String generatedText = '';
  DiseaseAnalysisService? _analysisService;
  bool _isLoading = false;
  List<DetectionEntry> _history = [];
  bool _historyLoading = false;
  int _selectedTab = 0;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  late final PrivateCacheSession _cacheSession;
  late final DiseaseHistoryRepository _historyRepository;
  int _sessionEpoch = 0;
  BuildContext? _visibleSheetContext;

  bool _isCurrent(PrivateCacheLease? lease, int epoch) =>
      mounted &&
      epoch == _sessionEpoch &&
      (lease?.isCurrent ?? _cacheSession.capture() == null);

  void _onCacheSessionChanged() {
    _sessionEpoch++;
    final sheetContext = _visibleSheetContext;
    _visibleSheetContext = null;
    if (sheetContext != null && sheetContext.mounted) {
      final route = ModalRoute.of(sheetContext);
      if (route != null && route.isCurrent) {
        Navigator.of(sheetContext).pop();
      }
    }
    if (!mounted) return;
    setState(() {
      _imageBytes = null;
      generatedText = '';
      _isLoading = false;
      _history = [];
      _historyLoading = false;
      _selectedTab = 0;
    });
    unawaited(_loadHistory());
  }

  void _debugLog(String message) {
    if (!kDebugMode) return;
    debugPrint('[DiseaseDetection] $message');
  }

  void _debugPrintAiResponse(String feature, String? text) {
    if (!kDebugMode) return;
    final safeText = (text ?? '').trim();
    final preview =
        safeText.length > 1200 ? '${safeText.substring(0, 1200)}…' : safeText;
    debugPrint('[$feature] AI response (${safeText.length} chars):\n$preview');
  }

  @override
  void initState() {
    super.initState();
    _cacheSession = widget.cacheSession ?? PrivateCacheSession.firebase;
    _historyRepository = widget.historyRepository ?? DiseaseHistoryRepository();
    _cacheSession.addListener(_onCacheSessionChanged);
    _initializeModel();
    unawaited(_loadHistory());
    _animController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeIn),
    );
    _scaleAnim = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.elasticOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _cacheSession.removeListener(_onCacheSessionChanged);
    _sessionEpoch++;
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final lease = _cacheSession.capture();
    final epoch = _sessionEpoch;
    if (lease == null) return;
    setState(() => _historyLoading = true);
    try {
      final entries = await _historyRepository.load(lease);
      if (!mounted || !_isCurrent(lease, epoch)) return;
      setState(() => _history = entries);
    } on PrivateCacheSessionChanged {
      // Ignore results from an account that has since changed.
    } on Object catch (e) {
      if (_isCurrent(lease, epoch)) _debugLog('Error loading history: $e');
    } finally {
      if (_isCurrent(lease, epoch)) {
        setState(() => _historyLoading = false);
      }
    }
  }

  Future<bool> _addToHistory(
    String result,
    Uint8List? imageBytes,
    PrivateCacheLease? lease,
    int epoch,
  ) async {
    if (!_isCurrent(lease, epoch)) return false;
    // Unauthenticated visitors can analyse an image but cannot persist
    // a scan to a shared, ownerless history key.
    if (lease == null) return true;

    final entry = DetectionEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      result: result,
      diseaseName: DetectionEntry.extractDiseaseName(result),
      confidence: DetectionEntry.estimateConfidence(result),
      imageBytes: imageBytes,
      isHealthy: DetectionEntry.checkIfHealthy(result),
    );
    final updated = [entry, ..._history].take(20).toList();
    try {
      await _historyRepository.save(lease, updated);
    } on PrivateCacheSessionChanged {
      return false;
    } on Object catch (e) {
      if (!_isCurrent(lease, epoch)) return false;
      _debugLog('Could not save disease history: $e');
      // A failed local save should not conceal a completed diagnosis.
      return true;
    }
    if (!_isCurrent(lease, epoch)) return false;
    setState(() => _history = updated);
    widget.onDetectionSaved?.call(entry);
    return true;
  }

  Future<void> _clearHistory() async {
    final lease = _cacheSession.capture();
    final epoch = _sessionEpoch;
    if (lease == null) return;
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearHistory),
        content: Text(
          AppLocalizations.of(context).inlineText('${l10n.clearHistory}?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.clear, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true || !_isCurrent(lease, epoch)) return;
    try {
      await _historyRepository.clear(lease);
      if (!mounted || !_isCurrent(lease, epoch)) return;
      setState(() => _history = []);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.historyCleared)),
      );
    } on PrivateCacheSessionChanged {
      // Never apply a previous owner's clear result to the new account.
    } on Object catch (e) {
      if (_isCurrent(lease, epoch)) _debugLog('Error clearing history: $e');
    }
  }

  void _deleteHistoryEntry(String id) {
    final lease = _cacheSession.capture();
    final epoch = _sessionEpoch;
    if (lease == null || !_isCurrent(lease, epoch)) return;
    final updated = _history.where((entry) => entry.id != id).toList();
    setState(() => _history = updated);
    unawaited(_persistDeletedHistory(lease, updated, epoch));
  }

  Future<void> _persistDeletedHistory(
    PrivateCacheLease lease,
    List<DetectionEntry> entries,
    int epoch,
  ) async {
    try {
      await _historyRepository.save(lease, entries);
    } on PrivateCacheSessionChanged {
      // The old account's pending write must not update the new one.
    } on Object catch (e) {
      if (mounted && _isCurrent(lease, epoch)) {
        _debugLog('Error deleting history entry: $e');
        unawaited(_loadHistory());
      }
    }
  }

  void _initializeModel() {
    if (widget.analysisService != null) {
      _analysisService = widget.analysisService;
      return;
    }
    final apiKey = dotenv.env['API_KEY']?.trim() ?? '';
    if (apiKey.isEmpty) {
      generatedText =
          'AI configuration is missing. Please configure the API key.';
      return;
    }
    _analysisService = DiseaseAnalysisService(
      apiKey: apiKey,
      preferredModel: dotenv.env['GEMINI_MODEL'] ?? 'gemini-2.5-flash',
      isWeb: kIsWeb,
      webModel: dotenv.env['GEMINI_WEB_MODEL'] ?? 'gemini-3.5-flash-lite',
      fallbackModel: dotenv.env['GEMINI_WEB_FALLBACK_MODEL'],
    );
  }

  void _showImageSourceDialog() {
    if (_isLoading) return;
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        _visibleSheetContext = ctx;
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.chooseSource,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSourceOption(
                    icon: Icons.photo_library_rounded,
                    label: l10n.gallery,
                    color: Colors.purple,
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickFiles();
                    },
                  ),
                  _buildSourceOption(
                    icon: Icons.camera_alt_rounded,
                    label: l10n.takePhoto,
                    color: Colors.blue,
                    onTap: () {
                      Navigator.pop(ctx);
                      _captureImage();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSourceOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFiles() async {
    if (_isLoading) return;
    final lease = _cacheSession.capture();
    final epoch = _sessionEpoch;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
        withData: true,
      );
      if (result == null || !_isCurrent(lease, epoch)) return;
      final file = result.files.first;
      final bytes = file.bytes ?? await file.xFile.readAsBytes();
      DiseaseAnalysisService.imageMimeType(bytes);
      if (!mounted || !_isCurrent(lease, epoch)) return;
      setState(() {
        _imageBytes = bytes;
        generatedText = '';
      });
    } on Object catch (e) {
      _debugLog('Error selecting file: $e');
      if (mounted && _isCurrent(lease, epoch)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .message('uiUnableToOpenThisImagePleaseChooseAJPG'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _captureImage() async {
    if (_isLoading) return;
    final lease = _cacheSession.capture();
    final epoch = _sessionEpoch;
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.camera);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      DiseaseAnalysisService.imageMimeType(bytes);
      if (!mounted || !_isCurrent(lease, epoch)) return;
      setState(() {
        _imageBytes = bytes;
        generatedText = '';
      });
    } on Object catch (error) {
      _debugLog('Camera error: $error');
      if (!mounted || !_isCurrent(lease, epoch)) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .message('uiCameraUnavailablePleaseUseGalleryToUploadAPhoto'),
          ),
        ),
      );
    }
  }

  Future<void> _generateDiseaseInfo() async {
    if (_isLoading) return;
    final lease = _cacheSession.capture();
    final epoch = _sessionEpoch;
    final l10n = AppLocalizations.of(context);
    _debugLog('Detect clicked. isLoading=$_isLoading');

    if (_imageBytes == null) {
      GreenPlanPopupTheme.showSnackBar(
        context,
        message: l10n.selectImageFirst,
        tone: GreenPlanFeedbackTone.warning,
        icon: Icons.warning_amber_rounded,
      );
      return;
    }

    if (_analysisService == null) {
      GreenPlanPopupTheme.showSnackBar(
        context,
        message: l10n.modelNotInitialized,
        tone: GreenPlanFeedbackTone.error,
        icon: Icons.error_outline,
      );
      return;
    }

    setState(() {
      _isLoading = true;
      generatedText = '';
    });

    try {
      final language = await AiLanguage.responseLanguage();
      if (!mounted || !_isCurrent(lease, epoch)) return;
      final imageBytes = _imageBytes;
      if (imageBytes == null) {
        throw StateError('Please select an image before analysis.');
      }
      final result = await _analysisService!.analyze(imageBytes, language);
      if (!mounted || !_isCurrent(lease, epoch)) return;
      _debugPrintAiResponse('DiseaseDetection', result);

      // Persist only to the owner captured before the AI call; the result must
      // never reappear after logout or an account switch.
      if (!await _addToHistory(result, imageBytes, lease, epoch)) return;
      if (!mounted || !_isCurrent(lease, epoch)) return;
      setState(() {
        generatedText = result;
        _isLoading = false;
      });
      _showResultSheet();
    } on Object catch (e) {
      if (!mounted || !_isCurrent(lease, epoch)) return;
      _debugLog('AI call failed: $e');
      if (mounted) {
        setState(() {
          final message = e.toString().toLowerCase();
          generatedText = message.contains('503') ||
                  message.contains('unavailable')
              ? 'The AI service is busy right now. Please try again shortly.'
              : 'Failed to generate response. Please try again.';
          _isLoading = false;
        });
      }
    }
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.7) return Colors.green;
    if (confidence >= 0.4) return Colors.orange;
    return Colors.red;
  }

  String _getConfidenceLabel(double confidence, AppLocalizations l10n) {
    if (confidence >= 0.7) return l10n.high;
    if (confidence >= 0.4) return l10n.medium;
    return l10n.low;
  }

  Widget _buildConfidenceMeter(double confidence, AppLocalizations l10n) {
    final color = _getConfidenceColor(confidence);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.confidence,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getConfidenceLabel(confidence, l10n),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: confidence,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)
                .inlineText('${(confidence * 100).toInt()}%'),
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _shareResults() {
    // Copy to clipboard as a simple share mechanism
    if (generatedText.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: generatedText));
      final l10n = AppLocalizations.of(context);
      GreenPlanPopupTheme.showSnackBar(
        context,
        message: l10n
            .text('copiedToClipboard')
            .replaceAll('{label}', l10n.shareResults),
        tone: GreenPlanFeedbackTone.success,
        icon: Icons.check_circle_outline,
      );
    }
  }

  void _showResultSheet() {
    final l10n = AppLocalizations.of(context);
    final confidence = DetectionEntry.estimateConfidence(generatedText);
    final isHealthy = DetectionEntry.checkIfHealthy(generatedText);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        _visibleSheetContext = sheetContext;
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isHealthy
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.orange.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isHealthy ? Icons.check_circle : Icons.warning_rounded,
                        color: isHealthy ? Colors.green : Colors.orange,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.analysisComplete,
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            isHealthy ? l10n.healthy : l10n.diseased,
                            style: GoogleFonts.poppins(
                              color: isHealthy ? Colors.green : Colors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                      ),
                    ),
                  ],
                ),
              ),
              // Confidence meter
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildConfidenceMeter(confidence, l10n),
              ),
              const SizedBox(height: 16),
              // Results
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.diseaseDetails,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: MarkdownBody(
                          data: generatedText,
                          styleSheet: MarkdownStyleSheet(
                            h1: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            h2: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            p: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey[800],
                              height: 1.5,
                            ),
                            strong: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              color: Colors.teal[700],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              // Actions
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _shareResults,
                        icon: const Icon(Icons.share_rounded),
                        label: Text(l10n.shareResults),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.check),
                        label: Text(l10n.confirm),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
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
    );
  }

  Widget _buildDetectionTab(AppLocalizations l10n) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image preview
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 320,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color:
                          _imageBytes != null ? Colors.teal : Colors.grey[300]!,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal
                            .withValues(alpha: _imageBytes != null ? 0.2 : 0),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(21),
                    child: _imageBytes != null
                        ? Image.memory(
                            _imageBytes!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          )
                        : Container(
                            color: Colors.grey[100],
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_rounded,
                                  size: 80,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.chooseSource,
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[600],
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.tapToAnalyze,
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[400],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Source buttons
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.photo_library_rounded,
                      label: l10n.gallery,
                      color: Colors.purple,
                      onTap: _pickFiles,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.camera_alt_rounded,
                      label: l10n.camera,
                      color: Colors.blue,
                      onTap: _captureImage,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Detect button
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _generateDiseaseInfo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _imageBytes != null ? Colors.teal : Colors.grey[400],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: _imageBytes != null ? 8 : 0,
                    shadowColor: Colors.teal.withValues(alpha: 0.5),
                  ),
                  child: _isLoading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              l10n.analyzing,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.biotech_rounded, size: 28),
                            const SizedBox(width: 12),
                            Text(
                              l10n.detect,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              if (!_isLoading && generatedText.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  generatedText,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              // Recent detections preview
              if (_history.isNotEmpty) ...[
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.recentDetections,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _selectedTab = 1),
                      child: Text(l10n.viewDetails),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _history.take(5).length,
                    itemBuilder: (ctx, i) {
                      final entry = _history[i];
                      return Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                entry.isHealthy ? Colors.green : Colors.orange,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (entry.imageBytes != null)
                                Image.memory(
                                  entry.imageBytes!,
                                  fit: BoxFit.cover,
                                )
                              else
                                Container(
                                  color: Colors.grey[200],
                                  child: const Icon(
                                    Icons.image,
                                    color: Colors.grey,
                                  ),
                                ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  color: (entry.isHealthy
                                          ? Colors.green
                                          : Colors.orange)
                                      .withValues(alpha: 0.9),
                                  child: Icon(
                                    entry.isHealthy
                                        ? Icons.check_circle
                                        : Icons.warning_rounded,
                                    color: Colors.white,
                                    size: 16,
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
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryTab(AppLocalizations l10n) {
    if (_historyLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              l10n.noHistoryYet,
              style: GoogleFonts.poppins(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Clear history button
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: _clearHistory,
                icon: const Icon(Icons.delete_sweep, color: Colors.red),
                label: Text(
                  l10n.clearHistory,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ),
        // History list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _history.length,
            itemBuilder: (ctx, i) {
              final entry = _history[i];
              return _buildHistoryCard(entry, l10n);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(DetectionEntry entry, AppLocalizations l10n) {
    final dateStr =
        '${entry.timestamp.day}/${entry.timestamp.month}/${entry.timestamp.year}';
    final timeStr =
        '${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}';

    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _deleteHistoryEntry(entry.id),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        child: InkWell(
          onTap: () => _showHistoryDetail(entry, l10n),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Image thumbnail
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: entry.isHealthy ? Colors.green : Colors.orange,
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: entry.imageBytes != null
                        ? Image.memory(entry.imageBytes!, fit: BoxFit.cover)
                        : Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.image, color: Colors.grey),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: entry.isHealthy
                                  ? Colors.green.withValues(alpha: 0.1)
                                  : Colors.orange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              entry.isHealthy ? l10n.healthy : l10n.diseased,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: entry.isHealthy
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            dateStr,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.diseaseName ??
                            (entry.isHealthy
                                ? l10n.plantHealthy
                                : l10n.unknown),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            timeStr,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _getConfidenceColor(entry.confidence)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              AppLocalizations.of(context).inlineText(
                                '${(entry.confidence * 100).toInt()}%',
                              ),
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _getConfidenceColor(entry.confidence),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showHistoryDetail(DetectionEntry entry, AppLocalizations l10n) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        _visibleSheetContext = sheetContext;
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: entry.isHealthy
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.orange.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        entry.isHealthy
                            ? Icons.check_circle
                            : Icons.warning_rounded,
                        color: entry.isHealthy ? Colors.green : Colors.orange,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.diseaseName ??
                                (entry.isHealthy
                                    ? l10n.healthy
                                    : l10n.diseased),
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context).inlineText(
                              '${entry.timestamp.day}/${entry.timestamp.month}/${entry.timestamp.year}',
                            ),
                            style: GoogleFonts.poppins(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                      ),
                    ),
                  ],
                ),
              ),
              if (entry.imageBytes != null)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: MemoryImage(entry.imageBytes!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildConfidenceMeter(entry.confidence, l10n),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: MarkdownBody(
                      data: entry.result,
                      styleSheet: MarkdownStyleSheet(
                        p: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey[800],
                          height: 1.5,
                        ),
                        strong: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: Colors.teal[700],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.diseaseDetection,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00796B), Color(0xFF4CAF50)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: ColoredBox(
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton(
                    label: l10n.detect,
                    icon: Icons.biotech_rounded,
                    isSelected: _selectedTab == 0,
                    onTap: () => setState(() => _selectedTab = 0),
                  ),
                ),
                Expanded(
                  child: _buildTabButton(
                    label: l10n.detectionHistory,
                    icon: Icons.history,
                    isSelected: _selectedTab == 1,
                    onTap: _openHistory,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _selectedTab == 0
            ? _buildDetectionTab(l10n)
            : _buildHistoryTab(l10n),
      ),
    );
  }

  void _openHistory() {
    setState(() => _selectedTab = 1);
    // A session change clears in-memory data before the next owner's history
    // load finishes. Refresh on entry so returning to an account never leaves
    // its valid, owner-scoped history hidden behind an empty state.
    unawaited(_loadHistory());
  }

  Widget _buildTabButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? Colors.teal : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? Colors.teal : Colors.grey,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: isSelected ? Colors.teal : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
