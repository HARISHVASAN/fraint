import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../../core/constants/app_colors.dart';

class VoiceInputWidget extends StatefulWidget {
  final Function(String) onResult;
  final String? hint;
  final bool enabled;
  final Duration timeout;

  const VoiceInputWidget({
    super.key,
    required this.onResult,
    this.hint,
    this.enabled = true,
    this.timeout = const Duration(seconds: 30),
  });

  @override
  State<VoiceInputWidget> createState() => _VoiceInputWidgetState();
}

class _VoiceInputWidgetState extends State<VoiceInputWidget> with TickerProviderStateMixin {
  late SpeechToText _speechToText;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;
  
  bool _isListening = false;
  bool _speechEnabled = false;
  String _lastWords = '';
  String _currentLocaleId = '';

  @override
  void initState() {
    super.initState();
    _speechToText = SpeechToText();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _initSpeech();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    try {
      _speechEnabled = await _speechToText.initialize();
      
      // Get available locales
      final locales = await _speechToText.locales();
      
      // Set locale based on current language
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      
      // Default to English if no locales available
      if (locales.isEmpty) {
        _currentLocaleId = 'en_US';
        setState(() {});
        return;
      }
      
      try {
        switch (languageProvider.currentLocale.languageCode) {
          case 'hi':
            final hindiLocale = locales.where((locale) => locale.localeId.startsWith('hi')).firstOrNull;
            _currentLocaleId = hindiLocale?.localeId ?? locales.first.localeId;
            break;
          case 'ta':
            final tamilLocale = locales.where((locale) => locale.localeId.startsWith('ta')).firstOrNull;
            _currentLocaleId = tamilLocale?.localeId ?? locales.first.localeId;
            break;
          default:
            final englishLocale = locales.where((locale) => locale.localeId.startsWith('en')).firstOrNull;
            _currentLocaleId = englishLocale?.localeId ?? locales.first.localeId;
        }
      } catch (e) {
        // Fallback to first available locale
        _currentLocaleId = locales.first.localeId;
      }
    } catch (e) {
      // Speech recognition not available (e.g., on web without proper setup)
      _speechEnabled = false;
      _currentLocaleId = 'en_US';
    }
    
    setState(() {});
  }

  Future<void> _startListening() async {
    if (!widget.enabled || !_speechEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech recognition not available')),
      );
      return;
    }
    
    try {
      setState(() {
        _isListening = true;
      });
      
      _animationController.repeat(reverse: true);
      
      await _speechToText.listen(
        onResult: _onSpeechResult,
        localeId: _currentLocaleId,
        listenFor: widget.timeout,
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        onSoundLevelChange: _onSoundLevelChange,
      );
    } catch (e) {
      setState(() {
        _isListening = false;
      });
      _animationController.stop();
      _animationController.reset();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Speech recognition error: ${e.toString()}')),
      );
    }
  }

  Future<void> _stopListening() async {
    setState(() {
      _isListening = false;
    });
    
    _animationController.stop();
    _animationController.reset();
    
    await _speechToText.stop();
  }

  void _onSpeechResult(result) {
    setState(() {
      _lastWords = result.recognizedWords;
    });
    
    if (result.finalResult) {
      widget.onResult(_lastWords);
      _stopListening();
    }
  }

  void _onSoundLevelChange(double level) {
    // You can use this to show sound level visualization
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isListening ? AppColors.primary : Colors.grey[300]!,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Voice Input Button
          GestureDetector(
            onTap: !_speechEnabled ? null : (_isListening ? _stopListening : _startListening),
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _isListening ? _scaleAnimation.value : 1.0,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: !_speechEnabled 
                          ? Colors.grey[100]
                          : _isListening ? AppColors.primary : Colors.grey[200],
                      boxShadow: _isListening ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ] : null,
                    ),
                    child: Icon(
                      !_speechEnabled 
                          ? Icons.mic_off
                          : _isListening ? Icons.mic : Icons.mic_none,
                      size: 40,
                      color: !_speechEnabled 
                          ? Colors.grey[400]
                          : _isListening ? Colors.white : Colors.grey[600],
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Status Text
          Text(
            !_speechEnabled 
                ? 'Speech recognition not available'
                : _isListening 
                    ? languageProvider.translate('listening')
                    : languageProvider.translate('tap_mic_to_speak'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: !_speechEnabled 
                  ? Colors.red[600]
                  : _isListening ? AppColors.primary : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Recognized Text
          if (_lastWords.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Text(
                _lastWords,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          
          const SizedBox(height: 8),
          
          // Language Indicator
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
            ],
          ),
          
          // Sound Level Indicator (when listening)
          if (_isListening)
            Container(
              margin: const EdgeInsets.only(top: 12),
              height: 4,
              width: 100,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
              child: AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Container(
                    width: 100 * _pulseAnimation.value,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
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
