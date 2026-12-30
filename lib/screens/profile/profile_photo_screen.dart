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
  static const deepPurple = Color(0xFF32105F);
  static const lavender = Color(0xFFF1EBF8);
  static const background = Color(0xFFFCFAFF);
  static const grey = Color(0xFF77717F);
  static const border = Color(0xFFE9E3EF);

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
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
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
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 22),

                const Text(
                  'Add a profile photo',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: deepPurple,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose how you would like to add your photo.',
                  style: TextStyle(fontSize: 13, color: grey),
                ),
                const SizedBox(height: 20),

                _photoOption(
                  icon: Icons.camera_alt_outlined,
                  title: 'Take a photo',
                  subtitle: 'Use your camera',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickAndUpload(ImageSource.camera);
                  },
                ),

                const SizedBox(height: 10),

                _photoOption(
                  icon: Icons.photo_library_outlined,
                  title: 'Choose from gallery',
                  subtitle: 'Select a photo from your device',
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

  Widget _photoOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: border),
      ),
      leading: CircleAvatar(
        backgroundColor: lavender,
        child: Icon(icon, color: purple),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: deepPurple,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: grey, fontSize: 12),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: purple),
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
                        Icons.broken_image_outlined,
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: deepPurple,
      ),
    );
  }

  String? _getImageUrl(dynamic photo) {
    final imagePath = photo is Map ? photo['image']?.toString() : null;

    if (imagePath == null || imagePath.trim().isEmpty) {
      return null;
    }

    final path = imagePath.trim();

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    final cleanPath = path.startsWith('/') ? path.substring(1) : path;

    if (cleanPath.startsWith('image/upload/')) {
      return '${ProfileServiceImage.baseUrl}/'
          '${cleanPath.substring('image/upload/'.length)}';
    }

    return '${ProfileServiceImage.baseUrl}/$cleanPath';
  }

  Widget _photoTile(dynamic photo) {
    final imageUrl = _getImageUrl(photo);
    final isPrimary = photo is Map && photo['is_primary'] == true;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            GestureDetector(
              onTap: () => _showFullScreenPhoto(imageUrl),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const Center(
                    child: CircularProgressIndicator(
                      color: purple,
                      strokeWidth: 2,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 35,
                      color: grey,
                    ),
                  );
                },
              ),
            )
          else
            const Center(
              child: Icon(Icons.image_outlined, size: 35, color: grey),
            ),

          if (isPrimary)
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: purple,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded, color: Colors.white, size: 13),
                    SizedBox(width: 4),
                    Text(
                      'Primary',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (imageUrl != null)
            const Positioned(
              top: 8,
              right: 8,
              child: CircleAvatar(
                radius: 15,
                backgroundColor: Colors.black38,
                child: Icon(Icons.zoom_in, color: Colors.white, size: 19),
              ),
            ),
        ],
      ),
    );
  }

  Widget _emptyPhotoTile(int index) {
    return GestureDetector(
      onTap: _uploading ? null : _showPhotoOptions,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: border, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: lavender,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: purple, size: 23),
            ),
            const SizedBox(height: 9),
            Text(
              'Photo ${index + 1}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: deepPurple,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Add photo',
              style: TextStyle(fontSize: 10, color: grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your profile photos',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: deepPurple,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Let people see the real you. Add photos that show '
          'your personality and your best moments.',
          style: TextStyle(fontSize: 13, height: 1.6, color: grey),
        ),
        const SizedBox(height: 18),

        Row(
          children: [
            const Icon(Icons.photo_library_outlined, color: purple, size: 18),
            const SizedBox(width: 8),
            Text(
              '${_photos.length} of 4 photos added',
              style: const TextStyle(
                fontSize: 12,
                color: deepPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              _photos.isEmpty ? 'Get started' : 'Keep it up',
              style: const TextStyle(fontSize: 11, color: grey),
            ),
          ],
        ),
        const SizedBox(height: 9),

        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: _photos.length / 4,
            minHeight: 6,
            backgroundColor: lavender,
            valueColor: const AlwaysStoppedAnimation<Color>(purple),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoGrid() {
    return GridView.builder(
      padding: EdgeInsets.zero,
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 13,
        mainAxisSpacing: 13,
        childAspectRatio: 0.88,
      ),
      itemBuilder: (context, index) {
        if (index < _photos.length) {
          return _photoTile(_photos[index]);
        }

        return _emptyPhotoTile(index);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: deepPurple,
        elevation: 0,
        title: const Text(
          'Profile photos',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: deepPurple,
          ),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: purple, strokeWidth: 2.5),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 22),

                    const Text(
                      'Your photos',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: deepPurple,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Expanded(child: _buildPhotoGrid()),

                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: lavender,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, color: purple, size: 19),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Your first uploaded photo is set as your '
                              'primary photo. A primary approved photo '
                              'is required to complete your profile.',
                              style: TextStyle(
                                color: deepPurple,
                                fontSize: 11,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _uploading || _photos.length >= 4
                            ? null
                            : _showPhotoOptions,
                        icon: _uploading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.add_a_photo_outlined),
                        label: Text(
                          _uploading
                              ? 'Uploading photo...'
                              : _photos.length >= 4
                              ? 'Photo limit reached'
                              : 'Add a photo',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),

                    if (_photos.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: TextButton(
                          onPressed: _uploading
                              ? null
                              : () => Navigator.pop(context, true),
                          child: const Text(
                            'Done',
                            style: TextStyle(
                              color: purple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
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
