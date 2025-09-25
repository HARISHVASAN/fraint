import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../../core/constants/app_colors.dart';

class AIVoiceAssistant extends StatefulWidget {
  final Function(String) onResult;
  final Function(String)? onPartialResult;
  final String? hint;
  final bool enabled;
  final Duration timeout;
  final bool showSuggestions;

  const AIVoiceAssistant({
    super.key,
    required this.onResult,
    this.onPartialResult,
    this.hint,
    this.enabled = true,
    this.timeout = const Duration(seconds: 30),
    this.showSuggestions = true,
  });

  @override
  State<AIVoiceAssistant> createState() => _AIVoiceAssistantState();
}

class _AIVoiceAssistantState extends State<AIVoiceAssistant> with TickerProviderStateMixin {
  late SpeechToText _speechToText;
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _waveAnimation;
  
  bool _isListening = false;
  bool _speechEnabled = false;
  String _lastWords = '';
  String _currentLocaleId = '';
  List<String> _suggestions = [];
  double _soundLevel = 0.0;

  // AI-powered suggestions based on context
  final Map<String, List<String>> _contextSuggestions = {
    'patient_name': [
      'Priya Sharma',
      'Rajesh Kumar',
      'Sunita Devi',
      'Amit Singh',
      'Kavita Patel',
    ],
    'symptoms': [
      'fever',
      'cough',
      'headache',
      'nausea',
      'fatigue',
      'chest pain',
      'shortness of breath',
    ],
    'medications': [
      'paracetamol',
      'iron supplements',
      'folic acid',
      'calcium tablets',
      'vitamin D',
    ],
    'village': [
      'Village A',
      'Village B',
      'Village C',
      'Rural Area',
      'Urban Area',
    ],
  };

  @override
  void initState() {
    super.initState();
    _speechToText = SpeechToText();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _waveAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );
    
    _initSpeech();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
    
    if (_speechEnabled) {
      final locales = await _speechToText.locales();
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      
      switch (languageProvider.currentLocale.languageCode) {
        case 'hi':
          _currentLocaleId = locales.firstWhere(
            (locale) => locale.localeId.startsWith('hi'),
            orElse: () => locales.first,
          ).localeId;
          break;
        case 'ta':
          _currentLocaleId = locales.firstWhere(
            (locale) => locale.localeId.startsWith('ta'),
            orElse: () => locales.first,
          ).localeId;
          break;
        default:
          _currentLocaleId = locales.firstWhere(
            (locale) => locale.localeId.startsWith('en'),
            orElse: () => locales.first,
          ).localeId;
      }
    }
    
    setState(() {});
  }

  Future<void> _startListening() async {
    if (!widget.enabled || !_speechEnabled) return;
    
    setState(() {
      _isListening = true;
      _suggestions = [];
    });
    
    _pulseController.repeat(reverse: true);
    _waveController.repeat();
    
    await _speechToText.listen(
      onResult: _onSpeechResult,
      localeId: _currentLocaleId,
      listenFor: widget.timeout,
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      onSoundLevelChange: _onSoundLevelChange,
    );
  }

  Future<void> _stopListening() async {
    setState(() {
      _isListening = false;
    });
    
    _pulseController.stop();
    _waveController.stop();
    _pulseController.reset();
    _waveController.reset();
    
    await _speechToText.stop();
    
    if (_lastWords.isNotEmpty) {
      _generateSuggestions(_lastWords);
    }
  }

  void _onSpeechResult(result) {
    setState(() {
      _lastWords = result.recognizedWords;
    });
    
    if (widget.onPartialResult != null) {
      widget.onPartialResult!(_lastWords);
    }
    
    if (result.finalResult) {
      widget.onResult(_lastWords);
      _generateSuggestions(_lastWords);
      _stopListening();
    }
  }

  void _onSoundLevelChange(double level) {
    setState(() {
      _soundLevel = level;
    });
  }

  void _generateSuggestions(String text) {
    if (!widget.showSuggestions) return;
    
    final lowerText = text.toLowerCase();
    List<String> newSuggestions = [];
    
    // AI-powered context detection
    if (lowerText.contains('name') || lowerText.contains('patient')) {
      newSuggestions.addAll(_contextSuggestions['patient_name']!);
    } else if (lowerText.contains('symptom') || lowerText.contains('pain') || lowerText.contains('ache')) {
      newSuggestions.addAll(_contextSuggestions['symptoms']!);
    } else if (lowerText.contains('medicine') || lowerText.contains('drug') || lowerText.contains('tablet')) {
      newSuggestions.addAll(_contextSuggestions['medications']!);
    } else if (lowerText.contains('village') || lowerText.contains('area') || lowerText.contains('location')) {
      newSuggestions.addAll(_contextSuggestions['village']!);
    }
    
    // Filter suggestions based on current text
    newSuggestions = newSuggestions.where((suggestion) {
      return suggestion.toLowerCase().contains(lowerText) || 
             lowerText.contains(suggestion.toLowerCase());
    }).toList();
    
    setState(() {
      _suggestions = newSuggestions.take(5).toList();
    });
  }

  void _selectSuggestion(String suggestion) {
    widget.onResult(suggestion);
    setState(() {
      _suggestions = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return Column(
      children: [
        // Main Voice Input Container
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isListening ? AppColors.primary : Colors.grey[300]!,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Voice Input Button with Animation
              GestureDetector(
                onTap: _isListening ? _stopListening : _startListening,
                child: AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _isListening ? _pulseAnimation.value : 1.0,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isListening ? AppColors.primary : Colors.grey[200],
                          boxShadow: _isListening ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ] : null,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Sound Wave Animation
                            if (_isListening)
                              AnimatedBuilder(
                                animation: _waveAnimation,
                                builder: (context, child) {
                                  return CustomPaint(
                                    painter: SoundWavePainter(
                                      animation: _waveAnimation,
                                      soundLevel: _soundLevel,
                                    ),
                                    size: const Size(100, 100),
                                  );
                                },
                              ),
                            // Microphone Icon
                            Icon(
                              _isListening ? Icons.mic : Icons.mic_none,
                              size: 40,
                              color: _isListening ? Colors.white : Colors.grey[600],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Status Text
              Text(
                _isListening 
                    ? 'Listening... Speak now'
                    : widget.hint ?? 'Tap to start voice input',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _isListening ? AppColors.primary : Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 12),
              
              // Recognized Text Display
              if (_lastWords.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Text(
                    _lastWords,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              
              const SizedBox(height: 12),
              
              // Language and Status Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.language,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _getLanguageName(languageProvider.currentLocale.languageCode),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    _speechEnabled ? Icons.check_circle : Icons.error,
                    size: 16,
                    color: _speechEnabled ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _speechEnabled ? 'Ready' : 'Not Available',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _speechEnabled ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        // AI Suggestions
        if (_suggestions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'AI Suggestions',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _suggestions.map((suggestion) {
                    return GestureDetector(
                      onTap: () => _selectSuggestion(suggestion),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                        ),
                        child: Text(
                          suggestion,
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'hi':
        return 'Hindi';
      case 'ta':
        return 'Tamil';
      case 'en':
      default:
        return 'English';
    }
  }
}

class SoundWavePainter extends CustomPainter {
  final Animation<double> animation;
  final double soundLevel;

  SoundWavePainter({
    required this.animation,
    required this.soundLevel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) * (0.5 + (soundLevel * 0.5));

    // Draw multiple wave circles
    for (int i = 0; i < 3; i++) {
      final waveRadius = radius + (i * 10) + (animation.value * 20);
      if (waveRadius < size.width / 2) {
        canvas.drawCircle(center, waveRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}





