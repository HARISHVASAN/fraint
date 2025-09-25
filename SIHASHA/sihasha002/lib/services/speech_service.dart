import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  static final SpeechToText _speechToText = SpeechToText();
  static bool _isInitialized = false;
  static bool _isListening = false;
  static String _currentLocale = 'en_IN';

  // Supported locales for Indian languages
  static const Map<String, String> _supportedLocales = {
    'en_IN': 'English (India)',
    'hi_IN': 'Hindi (India)',
    'ta_IN': 'Tamil (India)',
    'te_IN': 'Telugu (India)',
    'bn_IN': 'Bengali (India)',
    'gu_IN': 'Gujarati (India)',
    'kn_IN': 'Kannada (India)',
    'ml_IN': 'Malayalam (India)',
    'mr_IN': 'Marathi (India)',
    'pa_IN': 'Punjabi (India)',
  };

  StreamController<String>? _speechController;
  StreamController<String>? _partialResultsController;
  StreamController<bool>? _listeningController;

  Stream<String>? get speechStream => _speechController?.stream;
  Stream<String>? get partialResultsStream => _partialResultsController?.stream;
  Stream<bool>? get listeningStream => _listeningController?.stream;

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Request microphone permission
      final status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        throw Exception('Microphone permission denied');
      }

      // Initialize speech to text
      final available = await _speechToText.initialize(
        onStatus: _onSpeechStatus,
        onError: _onSpeechError,
        debugLogging: false,
      );

      if (available) {
        _isInitialized = true;
        _speechController = StreamController<String>.broadcast();
        _partialResultsController = StreamController<String>.broadcast();
        _listeningController = StreamController<bool>.broadcast();
        return true;
      } else {
        throw Exception('Speech to text not available');
      }
    } catch (e) {
      print('Speech service initialization error: $e');
      return false;
    }
  }

  Future<bool> startListening({
    String? locale,
    Duration? listenFor,
    Duration? pauseFor,
    bool partialResults = true,
    bool onDevice = true,
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return false;
    }

    if (_isListening) {
      await stopListening();
    }

    try {
      final selectedLocale = locale ?? _currentLocale;
      final availableLocales = await _speechToText.locales();
      
      // Check if selected locale is available
      final isLocaleAvailable = availableLocales.any(
        (locale) => locale.localeId == selectedLocale,
      );

      if (!isLocaleAvailable) {
        // Fallback to English if selected locale is not available
        _currentLocale = 'en_IN';
      } else {
        _currentLocale = selectedLocale;
      }

      _isListening = await _speechToText.listen(
        onResult: _onSpeechResult,
        localeId: _currentLocale,
        listenFor: listenFor ?? const Duration(seconds: 30),
        pauseFor: pauseFor ?? const Duration(seconds: 3),
        partialResults: partialResults,
        onDevice: onDevice,
        listenMode: ListenMode.confirmation,
      );

      _listeningController?.add(_isListening);
      return _isListening;
    } catch (e) {
      print('Start listening error: $e');
      return false;
    }
  }

  Future<void> stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _isListening = false;
      _listeningController?.add(false);
    }
  }

  Future<void> cancelListening() async {
    if (_isListening) {
      await _speechToText.cancel();
      _isListening = false;
      _listeningController?.add(false);
    }
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (result.finalResult) {
      _speechController?.add(result.recognizedWords);
    } else {
      _partialResultsController?.add(result.recognizedWords);
    }
  }

  void _onSpeechStatus(String status) {
    print('Speech status: $status');
    
    switch (status) {
      case 'listening':
        _isListening = true;
        _listeningController?.add(true);
        break;
      case 'notListening':
        _isListening = false;
        _listeningController?.add(false);
        break;
      case 'done':
        _isListening = false;
        _listeningController?.add(false);
        break;
    }
  }

  void _onSpeechError(SpeechRecognitionError error) {
    print('Speech error: ${error.errorMsg}');
    _isListening = false;
    _listeningController?.add(false);
  }

  // Utility methods
  Future<List<LocaleName>> getAvailableLocales() async {
    if (!_isInitialized) {
      await initialize();
    }
    return await _speechToText.locales();
  }

  List<String> getSupportedLocales() {
    return _supportedLocales.keys.toList();
  }

  String getLocaleDisplayName(String localeId) {
    return _supportedLocales[localeId] ?? localeId;
  }

  String getCurrentLocale() {
    return _currentLocale;
  }

  void setCurrentLocale(String localeId) {
    if (_supportedLocales.containsKey(localeId)) {
      _currentLocale = localeId;
    }
  }

  bool get isListening => _isListening;
  bool get isInitialized => _isInitialized;

  // Quick speech recognition for single phrases
  Future<String?> recognizeOnce({
    String? locale,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return null;
    }

    final completer = Completer<String?>();
    String? result;

    // Set up timeout
    Timer(timeout, () {
      if (!completer.isCompleted) {
        stopListening();
        completer.complete(null);
      }
    });

    // Listen for result
    final subscription = speechStream?.listen((speechResult) {
      if (!completer.isCompleted) {
        result = speechResult;
        stopListening();
        completer.complete(speechResult);
      }
    });

    // Start listening
    final started = await startListening(
      locale: locale,
      listenFor: timeout,
      partialResults: false,
    );

    if (!started) {
      completer.complete(null);
    }

    final finalResult = await completer.future;
    await subscription?.cancel();
    return finalResult;
  }

  // Continuous speech recognition with callbacks
  Future<void> startContinuousListening({
    String? locale,
    required Function(String) onResult,
    Function(String)? onPartialResult,
    Function(bool)? onListeningChanged,
    Duration? listenFor,
    Duration? pauseFor,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    // Set up listeners
    final speechSubscription = speechStream?.listen(onResult);
    final partialSubscription = partialResultsStream?.listen(onPartialResult ?? (_) {});
    final listeningSubscription = listeningStream?.listen(onListeningChanged ?? (_) {});

    // Start listening
    await startListening(
      locale: locale,
      listenFor: listenFor,
      pauseFor: pauseFor,
      partialResults: onPartialResult != null,
    );

    // Clean up subscriptions when listening stops
    listeningStream?.listen((isListening) {
      if (!isListening) {
        speechSubscription?.cancel();
        partialSubscription?.cancel();
        listeningSubscription?.cancel();
      }
    });
  }

  // Dispose resources
  void dispose() {
    _speechController?.close();
    _partialResultsController?.close();
    _listeningController?.close();
    _speechToText.stop();
  }
}
