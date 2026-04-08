// lib/widgets/face_image_card.dart

import 'dart:io';
import 'package:flutter/material.dart';

class FaceImageCard extends StatelessWidget {
  final String label;
  final File? imageFile;
  final Color accentColor;
  final VoidCallback onPickCamera;
  final VoidCallback onPickGallery;
  final VoidCallback? onClear;

  const FaceImageCard({
    super.key,
    required this.label,
    required this.imageFile,
    required this.accentColor,
    required this.onPickCamera,
    required this.onPickGallery,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: imageFile != null ? accentColor : Colors.grey.shade300,
          width: imageFile != null ? 2 : 1,
        ),
        color: Colors.grey.shade50,
      ),
      child: Column(
        children: [
          // Label bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.10),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(10),
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 11,
                color: accentColor,
                letterSpacing: 0.3,
              ),
            ),
          ),

          // Image area
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (imageFile != null)
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.zero),
                    child: Image.file(imageFile!, fit: BoxFit.cover),
                  )
                else
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.face_outlined,
                        size: 40,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'No image',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),

                // Clear button
                if (imageFile != null && onClear != null)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: onClear,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(16),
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
              ],
            ),
          ),

          // Pick buttons
          Padding(
            padding: const EdgeInsets.all(6.0),
            child: Row(
              children: [
                Expanded(
                  child: _PickButton(
                    icon: Icons.camera_alt_outlined,
                    label: 'Camera',
                    color: accentColor,
                    onTap: onPickCamera,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: _PickButton(
                    icon: Icons.photo_library_outlined,
                    label: 'Gallery',
                    color: accentColor,
                    onTap: onPickGallery,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PickButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
