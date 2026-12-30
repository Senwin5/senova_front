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
      debugPrint('PROFILE PHOTOS: ${profile['photos']}');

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

  Future<void> _pickAndUpload(ImageSource source) async {
    if (_uploading) return;

    if (_photos.length >= 4) {
      _showMessage('You can upload up to 4 photos.');
      return;
    }

    final selected = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );

    if (selected == null || !mounted) return;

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
        _showMessage('Photo uploaded successfully.');
      }
    } catch (e) {
      if (mounted) {
        _showMessage(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  void _showPhotoOptions() {
    if (_uploading) return;

    if (_photos.length >= 4) {
      _showMessage('You can upload up to 4 photos.');
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Add a profile photo',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEDE5FA),
                    child: Icon(Icons.camera_alt, color: purple),
                  ),
                  title: const Text('Take a photo'),
                  subtitle: const Text('Open your camera'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickAndUpload(ImageSource.camera);
                  },
                ),

                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEDE5FA),
                    child: Icon(Icons.photo_library, color: purple),
                  ),
                  title: const Text('Choose from gallery'),
                  subtitle: const Text('Select an existing photo'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickAndUpload(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFullScreenPhoto(String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.broken_image,
                        color: Colors.white,
                        size: 60,
                      );
                    },
                  ),
                ),
              ),

              Positioned(
                top: 40,
                right: 15,
                child: IconButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _photoTile(dynamic photo) {
    final imagePath = photo is Map ? photo['image']?.toString() : null;

    final isPrimary = photo is Map && photo['is_primary'] == true;

    String? imageUrl;

    if (imagePath != null && imagePath.trim().isNotEmpty) {
      final path = imagePath.trim();

      if (path.startsWith('http://') || path.startsWith('https://')) {
        imageUrl = path;
      } else {
        final cleanPath = path.startsWith('/') ? path.substring(1) : path;

        if (cleanPath.startsWith('image/upload/')) {
          imageUrl =
              '${ProfileServiceImage.baseUrl}/${cleanPath.substring('image/upload/'.length)}';
        } else {
          imageUrl = '${ProfileServiceImage.baseUrl}/$cleanPath';
        }
      }
    }

    debugPrint('PROFILE IMAGE URL: $imageUrl');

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
            GestureDetector(
              onTap: () => _showFullScreenPhoto(imageUrl!),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const Center(
                    child: CircularProgressIndicator(color: purple),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('CLOUDINARY IMAGE ERROR: $error');

                  return const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 40,
                      color: Colors.red,
                    ),
                  );
                },
              ),
            )
          else
            const Center(child: Icon(Icons.image_outlined, size: 40)),

          if (isPrimary)
            Positioned(
              left: 6,
              bottom: 6,
              child: _tag('Primary photo', purple),
            ),

          if (imageUrl != null)
            const Positioned(
              right: 8,
              top: 8,
              child: Icon(
                Icons.zoom_in,
                color: Colors.white,
                size: 24,
                shadows: [Shadow(color: Colors.black54, blurRadius: 5)],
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
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Upload up to 4 photos. Your primary approved photo is '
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
                      onPressed: _uploading ? null : _showPhotoOptions,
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
                      label: Text(_uploading ? 'Uploading...' : 'Add photo'),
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
  static const String cloudName = 'jbbxepjh';

  static const String baseUrl =
      'https://res.cloudinary.com/$cloudName/image/upload';
}
