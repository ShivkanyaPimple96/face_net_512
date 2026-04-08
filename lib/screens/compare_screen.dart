// lib/screens/compare_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/face_record.dart';
import '../services/face_recognition_service.dart';
import '../widgets/face_image_card.dart';
import '../widgets/match_result_widget.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final _service = FaceRecognitionService();
  final _picker = ImagePicker();

  File? _oldImage;
  File? _newImage;
  ComparisonResult? _result;
  bool _isComparing = false;
  bool _isModelLoading = false;
  String _modelStatus = '';

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    if (_service.isInitialized) return;
    setState(() {
      _isModelLoading = true;
      _modelStatus = 'Loading FaceNet512 model...';
    });
    try {
      await _service.init();
      setState(() {
        _isModelLoading = false;
        _modelStatus = '';
      });
    } catch (e) {
      setState(() {
        _isModelLoading = false;
        _modelStatus =
            'Failed to load model. Check assets/models/facenet_512.tflite';
      });
    }
  }

  Future<void> _pickImage({
    required bool isOld,
    required ImageSource source,
  }) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 1080,
    );
    if (picked == null) return;
    setState(() {
      if (isOld) {
        _oldImage = File(picked.path);
      } else {
        _newImage = File(picked.path);
      }
      _result = null;
    });
  }

  Future<void> _compare() async {
    if (_oldImage == null || _newImage == null) {
      _showSnack('Please select both images first.');
      return;
    }
    if (!_service.isInitialized) {
      _showSnack('Model still loading. Please wait...');
      return;
    }

    setState(() {
      _isComparing = true;
      _result = null;
    });

    final result = await _service.compareTwoImages(
      oldImage: _oldImage!,
      newImage: _newImage!,
    );

    setState(() {
      _isComparing = false;
      _result = result;
    });

    if (result.hasError) {
      _showSnack(result.errorMessage!);
    }
  }

  void _reset() {
    setState(() {
      _oldImage = null;
      _newImage = null;
      _result = null;
    });
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Compare Faces'),
        backgroundColor: const Color(0xFF3C3489),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_oldImage != null || _newImage != null || _result != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Reset',
              onPressed: _reset,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Model loading banner
            if (_isModelLoading || _modelStatus.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _modelStatus.contains('Failed')
                      ? Colors.red.shade50
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _modelStatus.contains('Failed')
                        ? Colors.red.shade200
                        : Colors.orange.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    if (_isModelLoading)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      Icon(
                        _modelStatus.contains('Failed')
                            ? Icons.error_outline
                            : Icons.info_outline,
                        size: 16,
                        color: _modelStatus.contains('Failed')
                            ? Colors.red
                            : Colors.orange,
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _modelStatus,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

            // Two image cards
            SizedBox(
              height: 290,
              child: Row(
                children: [
                  Expanded(
                    child: FaceImageCard(
                      label: 'OLD / REFERENCE',
                      imageFile: _oldImage,
                      accentColor: const Color(0xFF3C3489),
                      onPickCamera: () =>
                          _pickImage(isOld: true, source: ImageSource.camera),
                      onPickGallery: () =>
                          _pickImage(isOld: true, source: ImageSource.gallery),
                      onClear: _oldImage != null
                          ? () => setState(() {
                              _oldImage = null;
                              _result = null;
                            })
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FaceImageCard(
                      label: 'NEW / LIVE',
                      imageFile: _newImage,
                      accentColor: const Color(0xFF0F6E56),
                      onPickCamera: () =>
                          _pickImage(isOld: false, source: ImageSource.camera),
                      onPickGallery: () =>
                          _pickImage(isOld: false, source: ImageSource.gallery),
                      onClear: _newImage != null
                          ? () => setState(() {
                              _newImage = null;
                              _result = null;
                            })
                          : null,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Compare button
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed:
                    (_isComparing ||
                        _isModelLoading ||
                        _oldImage == null ||
                        _newImage == null)
                    ? null
                    : _compare,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3C3489),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
                child: _isComparing
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Comparing faces...',
                            style: TextStyle(fontSize: 15),
                          ),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.compare_arrows, size: 20),
                          SizedBox(width: 8),
                          Text('Compare Faces', style: TextStyle(fontSize: 15)),
                        ],
                      ),
              ),
            ),

            // Hint text
            if (_oldImage == null || _newImage == null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _oldImage == null && _newImage == null
                      ? 'Select both images to begin'
                      : _oldImage == null
                      ? 'Select the old / reference image'
                      : 'Select the new / live image',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ),

            // Result
            if (_result != null && !_result!.hasError) ...[
              const SizedBox(height: 20),
              MatchResultWidget(result: _result!),
            ],

            // Error
            if (_result != null && _result!.hasError) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _result!.errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            // How it works
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'How it works',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  _HowStep(
                    n: '1',
                    text: 'ML Kit detects the face and extracts eye landmarks',
                  ),
                  _HowStep(
                    n: '2',
                    text: 'Face is aligned and cropped using eye positions',
                  ),
                  _HowStep(
                    n: '3',
                    text: 'FaceNet512 generates a 512-dim embedding vector',
                  ),
                  _HowStep(
                    n: '4',
                    text: 'Cosine similarity between both vectors → match %',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _HowStep extends StatelessWidget {
  final String n;
  final String text;

  const _HowStep({required this.n, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF3C3489).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Text(
              n,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3C3489),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }
}
