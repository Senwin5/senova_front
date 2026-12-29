
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:senova_front/services/profile_service.dart';

class ProfilePhotoScreen extends StatefulWidget {
  const ProfilePhotoScreen({super.key});

  @override
  State<ProfilePhotoScreen> createState() => _ProfilePhotoScreenState();
}

class _ProfilePhotoScreenState extends State<ProfilePhotoScreen> {
  final ImagePicker _picker = ImagePicker();

  List<dynamic> _photos = [];
  bool _loading = true;
  bool _uploading = false;

  static const purple = Color(0xFF5426A8);

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    try {
      final profile = await ProfileService.getProfile();

      if (!mounted) return;

      setState(() {
        _photos = profile['photos'] is List
            ? List<dynamic>.from(profile['photos'])
            : [];
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage(e.toString());
    }
  }

  Future<void> _pickAndUpload() async {
    if (_uploading) return;

    if (_photos.length >= 6) {
      _showMessage('You can upload up to 6 photos.');
      return;
    }

    final selected = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );

    if (selected == null) return;

    setState(() => _uploading = true);

    try {
      final file = File(selected.path);

      await ProfileService.uploadPhoto(
        file,
        isPrimary: _photos.isEmpty,
        position: _photos.length,
      );

      await _loadPhotos();

      if (mounted) {
        _showMessage(
          'Photo uploaded. It may need approval before your profile is complete.',
        );
      }
    } catch (e) {
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _photoTile(dynamic photo) {
    final imagePath = photo is Map ? photo['image']?.toString() : null;
    final isPrimary = photo is Map && photo['is_primary'] == true;
    final approved = photo is Map && photo['is_approved'] == true;

    String? imageUrl;

    if (imagePath != null && imagePath.isNotEmpty) {
      imageUrl = imagePath.startsWith('http')
          ? imagePath
          : '${ProfileServiceImage.baseUrl}$imagePath';
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(
                Icons.broken_image_outlined,
                size: 40,
              ),
            )
          else
            const Icon(Icons.image_outlined, size: 40),

          Positioned(
            left: 6,
            right: 6,
            bottom: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isPrimary)
                  _tag('Primary photo', purple),
                const SizedBox(height: 4),
                _tag(
                  approved ? 'Approved' : 'Pending approval',
                  approved ? Colors.green : Colors.orange,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile photos'),
        foregroundColor: purple,
        backgroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Show your best side',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Upload up to 6 photos. Your primary approved photo is '
                    'required to complete your profile.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _photos.isEmpty
                        ? const Center(
                            child: Text('You have not uploaded any photos.'),
                          )
                        : GridView.builder(
                            itemCount: _photos.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.8,
                            ),
                            itemBuilder: (context, index) {
                              return _photoTile(_photos[index]);
                            },
                          ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _uploading ? null : _pickAndUpload,
                      icon: _uploading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.add_a_photo_outlined),
                      label: Text(
                        _uploading ? 'Uploading...' : 'Add photo',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class ProfileServiceImage {
  static const String baseUrl =
      'https://senova-production.up.railway.app';
}
