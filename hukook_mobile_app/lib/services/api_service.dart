import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  // Global Cloud Server (Hugging Face)
  static const String baseUrl = 'https://ashirkhan123-Hukook-Ai.hf.space';

  Future<Map<String, dynamic>> askQuestion(String query, {List<Map<String, String>>? chatHistory, String? model}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/ask'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'query': query,
        'chat_history': chatHistory ?? [],
        'model': model,
      }),
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get response: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> uploadImage(File imageFile, {String? model}) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/vision'));
    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );
    if (model != null) request.fields['model'] = model;
    final response = await request.send();
    final responseData = await response.stream.bytesToString();
    return jsonDecode(responseData);
  }

  Future<Map<String, dynamic>> uploadAudio(File audioFile, {String? model}) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/voice'));
    request.files.add(
      await http.MultipartFile.fromPath('file', audioFile.path),
    );
    if (model != null) request.fields['model'] = model;
    final response = await request.send();
    final responseData = await response.stream.bytesToString();
    return jsonDecode(responseData);
  }
}
