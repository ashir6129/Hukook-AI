import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hukook_mobile_app/services/local_ocr_service.dart';
import 'package:hukook_mobile_app/theme/app_theme.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:animate_do/animate_do.dart';

class VisionScreen extends StatefulWidget {
  const VisionScreen({super.key});

  @override
  State<VisionScreen> createState() => _VisionScreenState();
}

class _VisionScreenState extends State<VisionScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  String? _extractedText;

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _extractedText = null;
      });
      _extractText();
    }
  }

  Future<void> _extractText() async {
    if (_image == null) return;
    setState(() => _isLoading = true);
    try {
      // Use ON-DEVICE OCR - works offline, no tokens used!
      final text = await LocalOcrService.extractTextFromImage(_image!);
      setState(() {
        _extractedText = text;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _extractedText = "Error: $e";
        _isLoading = false;
      });
    }
  }

  void _copyText() {
    if (_extractedText != null) {
      Clipboard.setData(ClipboardData(text: _extractedText!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Text copied to clipboard!'), duration: Duration(seconds: 2)),
      );
    }
  }

  @override
  void dispose() {
    LocalOcrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Scanner 📄'),
        actions: [
          if (_extractedText != null)
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: _copyText,
              tooltip: 'Copy Text',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Card
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Scan documents offline! Text is extracted on your device to save battery and tokens.',
                      style: TextStyle(color: Colors.blue, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Image Preview
            if (_image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.file(_image!, height: 200, width: double.infinity, fit: BoxFit.cover),
              )
            else
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.document_scanner_outlined, size: 50, color: Colors.grey),
                    SizedBox(height: 10),
                    Text('Take a photo or select from gallery', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            
            const SizedBox(height: 20),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                    onPressed: () => _pickImage(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),
            
            if (_isLoading)
              const Center(
                child: Column(
                  children: [
                    SpinKitCircle(color: HukookTheme.emeraldGreen, size: 50),
                    SizedBox(height: 15),
                    Text('Extracting text...', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            else if (_extractedText != null)
              FadeInUp(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: HukookTheme.emeraldGreen.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: HukookTheme.emeraldGreen.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.text_snippet, color: HukookTheme.emeraldGreen),
                              SizedBox(width: 10),
                              Text('Extracted Content', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy, color: HukookTheme.emeraldGreen),
                            onPressed: _copyText,
                            tooltip: 'Copy to clipboard',
                          ),
                        ],
                      ),
                      const Divider(height: 25),
                      SelectableText(
                        _extractedText!,
                        style: const TextStyle(fontSize: 14, height: 1.6, color: Colors.black87),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        '💡 Tip: Copy this text and paste it in Justice Chat to get legal advice!',
                        style: TextStyle(color: Colors.black54, fontSize: 12, fontStyle: FontStyle.italic, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
