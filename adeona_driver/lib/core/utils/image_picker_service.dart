import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'snackbars.dart';

/// Takes or chooses a photo, already COMPRESSED for upload.
///
/// Compression happens inside image_picker:
///  - longest side max 1600 px (receipts stay readable)
///  - JPEG quality 70
/// A 4–8 MB phone photo becomes roughly 200–400 KB, which uploads quickly
/// on mobile data.
class ImagePickerService {
  ImagePickerService._();

  static final ImagePicker _picker = ImagePicker();
  static const double _maxSide = 1600;
  static const int _quality = 70;

  /// Returns null if the driver cancelled or something went wrong
  /// (a snackbar explains the problem).
  static Future<XFile?> pickOne(ImageSource source) async {
    try {
      return await _picker.pickImage(
        source: source,
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
        requestFullMetadata: false, // no GPS/EXIF data needed
      );
    } on PlatformException catch (e) {
      _showError(e, source);
      return null;
    }
  }

  /// Choose several photos from the gallery (used by Expenses).
  static Future<List<XFile>> pickManyFromGallery({required int limit}) async {
    if (limit <= 0) return const [];
    try {
      final files = await _picker.pickMultiImage(
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
        limit: limit >= 2 ? limit : null, // the plugin requires limit ≥ 2
        requestFullMetadata: false,
      );
      return files.take(limit).toList();
    } on PlatformException catch (e) {
      _showError(e, ImageSource.gallery);
      return const [];
    }
  }

  static void _showError(PlatformException e, ImageSource source) {
    final isCamera = source == ImageSource.camera;
    final denied = e.code.contains('access_denied');
    if (denied) {
      AppSnackbar.error(
        '${isCamera ? 'Camera' : 'Photo'} permission is off. Turn it on in '
        'Settings → Apps → Adeona Driver → Permissions.',
      );
    } else {
      AppSnackbar.error(
        'Could not open the ${isCamera ? 'camera' : 'gallery'}.',
      );
    }
  }
}
