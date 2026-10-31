import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/core/services/ai_client.dart';
import 'package:smart_gebere/core/services/ai_guidance.dart';
import 'package:smart_gebere/core/widgets/ai_response.dart';
import 'package:smart_gebere/settings/app_settings.dart';

class AICropDoctorPage extends StatefulWidget {
  const AICropDoctorPage({super.key});

  @override
  State<AICropDoctorPage> createState() => _AICropDoctorPageState();
}

class _AICropDoctorPageState extends State<AICropDoctorPage>
    with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  GenerativeModel? _model;
  ChatSession? _chatSession;
  final ImagePicker _picker = ImagePicker();

  // Quick suggestion prompts - context-aware for Ethiopian farming
  final List<Map<String, dynamic>> _quickPrompts = [
    {
      'icon': '🌿',
      'text': 'My crop leaves are turning yellow. What should I check?',
    },
    {'icon': '🐛', 'text': 'How do I control stem borers organically?'},
    {'icon': '💧', 'text': 'How can I tell when my crop needs watering?'},
    {'icon': '🌱', 'text': 'What information helps choose a planting date?'},
    {'icon': '🧪', 'text': 'How to improve clay soil fertility naturally?'},
    {'icon': '🌾', 'text': 'Signs of nitrogen deficiency in maize'},
    {'icon': '☕', 'text': 'How to prevent coffee berry disease?'},
    {'icon': '🌽', 'text': 'Optimal spacing for sorghum planting'},
  ];

  // Strong system instruction for Gemini
  static const String _systemPrompt = '''
You are GreenPlan Crop Doctor, a practical agricultural assistant.
$agriculturalAIGuidance
For a greeting, reply warmly in one or two sentences and ask how you can help.
For a crop problem, use short Markdown sections when relevant:
### What it could be
Give likely causes and a brief evidence-based explanation, with uncertainty.
### What to do now
Give up to three numbered, low-risk actions with clear practical details.
### What I need to know
Ask at most two focused questions that would change the advice.
Mention when urgent local inspection is appropriate. Do not diagnose when
information is insufficient. Keep most replies under 200 words, avoid jargon,
and explain technical terms. Do not give invented confidence percentages.
''';

  @override
  void initState() {
    super.initState();
    _initializeAI();
    _addWelcomeMessage();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addWelcomeMessage() {
    // Welcome message is in English to be universally understood on first load
    _messages.add(
      ChatMessage(
        text: '''
Hello! I'm your **GreenPlan Crop Doctor**.

Tell me your crop, symptoms, and where you grow it, or attach a clear photo.

I can help you explore likely causes and choose practical next steps. A photo can suggest a problem; it cannot confirm every diagnosis.

**How can I help today?**''',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  Future<void> _initializeAI() async {
    try {
      // Try multiple API key environment variable names
      final apiKey = dotenv.env['GEMINI_API_KEY'] ??
          dotenv.env['API_KEY'] ??
          dotenv.env['GOOGLE_API_KEY'] ??
          '';

      if (apiKey.isEmpty) {
        debugPrint('[AICropDoctor] No API key found in environment');
        _showError('AI service not configured. Please check your API key.');
        return;
      }

      // Prefer the latest model for best performance
      final modelName = dotenv.env['GEMINI_MODEL'] ?? 'gemini-3.1-flash-lite';

      _model = GenerativeModel(
        httpClient: AIClient(),
        model: modelName,
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.2,
          topK: 40,
          topP: 0.95,
          maxOutputTokens: 2048,
        ),
        systemInstruction: Content.text(_systemPrompt),
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.high),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.high),
          SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.high),
          SafetySetting(
            HarmCategory.dangerousContent,
            HarmBlockThreshold.medium,
          ),
        ],
      );

      _chatSession = _model!.startChat();
      if (mounted) setState(() {});
      debugPrint(
        '[AICropDoctor] AI initialized successfully with model: $modelName',
      );
    } on Object catch (e) {
      debugPrint('[AICropDoctor] Error initializing AI: $e');
      _showError('Failed to initialize AI. Please check your connection.');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  Future<void> _sendMessage(String text, {XFile? image}) async {
    if (text.trim().isEmpty && image == null) return;
    if (_isLoading) return;
    if (_model == null) {
      await _initializeAI();
      if (_model == null || !mounted) return;
    }

    final settings = Provider.of<AppSettings>(context, listen: false);
    final language = settings.aiLanguageName();

    // Add user message
    setState(() {
      _messages.add(
        ChatMessage(
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
          imageFile: image,
        ),
      );
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      String response;

      if (mounted && image != null) {
        // Enhanced image-based diagnosis with strong prompt
        final bytes = await image.readAsBytes();
        final prompt = '''
## Image Analysis Request

**User's Question**: ${text.isNotEmpty ? text : 'Please analyze this plant and tell me if there are any problems.'}

**Instructions for Analysis**:
1. First, identify what you can see (plant type, growth stage, overall health)
2. Look for any abnormalities:
   - Leaf discoloration (yellowing, browning, spots)
   - Wilting or drooping
   - Pest presence or damage signs
   - Disease symptoms (lesions, mold, decay)
   - Nutrient deficiency indicators
3. Provide diagnosis with confidence level
4. Give specific, actionable treatment recommendations
5. Include prevention tips for the future

**Important**:
- Be specific about what you observe
- If the image is unclear, ask for a better photo
- Use the user-provided farming location; ask if missing
- Suggest locally available solutions

Please respond in **$language**.
''';

        final content = [
          Content.multi([
            TextPart(prompt),
            DataPart(
              image.mimeType ??
                  (image.name.toLowerCase().endsWith('.png')
                      ? 'image/png'
                      : 'image/jpeg'),
              bytes,
            ),
          ]),
        ];

        final result = await _chatSession!.sendMessage(content.single);
        response = result.text ??
            'I could not analyze the image. Please try again with a clearer photo.';
      } else {
        // Enhanced text-based query with context
        final enhancedPrompt = '''
**Farmer's Question**: $text

**Context**: Use the location and growing conditions supplied in this conversation. Ask if missing.

**Instructions**:
- Provide specific, actionable advice
- Do not assume climate, soil, country, or available resources
- Suggest locally available solutions
- Include both immediate actions and long-term recommendations
- Be encouraging and supportive

Please respond in **$language**.
''';

        final result =
            await _chatSession!.sendMessage(Content.text(enhancedPrompt));
        response = result.text ??
            'I could not process your request. Please try again.';
      }

      if (mounted) {
        setState(() {
          _messages.add(
            ChatMessage(
              text: response,
              isUser: false,
              timestamp: DateTime.now(),
            ),
          );
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } on Object catch (e) {
      debugPrint('[AICropDoctor] Error: $e');

      var errorMessage = 'Sorry, I encountered an error.';
      final errorStr = e.toString().toLowerCase();

      if (errorStr.contains('503') ||
          errorStr.contains('high demand') ||
          errorStr.contains('unavailable')) {
        errorMessage =
            'The AI provider is busy. Retries were unsuccessful. Please try again shortly.';
      } else if (errorStr.contains('api key') ||
          errorStr.contains('permission') ||
          errorStr.contains('403')) {
        errorMessage =
            'AI access was rejected. Check the API key and its project permissions.';
      } else if (errorStr.contains('network') ||
          errorStr.contains('connection')) {
        errorMessage =
            '📶 No internet connection. Please check your network and try again.';
      } else if (errorStr.contains('quota') || errorStr.contains('limit')) {
        errorMessage =
            '⚠️ Service temporarily unavailable. Please try again later.';
      } else if (errorStr.contains('not found') ||
          errorStr.contains('not supported')) {
        // Try fallback model
        await _tryFallbackModel();
        return;
      } else {
        errorMessage =
            '❌ Something went wrong. Please try again or rephrase your question.';
      }

      if (mounted) {
        setState(() {
          _messages.add(
            ChatMessage(
              text: errorMessage,
              isUser: false,
              timestamp: DateTime.now(),
              isError: true,
            ),
          );
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _tryFallbackModel() async {
    try {
      final apiKey =
          dotenv.env['GEMINI_API_KEY'] ?? dotenv.env['API_KEY'] ?? '';

      _model = GenerativeModel(
        httpClient: AIClient(),
        model: 'gemini-3.1-flash-lite',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.2,
          maxOutputTokens: 2048,
        ),
        systemInstruction: Content.text(_systemPrompt),
      );

      _chatSession = _model!.startChat();

      if (mounted) {
        setState(() {
          _messages.add(
            ChatMessage(
              text:
                  '🔄 Reconnected to AI service. Please try your question again.',
              isUser: false,
              timestamp: DateTime.now(),
            ),
          );
          _isLoading = false;
        });
      }
    } on Object catch (e) {
      debugPrint('[AICropDoctor] Fallback failed: $e');
      if (mounted) {
        setState(() {
          _messages.add(
            ChatMessage(
              text: '❌ AI service unavailable. Please try again later.',
              isUser: false,
              timestamp: DateTime.now(),
              isError: true,
            ),
          );
          _isLoading = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (mounted && image != null) {
        await _sendMessage(_messageController.text, image: image);
      }
    } on Object catch (e) {
      debugPrint('[AICropDoctor] Image picker error: $e');
      _showError('Could not access camera/gallery. Please check permissions.');
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '📸 Add Photo for Diagnosis',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Take a close-up photo of the affected plant part',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageSourceOption(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  color: const Color(0xFF4CAF50),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                _buildImageSourceOption(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  color: const Color(0xFF2196F3),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('🩺', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'GreenPlan Crop Doctor',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _model != null
                              ? Colors.greenAccent
                              : Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _model != null ? 'Ready' : 'Not configured',
                        style: const TextStyle(
                          fontSize: 11,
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
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'New Conversation',
            onPressed: () {
              setState(() {
                _messages.clear();
                _addWelcomeMessage();
                _chatSession = _model?.startChat();
              });
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'tips') {
                _showTipsDialog();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'tips',
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline, color: Colors.amber),
                    const SizedBox(width: 8),
                    const Text('Tips for Better Diagnosis'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isLoading) {
                  return _buildTypingIndicator();
                }
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),

          // Quick prompts (show only if minimal messages)
          if (_messages.length <= 1)
            Container(
              height: 50,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _quickPrompts.length,
                itemBuilder: (context, index) {
                  final prompt = _quickPrompts[index];
                  final promptText = prompt['text'] as String? ?? '';
                  final promptIcon = prompt['icon'] as String? ?? '💬';
                  return GestureDetector(
                    onTap: () => _sendMessage(promptText),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF4CAF50).withAlpha(77),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(13),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            promptIcon,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(width: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 200),
                            child: Text(
                              promptText,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[700],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

          // Input area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Image button
                  GestureDetector(
                    onTap: _showImageSourceDialog,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Color(0xFF4CAF50),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Text input
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Ask about your crops...',
                          hintStyle: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: _sendMessage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Send button
                  GestureDetector(
                    onTap: () => _sendMessage(_messageController.text),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFF4CAF50).withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.send, color: Colors.white),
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

  void _showTipsDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Text('💡', style: TextStyle(fontSize: 24)),
            SizedBox(width: 8),
            Text(
              'Tips for Better Results',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTip(
                '📸',
                'For photos, take close-up shots of affected areas',
              ),
              _buildTip('🌡️', 'Mention your location and current weather'),
              _buildTip('📅', 'Tell me when the problem started'),
              _buildTip('🌱', 'Specify the crop type and growth stage'),
              _buildTip('💊', "List any treatments you've already tried"),
              _buildTip(
                '📍',
                'Describe if the problem is widespread or localized',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Got it!',
              style: TextStyle(
                color: Color(0xFF2E7D32),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width > 900
              ? 760
              : MediaQuery.of(context).size.width * 0.92,
        ),
        child: Column(
          crossAxisAlignment: message.isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            // Image if present
            if (message.imageFile != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: kIsWeb
                      ? Image.network(
                          message.imageFile!.path,
                          height: 180,
                          fit: BoxFit.cover,
                        )
                      : Image.file(
                          File(message.imageFile!.path),
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
            // Message bubble
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: message.isUser
                    ? const Color(0xFF2E7D32)
                    : message.isError
                        ? Colors.red[50]
                        : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(message.isUser ? 18 : 4),
                  bottomRight: Radius.circular(message.isUser ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: !message.isUser && !message.isError
                  ? AIResponse(text: message.text)
                  : SelectableText(
                      message.text,
                      style: TextStyle(
                        color: message.isUser
                            ? Colors.white
                            : message.isError
                                ? Colors.red[700]
                                : Colors.grey[800],
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
            ),
            // Timestamp
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
              child: Text(
                _formatTime(message.timestamp),
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🩺',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 8),
            Text(
              'Preparing your advice...',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 4),
            _buildDot(0),
            const SizedBox(width: 4),
            _buildDot(1),
            const SizedBox(width: 4),
            _buildDot(2),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + (index * 200)),
      builder: (context, value, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color:
                const Color(0xFF4CAF50).withValues(alpha: 0.3 + (0.7 * value)),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class ChatMessage {
  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.imageFile,
    this.isError = false,
  });
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final XFile? imageFile;
  final bool isError;
}
