// lib/screens/register_screen.dart

import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/face_record.dart';
import '../services/face_recognition_service.dart';
import '../services/database_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _service = FaceRecognitionService();
  final _picker = ImagePicker();
  final _nameCtrl = TextEditingController();

  final List<File> _capturedImages = [];
  bool _isProcessing = false;
  String _statusMsg = '';
  bool _success = false;

  @override
  void initState() {
    super.initState();
    _ensureInit();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _ensureInit() async {
    if (!_service.isInitialized) {
      setState(() => _statusMsg = 'Loading model...');
      try {
        await _service.init();
        setState(() => _statusMsg = '');
      } catch (e) {
        setState(() => _statusMsg = 'Failed to load model.');
      }
    }
  }

  Future<void> _addImage(ImageSource source) async {
    if (_capturedImages.length >= 3) {
      _showSnack('Maximum 3 photos allowed.');
      return;
    }
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 1080,
    );
    if (picked == null) return;
    setState(() {
      _capturedImages.add(File(picked.path));
      _success = false;
      _statusMsg =
          '${_capturedImages.length}/3 photo(s) added.'
          '${_capturedImages.length < 3 ? ' Add more for better accuracy.' : ''}';
    });
  }

  void _removeImage(int index) {
    setState(() {
      _capturedImages.removeAt(index);
      _success = false;
      _statusMsg = '';
    });
  }

  Future<void> _register() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _showSnack('Please enter a name.');
      return;
    }
    if (_capturedImages.isEmpty) {
      _showSnack('Please add at least one photo.');
      return;
    }
    if (!_service.isInitialized) {
      _showSnack('Model still loading...');
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMsg = 'Generating face embeddings...';
      _success = false;
    });

    try {
      final embeddings = <List<double>>[];

      for (int i = 0; i < _capturedImages.length; i++) {
        setState(
          () => _statusMsg =
              'Processing photo ${i + 1} of ${_capturedImages.length}...',
        );
        final emb = await _service.getEmbedding(_capturedImages[i]);
        if (emb == null) {
          setState(() {
            _isProcessing = false;
            _statusMsg =
                'No face found in photo ${i + 1}. '
                'Please use a clear front-facing photo.';
          });
          return;
        }
        embeddings.add(emb);
      }

      final avgEmbedding = _averageEmbeddings(embeddings);

      final record = FaceRecord(
        name: name,
        embedding: avgEmbedding,
        imagePath: _capturedImages.first.path,
      );

      await DatabaseService.insertFace(record);

      setState(() {
        _isProcessing = false;
        _success = true;
        _statusMsg = '"$name" registered with ${embeddings.length} photo(s).';
        _capturedImages.clear();
        _nameCtrl.clear();
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _statusMsg = 'Error: ${e.toString()}';
      });
    }
  }

  List<double> _averageEmbeddings(List<List<double>> embeddings) {
    if (embeddings.length == 1) return embeddings.first;
    final size = embeddings.first.length;
    final avg = List<double>.filled(size, 0.0);
    for (final emb in embeddings) {
      for (int i = 0; i < size; i++) avg[i] += emb[i];
    }
    for (int i = 0; i < size; i++) avg[i] /= embeddings.length;
    double norm = 0;
    for (final v in avg) norm += v * v;
    norm = sqrt(norm);
    if (norm < 1e-10) return avg;
    return avg.map((v) => v / norm).toList();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Register Face'),
        backgroundColor: const Color(0xFF0F6E56),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name input card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Person Name',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF0F6E56),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: 'e.g. Rahul Sharma',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Photos card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Photos',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Color(0xFF0F6E56),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '(${_capturedImages.length}/3)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'More = better accuracy',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Photo row
                  SizedBox(
                    height: 130,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          // Existing photos
                          ...List.generate(_capturedImages.length, (i) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(
                                      _capturedImages[i],
                                      width: 100,
                                      height: 130,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => _removeImage(i),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(3),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 4,
                                    left: 4,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black54,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'Photo ${i + 1}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                          // Add slot
                          if (_capturedImages.length < 3)
                            _AddPhotoSlot(
                              onCamera: () => _addImage(ImageSource.camera),
                              onGallery: () => _addImage(ImageSource.gallery),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Status message
            if (_statusMsg.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _success
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _success
                        ? Colors.green.shade200
                        : Colors.orange.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    _isProcessing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _success
                                ? Icons.check_circle_outline
                                : Icons.info_outline,
                            size: 16,
                            color: _success ? Colors.green : Colors.orange,
                          ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _statusMsg,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 14),

            // Register button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isProcessing ? null : _register,
                icon: _isProcessing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.person_add),
                label: Text(_isProcessing ? 'Processing...' : 'Register Face'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F6E56),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Tips
            _TipsCard(),
          ],
        ),
      ),
    );
  }
}

class _AddPhotoSlot extends StatelessWidget {
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  const _AddPhotoSlot({required this.onCamera, required this.onGallery});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 130,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF0F6E56).withOpacity(0.4)),
        borderRadius: BorderRadius.circular(10),
        color: const Color(0xFF0F6E56).withOpacity(0.04),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.add_photo_alternate_outlined,
            size: 26,
            color: Color(0xFF0F6E56),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: onCamera,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F6E56).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    size: 16,
                    color: Color(0xFF0F6E56),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onGallery,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F6E56).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.photo_library_outlined,
                    size: 16,
                    color: Color(0xFF0F6E56),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Add photo',
            style: TextStyle(
              fontSize: 10,
              color: const Color(0xFF0F6E56).withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const tips = [
      'Use a well-lit, front-facing photo',
      'Avoid sunglasses, masks or heavy shadows',
      'Register 3 photos for best accuracy',
      'Try different lighting in each photo',
    ];
    return Container(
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
            'Tips for best accuracy',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 8),
          ...tips.map(
            (t) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 14,
                    color: Color(0xFF0F6E56),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      t,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
