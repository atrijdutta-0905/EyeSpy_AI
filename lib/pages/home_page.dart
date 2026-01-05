import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';


enum AnalysisMode { general, currency, text, color, qrScan }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  AnalysisMode _currentMode = AnalysisMode.general;
  
  FlutterTts? _tts;
  SpeechToText? _speechToText;
  bool _isListening = false;

  String? _lastDetectedUrl;
  
  GenerativeModel? _geminiModel;
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  void _switchToNextMode() {
  // Cycles through all modes: General -> Currency -> Text -> Color -> QR Scan
  int nextIndex = (_currentMode.index + 1) % AnalysisMode.values.length;
  _changeMode(AnalysisMode.values[nextIndex]);
}

void _switchToPreviousMode() {
  int prevIndex = (_currentMode.index - 1 + AnalysisMode.values.length) % AnalysisMode.values.length;
  _changeMode(AnalysisMode.values[prevIndex]);
}

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeApp();
  }

  @override
void dispose() {
  // Stop everything before cleaning up memory
  _tts?.stop(); 
  _cameraController?.dispose();
  _speechToText?.stop();
  
  // Remove the observer
  WidgetsBinding.instance.removeObserver(this);
  super.dispose();
}

 @override
void didChangeAppLifecycleState(AppLifecycleState state) {
  super.didChangeAppLifecycleState(state);

  // If the app is minimized, paused, or detached (closed)
  if (state == AppLifecycleState.paused || 
      state == AppLifecycleState.inactive || 
      state == AppLifecycleState.detached) {
    
    // 1. Stop the Text-to-Speech immediately
    _tts?.stop(); 
    
    // 2. Stop the camera to save battery and prevent loops
    if (_cameraController != null && _cameraController!.value.isStreamingImages) {
      _cameraController?.stopImageStream();
    }
  }
}

  Future<void> _initializeApp() async {
    await _requestPermissions();
    await _initializeTTS();
    await _initializeSpeechToText();
    await _initializeCamera();
    await _initializeGemini();
    await _tts?.awaitSpeakCompletion(true);
    Future.delayed(Duration.zero, () async {
    await _speak('Welcome to EyeSpy AI. Your AI-powered visual assistant. Double tap to analyze the scene in front. Long press the screen to ask questions. You can change the mode by swiping.');
  });
  }

  Future<void> _requestPermissions() async {
    await Permission.camera.request();
    await Permission.microphone.request();
  }

  Future<void> _initializeTTS() async {
    _tts = FlutterTts();
    await _tts?.setLanguage('en-US');
    await _tts?.setSpeechRate(0.5);
    await _tts?.setVolume(1.0);
    await _tts?.setPitch(1.0);
  }

  Future<void> _initializeSpeechToText() async {
    _speechToText = SpeechToText();
    await _speechToText?.initialize(
      onError: (error) => debugPrint('Speech recognition error: $error'),
      onStatus: (status) => debugPrint('Speech recognition status: $status'),
    );
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        await _speak('No camera available');
        return;
      }

      _cameraController = CameraController(
        _cameras![0],
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController?.initialize();
      if (mounted) {
        setState(() => _isCameraInitialized = true);
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
      await _speak('Camera initialization failed');
    }
  }

  Future<void> _initializeGemini() async {
    if (_apiKey.isEmpty) {
      await _speak('Gemini API key is not set. Please configure it to use AI features.');
      return;
    }
    _geminiModel = GenerativeModel(
      model: 'gemini-3-flash-preview',
      apiKey: _apiKey,
    );
  }

  

