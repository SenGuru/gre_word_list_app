import 'package:text_to_speech/text_to_speech.dart';

class TTSService {
  final TextToSpeech _tts = TextToSpeech();

  TTSService() {
    _initializeTTS();
  }

  void _initializeTTS() {
    _tts.setLanguage("en-US");
    _tts.setPitch(1.0);
    _tts.setRate(1.0);
  }

  Future<void> speak(String? text) async {
    if (text!.isNotEmpty) {
      _tts.speak(text);
    }
  }

  Future<void> spellOut(String? word) async {
    if (word!.isNotEmpty) {
      // Separate the word into individual characters with a pause between them
      String spelledOut = word.split('').join(' ');
      await _tts.speak(spelledOut);
    }
  }

  Future<void> stop() async {
    _tts.stop();
  }
}
