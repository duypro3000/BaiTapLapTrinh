import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class TranslateScreen extends StatefulWidget {
  const TranslateScreen({super.key});

  @override
  State<TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends State<TranslateScreen> {
  final TextEditingController _sourceController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  late final stt.SpeechToText _speech;
  OnDeviceTranslator? _translator;
  final OnDeviceTranslatorModelManager _modelManager = OnDeviceTranslatorModelManager();
  final ImagePicker _picker = ImagePicker();

  TranslateLanguage _sourceLang = TranslateLanguage.vietnamese;
  TranslateLanguage _targetLang = TranslateLanguage.english;

  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initTranslator();
  }

  Future<void> _initTranslator() async {
    _translator?.close();
    _translator = OnDeviceTranslator(
      sourceLanguage: _sourceLang,
      targetLanguage: _targetLang,
    );
    await _ensureModelsDownloaded();
    setState(() {});
  }

  Future<void> _ensureModelsDownloaded() async {
    try {
      if (!await _modelManager.isModelDownloaded(_langTag(_sourceLang))) {
        await _modelManager.downloadModel(_langTag(_sourceLang), isWifiRequired: false);
      }
      if (!await _modelManager.isModelDownloaded(_langTag(_targetLang))) {
        await _modelManager.downloadModel(_langTag(_targetLang), isWifiRequired: false);
      }
    } catch (_) {}
  }

  String _langTag(TranslateLanguage lang) {
    switch (lang) {
      case TranslateLanguage.vietnamese:
        return 'vi';
      case TranslateLanguage.english:
        return 'en';
      default:
        return 'en';
    }
  }

  Future<void> _translateText() async {
    if (_translator == null) return;
    final String text = _sourceController.text.trim();
    if (text.isEmpty) return;
    try {
      await _ensureModelsDownloaded();
      final String out = await _translator!.translateText(text);
      setState(() {
        _targetController.text = out;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      final String message = e.toString().contains('error_language_not_supported')
          ? 'Model ngôn ngữ chưa sẵn sàng/không hỗ trợ. Hãy đổi cặp ngôn ngữ hoặc bật Internet để tải model.'
          : 'Không thể dịch, vui lòng thử lại.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _listenAndTranslate() async {
    if (!_isListening) {
      final bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (result) {
          _sourceController.text = result.recognizedWords;
        }, localeId: _localeFor(_sourceLang));
      }
    } else {
      setState(() => _isListening = false);
      await _speech.stop();
      await _translateText();
    }
  }

  String _localeFor(TranslateLanguage lang) {
    switch (lang) {
      case TranslateLanguage.vietnamese:
        return 'vi_VN';
      case TranslateLanguage.english:
        return 'en_US';
      default:
        return 'en_US';
    }
  }

  Future<void> _pickImageAndOcr() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.camera);
    if (file == null) return;
    final InputImage image = InputImage.fromFilePath(file.path);
    final TextRecognizer recognizer = TextRecognizer();
    final RecognizedText recognizedText = await recognizer.processImage(image);
    await recognizer.close();
    setState(() {
      _sourceController.text = recognizedText.text;
    });
    await _translateText();
  }

  Future<void> _pickFromGalleryAndOcr() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final InputImage image = InputImage.fromFilePath(file.path);
    final TextRecognizer recognizer = TextRecognizer();
    final RecognizedText recognizedText = await recognizer.processImage(image);
    await recognizer.close();
    setState(() {
      _sourceController.text = recognizedText.text;
    });
    await _translateText();
  }

  @override
  void dispose() {
    _speech.stop();
    _translator?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Dịch văn bản', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(child: _buildLangDropdown(true)),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward),
              const SizedBox(width: 8),
              Expanded(child: _buildLangDropdown(false)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sourceController,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'Nhập văn bản nguồn',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                ElevatedButton.icon(
                  onPressed: _translateText,
                  icon: const Icon(Icons.translate),
                  label: const Text('Dịch'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _listenAndTranslate,
                  icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
                  label: Text(_isListening ? 'Dừng' : 'Nói để dịch'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _pickImageAndOcr,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Chụp ảnh để dịch'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _pickFromGalleryAndOcr,
                  icon: const Icon(Icons.photo),
                  label: const Text('Thư viện'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _targetController,
            maxLines: 6,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Kết quả',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLangDropdown(bool isSource) {
    final TranslateLanguage current = isSource ? _sourceLang : _targetLang;
    return DropdownButtonFormField<TranslateLanguage>(
      value: current,
      items: const <DropdownMenuItem<TranslateLanguage>>[
        DropdownMenuItem(value: TranslateLanguage.vietnamese, child: Text('Tiếng Việt')),
        DropdownMenuItem(value: TranslateLanguage.english, child: Text('Tiếng Anh')),
      ],
      onChanged: (TranslateLanguage? value) async {
        if (value == null) return;
        setState(() {
          if (isSource) {
            _sourceLang = value;
          } else {
            _targetLang = value;
          }
        });
        await _initTranslator();
      },
      decoration: const InputDecoration(border: OutlineInputBorder()),
    );
  }
}