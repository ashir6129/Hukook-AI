import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class LocalOcrService {
  static final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  
  /// Extract text from image file using on-device ML Kit
  static Future<String> extractTextFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      if (recognizedText.text.isEmpty) {
        return 'No text could be extracted from this image.';
      }
      
      return recognizedText.text;
    } catch (e) {
      return 'Error extracting text: $e';
    }
  }
  
  /// Dispose resources
  static void dispose() {
    _textRecognizer.close();
  }
}