Future<void> _speak(String text) async {
  if (text.isEmpty) return;

  try {
    // 1. Keep the screen awake before starting speech
    await WakelockPlus.enable(); 

    // 2. Start speaking
    await _tts?.speak(text);

    // 3. Optional: Only disable if you aren't expecting a follow-up 
    // or use the completion handler to disable it automatically.
  } catch (e) {
    debugPrint("TTS Error: $e");
    await WakelockPlus.disable(); // Ensure it releases on error
  }
}

  Future<void> _startListening() async {
    if (_speechToText?.isAvailable ?? false) {
      HapticFeedback.mediumImpact();
      setState(() => _isListening = true);
      await _speak('Listening');
      
      await _speechToText?.listen(
        onResult: (result) async {
          if (result.finalResult) {
            final question = result.recognizedWords;
            setState(() => _isListening = false);
            await _processCustomQuestion(question);
          }
        },
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 3),
      );
    }
  }

  Future<void> _stopListening() async {
    await _speechToText?.stop();
    setState(() => _isListening = false);
  }

  String _getModePrompt() {
    switch (_currentMode) {
      case AnalysisMode.general:
        return '''Describe this image in detail for a visually impaired person. 
Use clock positions (e.g., "The chair is at 2 o'clock") to indicate object locations relative to the center of the image.
12 o'clock is at the top, 3 o'clock is on the right, 6 o'clock is at the bottom, and 9 o'clock is on the left.
Include: main objects, their positions using clock directions, colors, text visible, people (if any), and potential hazards.
Be concise but thorough.''';
      
      case AnalysisMode.currency:
        return '''Identify any currency (bills or coins) in this image.
State the denomination, country, and total amount if multiple bills/coins are visible.
Use clock positions to indicate where each bill or coin is located.
If no currency is visible, say "No currency detected".''';
      
      case AnalysisMode.text:
        return '''Read all visible text in this image, from top to bottom, left to right.
Include signs, labels, documents, and any written content.
If text is too blurry or unclear, mention that.
If no text is visible, say "No readable text detected".''';
      
      case AnalysisMode.color:
        return '''Identify and describe the main colors in this image.
For each significant object, state its color and position using clock directions.
Describe the overall color scheme (bright, dark, warm, cool).
Provide ONLY the common name of the color (e.g., "Navy Blue" or "Forest Green").
NEVER provide RGB values, hex codes, or numbers.
Be specific about color names.''';
      
      case AnalysisMode.qrScan:
        return '''Look for QR codes or barcodes in this image.
1.If found, describe its location using clock positions.
2. Extract the URL.
3. Explain what this link is for based on surrounding text or logos (e.g., "This is a menu for a cafe").
4. If no link is found, describe the object the QR is attached to.
5. If no QR code or barcode is visible, say "No QR code or barcode detected".''';
    }
  }

  Future<void> _navigateTo(String destination) async {
  // Encodes the destination (e.g., "nearest hospital") for a URL
  // 1. Voice Confirmation: Essential so the user isn't confused by the app switch
  await _speak("Opening Google Maps for directions to $destination. Please wait while I switch apps.");
  
  // Give the user 5 seconds to hear the message before the screen changes
  await Future.delayed(const Duration(milliseconds: 9000));

  final String query = Uri.encodeComponent(destination);
  final Uri googleMapsUri = Uri.parse("https://www.google.com/maps/search/?api=1&query=$query");

  try {
    if (await canLaunchUrl(googleMapsUri)) {
      await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
      await HapticFeedback.vibrate(); // Feedback for the user
    } else {
      await _speak("I could not open the maps application.");
    }
  } catch (e) {
    debugPrint('Navigation error: $e');
    await _speak("Navigation failed.");
  }
}

  Future<void> _analyzeImage() async {
    if (_isProcessing || _cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    setState(() => _isProcessing = true);
    HapticFeedback.heavyImpact();
    await _speak('Analyzing');

    try {
      final XFile imageFile = await _cameraController!.takePicture();
      final Uint8List imageBytes = await imageFile.readAsBytes();

      if (_geminiModel == null) {
        await _speak('AI service not configured. Please set your Gemini API key.');
        setState(() => _isProcessing = false);
        return;
      }

      final prompt = _getModePrompt();
      final imagePart = DataPart('image/jpeg', imageBytes);
      final response = await _geminiModel!.generateContent([
        Content.multi([TextPart(prompt), imagePart])
      ]);

      final result = response.text ?? 'No description available';
      await _speak(result);

      if (_currentMode == AnalysisMode.color) {
  // Regex to remove anything that looks like (255, 255, 255) or #FFFFFF
  String cleanResult = result.replaceAll(RegExp(r'\(?\d+\s*,\s*\d+\s*,\s*\d+\)?|#[0-9a-fA-F]{6}'), '');
  
  if (cleanResult.trim().isEmpty) {
    await _speak("I couldn't identify a clear color name. Please try again.");
  } else {
    await _speak(cleanResult);
  }
}

     // NEW: Detect if the result contains a website link
     final urlRegExp = RegExp(r'(https?:\/\/[^\s]+)');
     final match = urlRegExp.firstMatch(result);

    if (match != null) {
      // Clean the URL to remove trailing punctuation like periods or commas
  String rawUrl = match.group(0)!;
  _lastDetectedUrl = rawUrl.replaceAll(RegExp(r'[.,;]$'), '');

      // Voice prompt to guide the blind user
      // Extract a snippet of the Gemini description to explain the link
    String context = result.length > 50 ? "${result.substring(0, 50)}..." : result;
  
  await _speak("The URL extracted from the image is $rawUrl. It seems to be a link for $context.");
     await Future.delayed(const Duration(milliseconds: 10000)); // Short pause after reading link
      await _speak("Double-tap anywhere on the screen to open it in your browser.");
  
     // Vibrate to give tactile feedback that an action is available
     HapticFeedback.vibrate();
     } else {
      _lastDetectedUrl = null; // Clear it if no link is found
    }
      await HapticFeedback.vibrate();
      HapticFeedback.mediumImpact();
    } catch (e) {
      debugPrint('Analysis error: $e');
      await _speak('Analysis failed. Please try again.');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _processCustomQuestion(String question) async {
    final lowercaseQuestion = question.toLowerCase();
  if (lowercaseQuestion.contains('navigate to') || 
      lowercaseQuestion.contains('directions to') || 
      lowercaseQuestion.contains('take me to')||
      lowercaseQuestion.contains('find me')||
      lowercaseQuestion.contains('go to')||
      lowercaseQuestion.contains('route to')||
      lowercaseQuestion.contains('location of')||
      lowercaseQuestion.contains('where is')||
      lowercaseQuestion.contains('how do i get to')||
      lowercaseQuestion.contains('show me directions to')||
      lowercaseQuestion.contains('get me to')) {
    
    // Call the function to clear the "unused" warning
    await _navigateTo(question); 
    return; // Exit early to skip image analysis
  }
    if (_isProcessing || _cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    setState(() => _isProcessing = true);
    HapticFeedback.heavyImpact();
    await _speak('Processing your question');

    try {
      final XFile imageFile = await _cameraController!.takePicture();
      final Uint8List imageBytes = await imageFile.readAsBytes();

      if (_geminiModel == null) {
        await _speak('AI service not configured');
        setState(() => _isProcessing = false);
        return;
      }

      final prompt = '''$question
Use clock positions (12 o'clock = top, 3 o'clock = right, 6 o'clock = bottom, 9 o'clock = left) 
to describe locations when relevant. Be helpful and concise.''';
      
      final imagePart = DataPart('image/jpeg', imageBytes);
      final response = await _geminiModel!.generateContent([
        Content.multi([TextPart(prompt), imagePart])
      ]);

      final result = response.text ?? 'No answer available';
      await _speak(result);
      HapticFeedback.mediumImpact();
    } catch (e) {
      debugPrint('Question processing error: $e');
      await _speak('Could not process your question. Please try again.');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _changeMode(AnalysisMode mode) {
    setState(() => _currentMode = mode);
    HapticFeedback.selectionClick();
    
    String modeText = '';
    switch (mode) {
      case AnalysisMode.general:
        modeText = 'General mode';
        break;
      case AnalysisMode.currency:
        modeText = 'Currency detection mode';
        break;
      case AnalysisMode.text:
        modeText = 'Text reading mode';
        break;
      case AnalysisMode.color:
        modeText = 'Color identification mode';
        break;
      case AnalysisMode.qrScan:
        modeText = 'QR code scanning mode';
        break;
    }
    _speak(modeText);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Semantics(
      label: 'EyeSpy AI main screen',
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Semantics(
                // TalkBack uses these labels to explain the camera area
                label: 'Camera viewfinder',
                hint: 'Double tap to analyze the scene or open links. Double tap and hold for voice commands.',
                button: true,
                onTap: () async {
                  // This is the CRITICAL FIX: TalkBack double-taps trigger this onTap
                  if (_lastDetectedUrl != null) {
                    final Uri uri = Uri.parse(_lastDetectedUrl!);
                    if (await canLaunchUrl(uri)) {
                      await _speak("Opening link now.");
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                      setState(() => _lastDetectedUrl = null);
                    }
                  } else {
                    _analyzeImage();
                  }
                },
                child: GestureDetector(
                  onLongPressStart: (_) => _startListening(),
                  onLongPressEnd: (_) => _stopListening(),
                  onHorizontalDragEnd: (details) {
    // Detect swipe velocity: Positive is Right, Negative is Left
    if (details.primaryVelocity! > 0) {
      _switchToPreviousMode();
    } else if (details.primaryVelocity! < 0) {
      _switchToNextMode();
    }
  },
                  onDoubleTap: () async {
                    // PRIORITY 1: If a QR link was found, open it
                    if (_lastDetectedUrl != null) {
                      final Uri uri = Uri.parse(_lastDetectedUrl!);
                      if (await canLaunchUrl(uri)) {
                        await _speak("Opening link now.");
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                        
                        setState(() {
                          _lastDetectedUrl = null;
                        });
                      } else {
                        await _speak("Could not open the link.");
                      }
                    } else {
                      // PRIORITY 2: Normal behavior is to analyze the image
                      _analyzeImage();
                    }
                  },
                    child: Stack(
                      children: [
                        if (_isCameraInitialized && _cameraController != null)
                          SizedBox.expand(
                            child: CameraPreview(_cameraController!),
                          )
                        else
                          _buildInitializingView(colorScheme, theme),
                        
                        if (_isListening)
                          _buildOverlay(colorScheme.primary.withValues(alpha: 0.3), Icons.mic, 'LISTENING', colorScheme.onPrimary, theme),
                        
                        if (_isProcessing && !_isListening)
                          _buildOverlay(colorScheme.surface.withValues(alpha: 0.9), null, 'ANALYZING', colorScheme.onSurface, theme, isProcessing: true),

                        // Active Mode Announcement Bar
                        Positioned(
                          top: 16,
                          left: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            decoration: BoxDecoration(
                              color: colorScheme.surface.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: colorScheme.primary,
                                width: 3,
                              ),
                            ),
                            child: Text(
                              _getModeName(_currentMode),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // ACCESSIBLE NAVIGATION BAR
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  border: Border(
                    top: BorderSide(color: colorScheme.outline, width: 2),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ModeButton(
                      icon: Icons.remove_red_eye,
                      label: 'General',
                      isActive: _currentMode == AnalysisMode.general,
                      onTap: () => _changeMode(AnalysisMode.general),
                      colorScheme: colorScheme,
                    ),
                    ModeButton(
                      icon: Icons.attach_money,
                      label: 'Currency',
                      isActive: _currentMode == AnalysisMode.currency,
                      onTap: () => _changeMode(AnalysisMode.currency),
                      colorScheme: colorScheme,
                    ),
                    ModeButton(
                      icon: Icons.text_fields,
                      label: 'Text',
                      isActive: _currentMode == AnalysisMode.text,
                      onTap: () => _changeMode(AnalysisMode.text),
                      colorScheme: colorScheme,
                    ),
                    ModeButton(
                      icon: Icons.palette,
                      label: 'Color',
                      isActive: _currentMode == AnalysisMode.color,
                      onTap: () => _changeMode(AnalysisMode.color),
                      colorScheme: colorScheme,
                    ),
                    ModeButton(
                      icon: Icons.qr_code_scanner,
                      label: 'QR Scan',
                      isActive: _currentMode == AnalysisMode.qrScan,
                      onTap: () => _changeMode(AnalysisMode.qrScan),
                      colorScheme: colorScheme,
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

  // Helper for UI status overlays
  Widget _buildOverlay(Color bgColor, IconData? icon, String text, Color textColor, ThemeData theme, {bool isProcessing = false}) {
    return Container(
      color: bgColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isProcessing) 
              CircularProgressIndicator(strokeWidth: 6, color: theme.colorScheme.primary)
            else 
              Icon(icon, size: 120, color: textColor),
            const SizedBox(height: 32),
            Text(
              text,
              style: theme.textTheme.displaySmall?.copyWith(color: textColor, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitializingView(ColorScheme colorScheme, ThemeData theme) {
    return Container(
      color: colorScheme.surface,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 80, color: colorScheme.onSurface.withValues(alpha: 0.3)),
            const SizedBox(height: 24),
            Text('Initializing camera...', style: theme.textTheme.titleLarge?.copyWith(color: colorScheme.onSurface)),
          ],
        ),
      ),
    );
  }

  String _getModeName(AnalysisMode mode) {
    switch (mode) {
      case AnalysisMode.general: return 'GENERAL';
      case AnalysisMode.currency: return 'CURRENCY';
      case AnalysisMode.text: return 'TEXT';
      case AnalysisMode.color: return 'COLOR';
      case AnalysisMode.qrScan: return 'QR SCAN';
    }
  }
}

// REDESIGNED MODE BUTTON FOR ACCESSIBILITY
class ModeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final ColorScheme colorScheme;

  const ModeButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label mode',
      hint: 'Double tap to switch to $label detection',
      button: true,
      selected: isActive,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 70, // Increased size for easier touch
          height: 85,
          decoration: BoxDecoration(
            color: isActive ? colorScheme.primary : colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? colorScheme.primary : colorScheme.outline,
              width: 3,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 34, color: isActive ? colorScheme.onPrimary : colorScheme.onSurface),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isActive ? colorScheme.onPrimary : colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}